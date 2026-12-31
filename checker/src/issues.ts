// Checker findings. `error` fails CI (REQ-1101); `flag` is a warning that only labels content (REQ-576).
export type IssueLevel = "error" | "flag";

export interface Issue {
  path: string;
  /** Stable rule code, for example `schema.required` or `link.dangling`. */
  rule: string;
  message: string;
  level: IssueLevel;
}

export function err(path: string, rule: string, message: string): Issue {
  return { path, rule, message, level: "error" };
}

export function flag(path: string, rule: string, message: string): Issue {
  return { path, rule, message, level: "flag" };
}

export const errorsOnly = (issues: Issue[]): Issue[] => issues.filter((i) => i.level === "error");
export const flagsOnly = (issues: Issue[]): Issue[] => issues.filter((i) => i.level === "flag");

/** Append any number of issues in O(n) without spreading >65k arguments onto the JS call stack (#232597). */
export function appendIssues(dst: Issue[], src: readonly Issue[]): void {
  for (let i = 0; i < src.length; i++) dst.push(src[i]!);
}
