Evidence for FND-368815 (TASK-1008365 / LSE-420690, target SPC-docs-state-md-robust-storage, pin PIN-R4-bip).

Files
  state.md                        bip-XXXX/docs/state.md at SHRINCS/bips 7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de
                                  (PIN-R4-bip). git blob 67ab237bca8c7b68ae73153e3ab4020737dc9e9d,
                                  SHA-256 bc3e2da0e97c83e34f27ecd639478bf215a1a7f698034f62cd8d0a90e1eeb641,
                                  199 lines.
  check_reuse_probability.py      verification model, sections A-D (see below).
  reuse_probability_output.txt    run output: 37/37 PASS, exit 0.

Reproduce (no network, deterministic; run from this directory):
  docker run --rm --network none -v "$PWD:/work" python:3.12-slim \
    python3 /work/check_reuse_probability.py /work FND368815
  # identical byte-for-byte under -W error:
  docker run --rm --network none -v "$PWD:/work" python:3.12-slim \
    python3 -W error /work/check_reuse_probability.py /work FND368815

Model sections
  A.  Re-reads the pinned state.md: line count, git blob hash, SHA-256, the spans
      the question relies on (L34, L153, L154, L175), and ten negative controls
      showing the text names no failure probability.
  B.  Exact rational arithmetic: p = 1/1000; independent P(reuse) = p^3 = 1/10^9;
      shared-pair P(reuse) = p^2 = 1/10^6; ratio 1000; general rule P = p^k.
  C.  Monte Carlo logic check at q = 0.5, 4,000,000 trials, fixed seeds:
      reuse iff every failure unit stale; one shared pair + one single reuses
      exactly twice as often as three independent units (each estimate within
      4 standard errors).
  D.  Recomputes the asker's numbers from the stated rate.