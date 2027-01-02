export const GITHUB_LOGIN_RE = /^[A-Za-z0-9](?:[A-Za-z0-9]|-(?=[A-Za-z0-9])){0,38}$/;
/** GitHub user/org login or GitHub App bot login (`<slug>[bot]`, ADR 5101); `[bot]` accounts still use `u<id>` profile URLs. */
export const GITHUB_ACCOUNT_LOGIN_RE = /^[A-Za-z0-9](?:[A-Za-z0-9]|-(?=[A-Za-z0-9])){0,38}(?:\[bot\])?$/;

/**
 * CODEOWNERS-protected maintainers and badge holders claim their named page ahead of unverified accounts; within each
 * priority tier, the first owner in input (numeric ID) order gets the named page. Reserve u<digits> in either case for
 * stable URLs. Use the same keys in static paths and in credit links throughout the site.
 */
export function profileKeys(
  people: readonly { id: number; login: string | null; maintainer?: boolean; badge?: boolean }[],
): Map<number, string> {
  const used = new Set<string>();
  const winnerById = new Map<number, string>();
  const priority = (p: { maintainer?: boolean; badge?: boolean }) => (p.maintainer ? 0 : p.badge ? 1 : 2);
  const ordered = [...people].sort((a, b) => priority(a) - priority(b));
  for (const { id, login } of ordered) {
    const name = login?.toLowerCase();
    if (login && name && GITHUB_LOGIN_RE.test(login) && !/^u\d+$/.test(name) && !used.has(name)) {
      used.add(name);
      winnerById.set(id, login);
    }
  }
  const keys = new Map<number, string>();
  for (const { id } of people) {
    keys.set(id, winnerById.get(id) ?? `u${id}`);
  }
  return keys;
}
