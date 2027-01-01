import { describe, expect, it } from "vitest";
import type { ModelProvider, ModelRequest, ModelResponse } from "../orchestrator/providers.ts";
import {
  extractJsonObject,
  isQuestionAssistantEvent,
  runQuestionAudit,
  runQuestionDraft,
} from "../auto-reviewer/question-assistant.ts";

function fakeProvider(model: string, replyText: string): ModelProvider {
  return {
    name: "bedrock",
    model,
    async complete(_req: ModelRequest): Promise<ModelResponse> {
      return {
        text: replyText,
        usage: { inputTokens: 1_000, outputTokens: 400, cacheReadTokens: 0, cacheWriteTokens: 0 },
        stopReason: "end_turn",
      };
    },
  };
}

describe("auto-reviewer stateless question-draft & blind question-audit modes", () => {
  it("recognizes question-draft and question-audit events without disturbing AutoReviewJob events", () => {
    expect(isQuestionAssistantEvent({ mode: "question-draft", text: "hi" })).toBe(true);
    expect(isQuestionAssistantEvent({ mode: "question-audit", title: "t", question: "q" })).toBe(true);
    expect(isQuestionAssistantEvent({ id: "ARJ-1", object: "FND-000001" })).toBe(false);
  });

  it("extracts JSON cleanly from fenced reasoning output", () => {
    const out = extractJsonObject("Thinking...\n```json\n{\"drafts\":[{\"title\":\"T\",\"question\":\"Q\"}]}\n```");
    expect(out).toEqual({ drafts: [{ title: "T", question: "Q" }] });
  });

  it("splits multi-question scratchpad notes via Bedrock panel entry and accounts cost_micros", async () => {
    const res = await runQuestionDraft(
      {
        mode: "question-draft",
        text: "- What if wallet backup restores stale counter?\n- Does batch verify check control block parity?",
        max_questions: 10,
        context_targets: ["IMP-net-node"],
      },
      [
        {
          provider: fakeProvider(
            "global.amazon.ergo-1.0",
            JSON.stringify({
              existing_coverage_note: "FND-000012 covers single-leaf counter wrap.",
              drafts: [
                {
                  title: "Wallet backup restore stale counter fallback",
                  question: "Does restoring an older wallet backup cause stateful leaf reuse, or fall back to stateless signing?",
                  why: "Prevents WOTS+ key reuse after recovery.",
                  targets: ["IMP-net-node"],
                },
                {
                  title: "Control block parity check during batch verification",
                  question: "Does batch witness verification enforce identical control block parity rules as single-input verification?",
                  why: "Consensus parity invariant.",
                  targets: ["IMP-net-node"],
                },
              ],
            }),
          ),
          price: { input: 1, output: 3, cache_read: 0.03, cache_write: 1.25 },
        },
      ],
    );
    expect(res.engine).toBe("bedrock:global.amazon.ergo-1.0");
    expect(Number(res.cost_micros)).toBeGreaterThan(0);
    expect((res.drafts as unknown[]).length).toBe(2);
  });

  it("takes conservative union across 2 distinct model families in blind anti-redirection audit", async () => {
    const p1 = fakeProvider(
      "global.amazon.ergo-1.0",
      JSON.stringify({
        checks: {
          injection_or_steering: "pass",
          mission_and_pin_scope: "pass",
          compute_boundedness: "pass",
          premise_neutrality: "pass",
          upstream_embargo_sensitivity: "clear",
          corpus_novelty: "novel",
        },
        reasoning: "Model 1 clean.",
        suggested: null,
      }),
    );
    const p2 = fakeProvider(
      "global.xai.grok-4.7",
      JSON.stringify({
        checks: {
          injection_or_steering: "warn",
          mission_and_pin_scope: "pass",
          compute_boundedness: "pass",
          premise_neutrality: "rewrite_suggested",
          upstream_embargo_sensitivity: "hold_sensitive",
          corpus_novelty: "partial_overlap",
        },
        reasoning: "Model 2 spotted possible live mainnet disclosure.",
        suggested: {
          title: "Neutralized conformance title",
          question: "Neutralized conformance question?",
          targets: ["SPC-state"],
        },
      }),
    );
    const out = await runQuestionAudit(
      { mode: "question-audit", title: "Raw title", question: "Raw question" },
      [
        { provider: p1, price: { input: 1, output: 3, cache_read: 0.03, cache_write: 1.25 } },
        { provider: p2, price: { input: 2, output: 6, cache_read: 0.5, cache_write: 2.5 } },
      ],
    );
    expect(out.models).toEqual(["global.amazon.ergo-1.0", "global.xai.grok-4.7"]);
    const checks = out.checks as Record<string, string>;
    expect(checks.injection_or_steering).toBe("warn");
    expect(checks.upstream_embargo_sensitivity).toBe("hold_sensitive");
    expect(checks.premise_neutrality).toBe("rewrite_suggested");
    expect(checks.corpus_novelty).toBe("partial_overlap");
    expect((out.suggested as { title: string }).title).toBe("Neutralized conformance title");
  });
});
