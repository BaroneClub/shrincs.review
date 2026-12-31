"""Resolve the BitcoinWaystone reference links of the pinned bip-wayscript.md.

Fetches bip-wayscript.md at commit 411ae094 (PIN-EXT-ext-waystone-pr1-wayscript),
checks its git blob id, extracts every reference definition that points to
github.com/BitcoinWaystone, and reports for each one the HTTP status of the URL,
whether the repository exists, and whether the ref exists. It then lists the
branches of BitcoinWaystone/bips and the blob of the two target files on the
branches where they exist. Uses the public GitHub API without authentication.
"""
import hashlib, json, re, sys, urllib.error, urllib.request

COMMIT = "411ae09456b249a0410ce0a06d2600cd4137f228"
PIN_BLOB = "bbe36819e707c2c717e83e26086d982b05427224"
UA = {"User-Agent": "shrincs-review-linkcheck"}

def get(url):
    try:
        with urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=30) as r:
            return r.status, r.read()
    except urllib.error.HTTPError as e:
        return e.code, b""

st, raw = get(f"https://raw.githubusercontent.com/BitcoinWaystone/bips/{COMMIT}/bip-wayscript.md")
blob = hashlib.sha1(b"blob %d\0" % len(raw) + raw).hexdigest()
print(f"bip-wayscript.md @ {COMMIT[:8]}: HTTP {st}, blob {blob}, matches pin: {blob == PIN_BLOB}")
lines = raw.decode().splitlines()
rx = re.compile(r"^\[([^\]]+)\]: (https://github\.com/BitcoinWaystone/([^/]+)/blob/([^/]+)/(\S+))$")
bad = 0
for n, line in enumerate(lines, 1):
    m = rx.match(line)
    if not m:
        continue
    label, url, repo, ref, path = m.groups()
    s_url, _ = get(url)
    s_repo, _ = get(f"https://api.github.com/repos/BitcoinWaystone/{repo}")
    s_ref, _ = get(f"https://api.github.com/repos/BitcoinWaystone/{repo}/commits/{ref}") if s_repo == 200 else ("-", b"")
    print(f"L{n} [{label}] -> repo {repo} (API {s_repo}), ref {ref} (API {s_ref}), path {path}: URL HTTP {s_url}")
    bad += s_url != 200
s, body = get("https://api.github.com/repos/BitcoinWaystone/bips/branches?per_page=100")
names = [b["name"] for b in json.loads(body)] if s == 200 else []
print("BitcoinWaystone/bips non-BIP branches:", [b for b in names if not b.startswith("bip-0") and b != "master"])
for ref, path in [("2026-12-bip-waystone", "bip-waystone.md"), ("bips-secp521r1", "bip-schnorr-secp521r1.md")]:
    s, body = get(f"https://api.github.com/repos/BitcoinWaystone/bips/contents/{path}?ref={ref}")
    sha = json.loads(body)["sha"] if s == 200 else "-"
    print(f"BitcoinWaystone/bips@{ref}:{path}: API {s}, blob {sha}")
print(f"unresolved BitcoinWaystone reference links: {bad}")
sys.exit(0 if bad == 2 else 1)
