// Offline integration tests for scripts/maintainer/shrincs-wt.sh using a local file:// upstream repository.
import { execFileSync } from "node:child_process";
import { existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { afterEach, describe, expect, it } from "vitest";

const ROOT = resolve(import.meta.dirname, "..", "..");
const SCRIPT = join(ROOT, "scripts", "maintainer", "shrincs-wt.sh");

const tempDirs: string[] = [];

function makeTempDir(prefix: string): string {
  const dir = mkdtempSync(join(tmpdir(), prefix));
  tempDirs.push(dir);
  return dir;
}

function git(cwd: string, args: string[], extraEnv?: Record<string, string>): string {
  return execFileSync("git", args, {
    cwd,
    encoding: "utf8",
    env: {
      ...process.env,
      GIT_AUTHOR_NAME: "Test Author",
      GIT_AUTHOR_EMAIL: "test@example.com",
      GIT_COMMITTER_NAME: "Test Author",
      GIT_COMMITTER_EMAIL: "test@example.com",
      ...extraEnv,
    },
  }).trim();
}

function runWt(
  args: string[],
  opts: { baseDir: string; remoteUrl: string; cwd?: string },
): string {
  return execFileSync("bash", [SCRIPT, ...args], {
    cwd: opts.cwd ?? ROOT,
    encoding: "utf8",
    env: {
      ...process.env,
      GIT_AUTHOR_NAME: "Test Author",
      GIT_AUTHOR_EMAIL: "test@example.com",
      GIT_COMMITTER_NAME: "Test Author",
      GIT_COMMITTER_EMAIL: "test@example.com",
      SHRINCS_BASE_REPO: opts.baseDir,
      SHRINCS_REPO_URL: opts.remoteUrl,
      SHRINCS_SKIP_INSTALL: "1",
    },
  }).trim();
}

function createFixtureRemote(): { sandbox: string; remoteBare: string; remoteWork: string; baseDir: string; remoteUrl: string } {
  const sandbox = makeTempDir("shrincs-wt-test-");
  const remoteBare = join(sandbox, "origin.git");
  const remoteWork = join(sandbox, "origin-work");
  const baseDir = join(sandbox, "shrincs-base");

  git(sandbox, ["init", "--bare", "--initial-branch=main", remoteBare]);
  git(remoteBare, ["config", "uploadpack.allowFilter", "true"]);
  git(remoteBare, ["config", "uploadpack.allowAnySHA1InWant", "true"]);

  git(sandbox, ["clone", `file://${remoteBare}`, remoteWork]);
  mkdirSync(join(remoteWork, "checker", "test", "fixtures", "findings"), { recursive: true });
  mkdirSync(join(remoteWork, "graph", "concepts"), { recursive: true });
  mkdirSync(join(remoteWork, "tasks"), { recursive: true });
  mkdirSync(join(remoteWork, "graveyard"), { recursive: true });
  mkdirSync(join(remoteWork, "findings", "FND-000001"), { recursive: true });
  mkdirSync(join(remoteWork, "reviews"), { recursive: true });

  writeFileSync(join(remoteWork, "package.json"), '{"name":"fixture"}\n');
  writeFileSync(join(remoteWork, "checker", "index.ts"), "export const v = 1;\n");
  writeFileSync(join(remoteWork, "checker", "test", "fixtures", "findings", "nested.md"), "nested fixture\n");
  writeFileSync(join(remoteWork, "graph", "concepts", "node.md"), "graph node\n");
  writeFileSync(join(remoteWork, "tasks", "TASK-000001.md"), "task 1\n");
  writeFileSync(join(remoteWork, "graveyard", "GRV-000001.md"), "graveyard 1\n");
  writeFileSync(join(remoteWork, "findings", "FND-000001.md"), "finding 1 body\n");
  writeFileSync(join(remoteWork, "findings", "FND-000001", "repro.py"), "print(1)\n");
  writeFileSync(join(remoteWork, "reviews", "REV-000001.md"), "review 1\n");

  git(remoteWork, ["add", "."]);
  git(remoteWork, ["commit", "-m", "initial corpus"]);
  git(remoteWork, ["push", "origin", "main"]);

  return {
    sandbox,
    remoteBare,
    remoteWork,
    baseDir,
    remoteUrl: `file://${remoteBare}`,
  };
}

afterEach(() => {
  while (tempDirs.length > 0) {
    const dir = tempDirs.pop()!;
    rmSync(dir, { recursive: true, force: true });
  }
});

describe("scripts/maintainer/shrincs-wt.sh", () => {
  it("creates platform-sparse worktrees while keeping nested test fixtures and rebases across shallow --depth=1 syncs", () => {
    const { sandbox, remoteWork, baseDir, remoteUrl } = createFixtureRemote();
    const wtA = join(sandbox, "wt-a");

    runWt([wtA, "m/feature-a"], { baseDir, remoteUrl });

    // Top-level swarm record dirs are excluded, while platform code, graph, and nested fixtures remain checked out.
    expect(existsSync(join(wtA, "checker", "index.ts"))).toBe(true);
    expect(existsSync(join(wtA, "checker", "test", "fixtures", "findings", "nested.md"))).toBe(true);
    expect(existsSync(join(wtA, "graph", "concepts", "node.md"))).toBe(true);
    expect(existsSync(join(wtA, "tasks"))).toBe(false);
    expect(existsSync(join(wtA, "graveyard"))).toBe(false);
    expect(existsSync(join(wtA, "findings"))).toBe(false);
    expect(existsSync(join(wtA, "reviews"))).toBe(false);

    // Local commit on m/feature-a.
    writeFileSync(join(wtA, "checker", "local.ts"), "export const local = true;\n");
    git(wtA, ["add", "checker/local.ts"]);
    git(wtA, ["commit", "-m", "local platform edit"]);

    // Advance upstream main by multiple record + platform commits.
    for (let i = 2; i <= 5; i++) {
      writeFileSync(join(remoteWork, "tasks", `TASK-00000${i}.md`), `task ${i}\n`);
      if (i === 5) {
        writeFileSync(join(remoteWork, "checker", "index.ts"), "export const v = 5;\n");
      }
      git(remoteWork, ["add", "."]);
      git(remoteWork, ["commit", "-m", `train batch ${i}`]);
    }
    git(remoteWork, ["push", "origin", "main"]);

    // First sync with dirty tracked file: updates origin/main and remembers fork base without rebasing yet.
    writeFileSync(join(wtA, "checker", "local.ts"), "export const local = false;\n");
    const dirtyOut = runWt(["sync", wtA], { baseDir, remoteUrl });
    expect(dirtyOut).toContain("skipping rebase/checkout");

    // Restore clean tracked tree and run sync again: local commit rebases cleanly onto new shallow origin/main.
    git(wtA, ["checkout", "--", "checker/local.ts"]);
    runWt(["sync", wtA], { baseDir, remoteUrl });

    expect(readFileSync(join(wtA, "checker", "index.ts"), "utf8")).toContain("v = 5");
    expect(readFileSync(join(wtA, "checker", "local.ts"), "utf8")).toContain("local = true");
    expect(git(wtA, ["rev-parse", "HEAD^"])).toBe(git(wtA, ["rev-parse", "origin/main"]));
    expect(existsSync(join(wtA, "tasks"))).toBe(false);

    runWt(["rm", wtA], { baseDir, remoteUrl });
    expect(existsSync(wtA)).toBe(false);
  });

  it("reads merged records via `show` and isolates per-worktree `pr` / `records` materialization", () => {
    const { sandbox, remoteWork, baseDir, remoteUrl } = createFixtureRemote();
    const wtPlatform = join(sandbox, "wt-platform");
    const wtPr = join(sandbox, "wt-pr-42");

    runWt([wtPlatform, "m/clean-platform"], { baseDir, remoteUrl });

    // `show` reads a merged finding blob on demand without materializing /findings/ on disk.
    const shown = runWt(["show", "findings/FND-000001.md"], { baseDir, remoteUrl, cwd: wtPlatform });
    expect(shown).toBe("finding 1 body");
    expect(existsSync(join(wtPlatform, "findings"))).toBe(false);

    // Simulate contributor PR #42 touching findings/FND-000002.md and reviews/REV-000009.md on refs/pull/42/head.
    git(remoteWork, ["checkout", "-b", "contributor-pr-42"]);
    writeFileSync(join(remoteWork, "findings", "FND-000002.md"), "proposed finding 2\n");
    writeFileSync(join(remoteWork, "reviews", "REV-000009.md"), "peer review 9\n");
    git(remoteWork, ["add", "findings/FND-000002.md", "reviews/REV-000009.md"]);
    git(remoteWork, ["commit", "-m", "submit FND-000002 and REV-000009"]);
    git(remoteWork, ["push", "origin", "HEAD:refs/pull/42/head"]);

    // Materialize PR #42 in its own worktree.
    runWt(["pr", "42", wtPr], { baseDir, remoteUrl });

    expect(readFileSync(join(wtPr, "findings", "FND-000002.md"), "utf8")).toBe("proposed finding 2\n");
    expect(readFileSync(join(wtPr, "reviews", "REV-000009.md"), "utf8")).toBe("peer review 9\n");
    // Unrelated swarm records remain excluded in the PR worktree.
    expect(existsSync(join(wtPr, "findings", "FND-000001.md"))).toBe(false);
    expect(existsSync(join(wtPr, "tasks"))).toBe(false);
    expect(existsSync(join(wtPr, "graveyard"))).toBe(false);

    // Sibling platform worktree remains 100% sparse (isolated via extensions.worktreeConfig).
    expect(existsSync(join(wtPlatform, "findings"))).toBe(false);
    expect(existsSync(join(wtPlatform, "reviews"))).toBe(false);

    // `records` selectively materializes a chosen record directory in the current worktree only.
    runWt(["records", "findings/FND-000001/"], { baseDir, remoteUrl, cwd: wtPr });
    expect(readFileSync(join(wtPr, "findings", "FND-000001", "repro.py"), "utf8")).toBe("print(1)\n");
    expect(existsSync(join(wtPlatform, "findings"))).toBe(false);
  });
});
