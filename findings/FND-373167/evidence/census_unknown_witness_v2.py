#!/usr/bin/env python3
"""census_unknown_witness_v2.py -- is a transaction that PAYS a 32-byte witness
version 2 program standard (relayed by a default Bitcoin Core node), and is a
SPEND of such an output non-standard, in each bitcoin/bitcoin release?

Reads, per release tag, three files at that tag (read-only, no code executed):
  src/script/standard.cpp        Solver(): type given to a non-{v0,20B/32B} witness program
  src/policy/policy.cpp          IsStandard(scriptPubKey) / AreInputsStandard()
  src/policy/policy.h            STANDARD_SCRIPT_VERIFY_FLAGS
  test/functional/p2p_segwit.py  test_segwit_versions(): the acceptance assertions

Verdict columns:
  pay_standard  -- a tx whose output is `OP_2 <32 bytes>` passes IsStandardTx
                   (reason string on failure is "scriptpubkey")
  spend_nonstd  -- spending that output is refused by default policy

Run: python3 census_unknown_witness_v2.py      (needs network + git)
"""
import os, re, subprocess, sys

TAGS = ["v0.13.1", "v0.14.0", "v0.15.0", "v0.16.0", "v0.16.3", "v0.17.0", "v0.18.0",
        "v0.19.0", "v0.20.0", "v0.21.0", "v0.21.1", "v22.0", "v23.0", "v24.0", "v25.0",
        "v26.0", "v27.0", "v28.0", "v29.0", "v30.0"]
CACHE = os.environ.get("CENSUS_CACHE", os.path.join(os.path.dirname(os.path.abspath(__file__)), "_tag_cache"))

def fetch(tag, path):
    name = os.path.join(CACHE, tag, path.replace("/", "_"))
    if os.path.exists(name):
        return open(name, encoding="utf-8", errors="replace").read()
    os.makedirs(os.path.dirname(name), exist_ok=True)
    url = f"https://raw.githubusercontent.com/bitcoin/bitcoin/{tag}/{path}"
    r = subprocess.run(["curl", "-sf", url], capture_output=True)
    if r.returncode != 0 or not r.stdout:
        return None
    open(name, "wb").write(r.stdout)
    return r.stdout.decode("utf-8", "replace")

def blob(tag, path):
    p = os.path.join(CACHE, tag, path.replace("/", "_"))
    if not os.path.exists(p):
        return "missing"
    return subprocess.run(["git", "hash-object", p], capture_output=True, text=True).stdout.strip()

def body(src, header_re):
    m = re.search(header_re, src) if src else None
    if not m:
        return None
    i = src.find("{", m.start())
    depth = 0
    for j in range(i, len(src)):
        if src[j] == "{":
            depth += 1
        elif src[j] == "}":
            depth -= 1
            if depth == 0:
                return src[m.start():j + 1]
    return None

rows = []
for tag in TAGS:
    sc = fetch(tag, "src/script/standard.cpp")
    if not sc:
        sc = fetch(tag, "src/script/solver.cpp")  # Solver() moved here in v26.0
    pol = fetch(tag, "src/policy/policy.cpp")
    polh = fetch(tag, "src/policy/policy.h")
    test = fetch(tag, "test/functional/p2p_segwit.py")
    solver = body(sc, r"(?:bool|txnouttype|TxoutType) Solver\(const CScript& scriptPubKey")
    isst = body(pol, r"bool IsStandard\(const CScript& scriptPubKey")
    # (1) Solver: does an unknown-version witness program get its own type?
    solver_unknown = bool(solver and "WITNESS_UNKNOWN" in solver)
    # (2) output-side: does IsStandard reject that type?
    isst_rejects = bool(isst and "WITNESS_UNKNOWN" in isst)
    # pre-0.16 form: Solver() returns false for non-v0 witness programs
    solver_false_for_v2 = bool(solver and re.search(
        r"witnessversion == 0 && witnessprogram\.size\(\) == 32\)[\s\S]{0,200}return false;", solver))
    pay_standard = (not isst_rejects) and (solver_unknown or not solver_false_for_v2) and bool(isst)
    # (3) spend side: discourage flag in the standard flag set, and AreInputsStandard
    flag = bool(polh and re.search(r"STANDARD_SCRIPT_VERIFY_FLAGS[\s\S]{0,2000}DISCOURAGE_UPGRADABLE_WITNESS_PROGRAM", polh))
    arein = bool(pol and re.search(r"bool AreInputsStandard[\s\S]{0,1500}WITNESS_UNKNOWN", pol))
    # (4) upstream functional-test assertion for the version-1/2 payment (tx2) on the std node
    tstat = "?"
    if test:
        i = test.find("def test_segwit_versions")
        j = test.find("\n    def ", i + 10)
        seg = test[i:j]
        for line in seg.split("\n"):
            if "std_node" in line and "tx2" in line:
                tstat = "accepted=True" if "accepted=True" in line else ("accepted=False" if "accepted=False" in line else "?")
    rows.append(dict(tag=tag, pay_standard=pay_standard, isst_rejects=isst_rejects,
                     solver_unknown=solver_unknown, solver_false_for_v2=solver_false_for_v2,
                     spend_nonstd=(flag or arein), discourage_flag=flag, areinputs=arein,
                     std_node_tx2=tstat,
                     policy_cpp=blob(tag, "src/policy/policy.cpp"),
                     standard_cpp=blob(tag, "src/script/standard.cpp")))

hdr = f"{'release':10} {'pay-std':8} {'isstd-rej':9} {'solver-unk':10} {'solver-false':12} {'spend-nonstd':12} {'std-node tx2':13} policy.cpp"
print(hdr)
print("-" * len(hdr))
for r in rows:
    print(f"{r['tag']:10} {str(r['pay_standard']):8} {str(r['isst_rejects']):9} "
          f"{str(r['solver_unknown']):10} {str(r['solver_false_for_v2']):12} "
          f"{str(r['spend_nonstd']):12} {r['std_node_tx2']:13} {r['policy_cpp']}")
