---
id: "FND-356318"
reason_code: "already-known"
authors: [6526666]
created: "2026-12-31T13:42:45Z"
note: "Withdrawn by its finder as a duplicate of FND-323439. That finding, filed on 2026-12-29, already reports the same split between the same two pieces of code: the R4 reference at aba7b302 encodes the stateful leaf index in 5 to 8 bytes where the Hashstone C++ verifier uses 4, at leaf depths 33 to 255, and it shows the rejection in both directions. The seven rows this record adds (depths 63, 64, 65, 70 twice and 255 twice in src/test/data/shrincs_vectors.json) lie inside that range, and FND-196409 already names the same seven rows. The verifier, its header and the vectors file are the same blobs at both Hashstone pins, so this record shows no second defect."
---

Withdrawn by the finder (`already-known`).
