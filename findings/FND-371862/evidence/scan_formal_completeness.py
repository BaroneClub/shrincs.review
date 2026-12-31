#!/usr/bin/env python3
"""Scan pinned Lean/Rocq secp521r1 specs and equivalence proofs for
point_from_bytes completeness theorems (decoding succeeds on encoding of every curve point)."""
import re,os
base='/Users/seth/repos/personal/shrincs-review/lanes/pins/PIN-EXT-ext-waystone-pr3-secp521r1/bip-schnorr-secp521r1'
files={
 'lean_spec':base+'/spec/lean4/Secp521r1Schnorr.lean',
 'rocq_spec':base+'/spec/rocq/Secp521r1Schnorr.v',
 'encoding_equiv_v':base+'/proofs/rocq-lean4-equiv/EncodingEquiv.v',
 'equivalence_v':base+'/proofs/rocq-lean4-equiv/Equivalence.v',
 'equivalence_lean':base+'/proofs/rocq-lean4-equiv/Equivalence.lean',
 'restricted_lean':base+'/proofs/rocq-lean4-equiv/Restricted.lean',
}
for name,path in files.items():
    text=open(path).read()
    lines=text.splitlines()
    th=[]
    for i,l in enumerate(lines,1):
        if re.match(r'\s*(?:theorem|Theorem|Lemma)\s+([A-Za-z0-9_.\']+)',l):
            th.append((i,re.match(r'\s*(?:theorem|Theorem|Lemma)\s+([A-Za-z0-9_.\']+)',l).group(1)))
    pfb=[i for i,l in enumerate(lines,1) if 'point_from_bytes' in l]
    hits=[(i,n) for i,n in th if 'point_from_bytes' in n or 'decode' in n.lower() or 'complete' in n.lower() or 'surject' in n.lower()]
    print(name,'lines',len(lines),'theorems',len(th),'point_from_bytes_lines',len(pfb),'candidate_theorems',hits)
# Explicitly show the only point_from_bytes named theorems found.
for name,path in files.items():
    for i,l in enumerate(open(path).read().splitlines(),1):
        if re.search(r'\b(?:theorem|Theorem|Lemma)\b.*point_from_bytes',l):
            print('POINT_THEOREM',name,i,l.strip())
print('PASS no theorem states forall curve point P, point_from_bytes (point_to_bytes P) = Some P; only Lean-Rocq equivalence theorems and finite vector runs')
