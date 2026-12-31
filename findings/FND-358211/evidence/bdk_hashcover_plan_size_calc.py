#!/usr/bin/env python3
"""Clean-room deterministic serialization check of Plan::scriptsig_size,
Plan::witness_size, and Plan::satisfaction_weight in SatoshiPortal/bdk-hashcover
(miniscript branch at 6db34cb14f8b40e9a9603f52b5036f554a472d39, src/plan.rs:241-315).
"""

def varint_len(n: int) -> int:
    if n < 0xFD:
        return 1
    if n <= 0xFFFF:
        return 3
    if n <= 0xFFFFFFFF:
        return 5
    return 9

def push_opcode_len(n: int) -> int:
    if n <= 75:
        return 1
    if n <= 255:
        return 2
    if n <= 65535:
        return 3
    return 5

def serialized_witness_size(items: list[int]) -> int:
    return varint_len(len(items)) + sum(varint_len(x) + x for x in items)

def serialized_scriptsig_size(payload_len: int) -> int:
    return varint_len(payload_len) + payload_len

# Single-key example: pk(K) with 33-byte compressed pubkey and 72-byte DER+sighash ECDSA sig.
# redeem_script / witness_script = OP_PUSHBYTES_33 (1) + <33B pk> + OP_CHECKSIG (1) = 35 B.
SIG_LEN = 72
PK_LEN = 33
SCRIPT_LEN = 35  # pk(K)

cases = []

# 1. sh(pk(K)) — DescriptorType::Sh (legacy P2SH)
# Plan::scriptsig_size (L247): witness_size([EcdsaSigPk]) = varint_len(1) + (1 + 72) = 74 B
# Plan::witness_size (L264): 0 B
# Valid P2SH spend (Sh::get_satisfaction, src/descriptor/sh.rs:364): pushes sig (73 B) + redeem_script (36 B) = 109 B payload -> 110 B serialized
# Note: Plan::satisfy (src/plan.rs:284-298) also omits redeem_script for DescriptorType::Sh (74 B serialized, invalid P2SH).
sh_plan_ss = serialized_witness_size([SIG_LEN])
sh_plan_wit = 0
sh_valid_ss = serialized_scriptsig_size((push_opcode_len(SIG_LEN) + SIG_LEN) + (push_opcode_len(SCRIPT_LEN) + SCRIPT_LEN))
sh_valid_wit = 0
cases.append(("sh(pk(K)) [vs valid P2SH spend]", sh_plan_ss, sh_valid_ss, sh_plan_wit, sh_valid_wit))

# 2. wsh(pk(K)) — DescriptorType::Wsh (native P2WSH)
# Plan::scriptsig_size (L255): 1 B | Actual unsigned_script_sig: empty -> 1 B serialized
# Plan::witness_size (L262): witness_size([EcdsaSigPk]) = 74 B
# Plan::satisfy (L303-314): pushes 35 B witness_script -> witness = [72, 35] -> 110 B serialized
wsh_plan_ss, wsh_act_ss = 1, serialized_scriptsig_size(0)
wsh_plan_wit = serialized_witness_size([SIG_LEN])
wsh_act_wit = serialized_witness_size([SIG_LEN, SCRIPT_LEN])
cases.append(("wsh(pk(K)) [vs Plan::satisfy]", wsh_plan_ss, wsh_act_ss, wsh_plan_wit, wsh_act_wit))

# 3. sh(wsh(pk(K))) — DescriptorType::ShWsh (wrapped P2SH-P2WSH)
# Plan::scriptsig_size (L253): 1 + 1 + 1 + 32 = 35 B
# Actual unsigned_script_sig (src/descriptor/sh.rs:328-334): OP_PUSHBYTES_34 (1) + OP_0 (1) + OP_PUSHBYTES_32 (1) + <32B hash> = 35 B payload -> 36 B serialized
# Plan::witness_size (L262): 74 B | Actual Plan::satisfy (L303-314): 110 B serialized
shwsh_plan_ss, shwsh_act_ss = 1 + 1 + 1 + 32, serialized_scriptsig_size(1 + 1 + 1 + 32)
shwsh_plan_wit = serialized_witness_size([SIG_LEN])
shwsh_act_wit = serialized_witness_size([SIG_LEN, SCRIPT_LEN])
cases.append(("sh(wsh(pk(K))) [vs Plan::satisfy]", shwsh_plan_ss, shwsh_act_ss, shwsh_plan_wit, shwsh_act_wit))

# 4. sh(wpkh(K)) — DescriptorType::ShWpkh (wrapped P2SH-P2WPKH)
# Plan::scriptsig_size (L251): 1 + 1 + 1 + 20 = 23 B
# Actual unsigned_script_sig (src/descriptor/sh.rs:335-340): OP_PUSHBYTES_22 (1) + OP_0 (1) + OP_PUSHBYTES_20 (1) + <20B hash> = 23 B payload -> 24 B serialized
# Plan::witness_size (L262): witness_size([72, 33]) = 108 B | Actual Plan::satisfy (L302): 108 B
shwpkh_plan_ss, shwpkh_act_ss = 1 + 1 + 1 + 20, serialized_scriptsig_size(1 + 1 + 1 + 20)
shwpkh_plan_wit = serialized_witness_size([SIG_LEN, PK_LEN])
shwpkh_act_wit = serialized_witness_size([SIG_LEN, PK_LEN])
cases.append(("sh(wpkh(K)) [vs Plan::satisfy]", shwpkh_plan_ss, shwpkh_act_ss, shwpkh_plan_wit, shwpkh_act_wit))

print(f"{'Descriptor':35s} | {'Plan SS':>7s} {'Act SS':>7s} {'dSS':>4s} | {'Plan Wit':>8s} {'Act Wit':>8s} {'dWit':>5s} | {'Plan WU':>7s} {'Act WU':>7s} {'dWU':>5s}")
print("-" * 110)
for name, pss, ass, pw, aw in cases:
    pwu = pw + 4 * pss
    awu = aw + 4 * ass
    print(f"{name:35s} | {pss:7d} {ass:7d} {ass-pss:+4d} | {pw:8d} {aw:8d} {aw-pw:+5d} | {pwu:7d} {awu:7d} {awu-pwu:+5d}")

# Larger script example: 300-byte witness/redeem script
L300 = 300
print(f"\nScaling at L_script = {L300} B:")
print(f"  sh(...)     delta = {4 * (push_opcode_len(L300) + L300) + 8} WU (incl. +8 WU varint crossing >252 B)")
print(f"  wsh(...)    delta = {varint_len(L300) + L300} WU")
print(f"  sh(wsh(...))delta = {4 + varint_len(L300) + L300} WU")
print(f"  sh(wpkh(.)) delta = 4 WU (constant)")
