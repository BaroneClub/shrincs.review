// Policy invariants for SNS -> SQS triage queues in modules/observability and envs/mail.
import { describe, expect, it } from "vitest";
import { read, rel, resources, stripComments, tfFiles } from "./hcl.ts";

const tf = tfFiles().map((p) => ({ path: rel(p), code: stripComments(read(p)) }));
const code = (path: string): string => {
  const f = tf.find((t) => t.path === path);
  if (!f) throw new Error(`missing ${path}`);
  return f.code;
};
const block = (path: string, type: string, name: string): string => {
  const b = resources(code(path), type).find((r) => r.name === name);
  if (!b) throw new Error(`missing ${type}.${name} in ${path}`);
  return b.body;
};

describe("SNS -> SQS triage fan-out queues (observability + envs/mail)", () => {
  it("observability subscribes an encrypted, TLS-only, SourceArn+SourceAccount-scoped SQS queue (+ DLQ) to aws_sns_topic.alerts", () => {
    const p = "modules/observability/triage-queue.tf";
    const q = block(p, "aws_sqs_queue", "alerts_triage");
    const dlq = block(p, "aws_sqs_queue", "alerts_triage_dlq");
    expect(q).toMatch(/sqs_managed_sse_enabled\s*=\s*true/);
    expect(q).toMatch(/receive_wait_time_seconds\s*=\s*20\b/);
    expect(q).toMatch(/visibility_timeout_seconds\s*=\s*1800\b/);
    expect(q).toMatch(/deadLetterTargetArn\s*=\s*aws_sqs_queue\.alerts_triage_dlq\[0\]\.arn/);
    expect(dlq).toMatch(/sqs_managed_sse_enabled\s*=\s*true/);
    expect(dlq).toMatch(/message_retention_seconds\s*=\s*1209600\b/);

    const pol = block(p, "aws_sqs_queue_policy", "alerts_triage");
    expect(pol).toMatch(/Principal\s*=\s*\{\s*Service\s*=\s*"sns\.amazonaws\.com"\s*\}/);
    expect(pol).toMatch(/Action\s*=\s*"sqs:SendMessage"/);
    expect(pol).toMatch(/"aws:SourceArn"\s*=\s*aws_sns_topic\.alerts\.arn/);
    expect(pol).toMatch(/"aws:SourceAccount"\s*=\s*data\.aws_caller_identity\.current\.account_id/);
    expect(pol).toMatch(/"aws:SecureTransport"\s*=\s*"false"/);

    const dlqPol = block(p, "aws_sqs_queue_policy", "alerts_triage_dlq");
    expect(dlqPol).toMatch(/"aws:SecureTransport"\s*=\s*"false"/);

    const sub = block(p, "aws_sns_topic_subscription", "alerts_triage");
    expect(sub).toMatch(/topic_arn\s*=\s*aws_sns_topic\.alerts\.arn/);
    expect(sub).toMatch(/protocol\s*=\s*"sqs"/);
    expect(sub).toMatch(/raw_message_delivery\s*=\s*false/);
    expect(sub).toMatch(/depends_on\s*=\s*\[aws_sqs_queue_policy\.alerts_triage\]/);

    // Wired through envs/prod root variable and outputs.
    expect(code("envs/prod/variables.tf")).toMatch(/variable\s+"enable_alerts_triage_queue"/);
    expect(code("envs/prod/main.tf")).toMatch(/enable_alerts_triage_queue\s*=\s*var\.enable_alerts_triage_queue/);
    expect(code("envs/prod/outputs.tf")).toMatch(/output\s+"alerts_triage_queue_url"/);
  });

  it("envs/mail subscribes an encrypted, TLS-only, SourceArn+SourceAccount-scoped SQS queue (+ DLQ) to aws_sns_topic.inbound", () => {
    const p = "envs/mail/main.tf";
    const q = block(p, "aws_sqs_queue", "inbound_triage");
    const dlq = block(p, "aws_sqs_queue", "inbound_triage_dlq");
    expect(q).toMatch(/sqs_managed_sse_enabled\s*=\s*true/);
    expect(q).toMatch(/receive_wait_time_seconds\s*=\s*20\b/);
    expect(q).toMatch(/visibility_timeout_seconds\s*=\s*1800\b/);
    expect(q).toMatch(/deadLetterTargetArn\s*=\s*aws_sqs_queue\.inbound_triage_dlq\[0\]\.arn/);
    expect(dlq).toMatch(/sqs_managed_sse_enabled\s*=\s*true/);
    expect(dlq).toMatch(/message_retention_seconds\s*=\s*1209600\b/);

    const pol = block(p, "aws_sqs_queue_policy", "inbound_triage");
    expect(pol).toMatch(/Principal\s*=\s*\{\s*Service\s*=\s*"sns\.amazonaws\.com"\s*\}/);
    expect(pol).toMatch(/Action\s*=\s*"sqs:SendMessage"/);
    expect(pol).toMatch(/"aws:SourceArn"\s*=\s*aws_sns_topic\.inbound\.arn/);
    expect(pol).toMatch(/"aws:SourceAccount"\s*=\s*var\.account_id/);
    expect(pol).toMatch(/"aws:SecureTransport"\s*=\s*"false"/);

    const dlqPol = block(p, "aws_sqs_queue_policy", "inbound_triage_dlq");
    expect(dlqPol).toMatch(/"aws:SecureTransport"\s*=\s*"false"/);

    const sub = block(p, "aws_sns_topic_subscription", "inbound_triage");
    expect(sub).toMatch(/topic_arn\s*=\s*aws_sns_topic\.inbound\.arn/);
    expect(sub).toMatch(/protocol\s*=\s*"sqs"/);
    expect(sub).toMatch(/raw_message_delivery\s*=\s*false/);
    expect(sub).toMatch(/depends_on\s*=\s*\[aws_sqs_queue_policy\.inbound_triage\]/);
  });
});
