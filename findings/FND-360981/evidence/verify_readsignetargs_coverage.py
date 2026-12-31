#!/usr/bin/env python3
"""Reproducible evidence for ASK-039795 (task TASK-1005911, lease LSE-412637).

Question: "Do unit tests verify that ReadSigNetArgs preserves signet seed
values while storing pow_target_spacing for a valid custom signet?"

Method: fresh clone-inspection of the pinned tree; no code from the reviewed
repository is executed. Every check below prints its own result; the last line
is ALL CHECKS PASSED only if every expected result held.
"""
import subprocess
import sys

REPO = "bitcoin-dev"
COMMIT = "d8b78453361927175ce9c3c4465bd9294659f26a"

failures = []


def run(*args):
    r = subprocess.run(["git", "-C", REPO, *args], capture_output=True, text=True)
    return r.stdout.rstrip("\n")


def check(label, ok, detail=""):
    print(f"[{'PASS' if ok else 'FAIL'}] {label}")
    if not ok:
        failures.append(label)
    if detail:
        print(detail)
    print()


print("== State of the working tree ==")
head = run("rev-parse", "HEAD")
print("git rev-parse HEAD =", head)
check("HEAD is the pinned commit", head == COMMIT)

status = run("status", "--porcelain")
check("working tree is clean (git status --porcelain empty)", status == "", status)

print()
print("== Blob hashes of the pinned files (git hash-object / rev-parse) ==")
FILES = [
    "src/chainparams.cpp",
    "src/chainparamsbase.cpp",
    "src/kernel/chainparams.cpp",
    "src/kernel/chainparams.h",
    "src/kernel/bitcoinkernel.cpp",
    "src/test/validation_tests.cpp",
    "src/test/pow_tests.cpp",
    "src/test/p2mr_tests.cpp",
    "src/test/versionbits_tests.cpp",
    "src/test/blockmanager_tests.cpp",
    "src/test/kernel/test_kernel.cpp",
    "src/test/fuzz/signet.cpp",
    "test/functional/feature_signet.py",
    "test/functional/tool_signet_miner.py",
    "doc/p2mr-pqc.md",
]
blob_of = {}
for f in FILES:
    b = run("rev-parse", f"HEAD:{f}")
    blob_of[f] = b
    print(f"{b}  {f}")
print()


def grep(pattern, *paths):
    return run("grep", "-n", "-E", pattern, "--", *paths) or ""


print("== Search 1: the two option fields of the question, in the unit-test and bench trees ==")
for pathset in (["src/test", "src/bench"],):
    out = grep(r"pow_target_spacing|signetseednode", *pathset)
    check(
        "no pow_target_spacing / signetseednode match in " + " ".join(pathset),
        out == "",
        out if out else "(no output)",
    )

print("== Search 2: the seeds container the parser fills, in the unit-test tree ==")
out = grep(r"vSeeds|DNSSeeds|GetDNSSeeds", "src/test")
check("no vSeeds / DNSSeeds / GetDNSSeeds match in src/test", out == "",
      out if out else "(no output)")

print("== Search 3: the option names, anywhere in src/ ==")
for pat in (r"signetseednode", r"signetblocktime"):
    out = run("grep", "-n", "-E", pat, "--", "src")
    print(f"-- git grep -n -E {pat!r} -- src")
    print(out if out else "(no output)")
    print()

print("== Search 4: the option names, in the functional test tree (test/) ==")
for pat in (r"signetseednode", r"signetblocktime"):
    out = run("grep", "-n", "-E", pat, "--", "test")
    print(f"-- git grep -n -E {pat!r} -- test")
    print(out if out else "(no output)")
    print()

out = grep(r"signetseednode", "test", "src/test", "src/bench")
check("no -signetseednode use anywhere in the test trees", out == "",
      out if out else "(no output)")

print("== Search 5: every unit-test construction site of signet chain parameters ==")
print("-- git grep -n -E 'CreateChainParams|ChainType::SIGNET|btck_chain_parameters_create' -- src/test")
out = run("grep", "-n", "-E",
          r"CreateChainParams|ChainType::SIGNET|btck_chain_parameters_create",
          "--", "src/test")
print(out)
print()

print("== Search 6: 'signet' in the fuzz targets ==")
print("-- git grep -n -i -E 'signet' -- src/test/fuzz")
out = run("grep", "-n", "-i", "-E", "signet", "--", "src/test/fuzz")
print(out if out else "(no output)")
print()


def show(path, first, last):
    print(f"----- {path} lines {first}-{last} -----")
    r = subprocess.run(["git", "-C", REPO, "show", f"HEAD:{path}"],
                       capture_output=True, text=True)
    lines = r.stdout.splitlines()
    for i in range(first, last + 1):
        print(f"{i:5d}| {lines[i-1]}")
    print()


print("== The parser under question: src/chainparams.cpp (ReadSigNetArgs) ==")
show("src/chainparams.cpp", 107, 135)

print("== The options struct: src/kernel/chainparams.h (SigNetOptions) ==")
show("src/kernel/chainparams.h", 149, 155)

print("== The consumer: src/kernel/chainparams.cpp (SigNetParams seeds + spacing) ==")
show("src/kernel/chainparams.cpp", 477, 509)
show("src/kernel/chainparams.cpp", 521, 522)

print("== The C-API builder: src/kernel/bitcoinkernel.cpp (create_signet) ==")
show("src/kernel/bitcoinkernel.cpp", 863, 871)

print("== Unit test 1: src/test/validation_tests.cpp (signet_parse_tests, challenge only) ==")
show("src/test/validation_tests.cpp", 62, 121)

print("== Unit test 2: src/test/pow_tests.cpp (sanity_check_chainparams; SIGNET case) ==")
show("src/test/pow_tests.cpp", 160, 186)
show("src/test/pow_tests.cpp", 200, 213)

print("== Unit test 3: src/test/kernel/test_kernel.cpp (C-API chainparams test) ==")
show("src/test/kernel/test_kernel.cpp", 670, 685)

print("== The only passing-blocktime test code: feature_signet.py (rejected startups) ==")
show("test/functional/feature_signet.py", 104, 114)

print("== The help text of the two options: src/chainparamsbase.cpp ==")
show("src/chainparamsbase.cpp", 26, 27)

print()
if failures:
    print("FAILED:", "; ".join(failures))
    sys.exit(1)
print("ALL CHECKS PASSED")
