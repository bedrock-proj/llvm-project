; REQUIRES: bedrock-registered-target
; RUN: not llvm-mc -triple=bedrock %s -o /dev/null 2>&1 | FileCheck %s

; A predicate governs each form with a memory operand.
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vmov [r1], v0
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vmov.l p0, v32, v0
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vmov.l p16, v1, v0
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vadd.l r0, v1, v0
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vadd.l p0, r1, v0
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vadd.l p0, [r1], [r2]
; The scale of a vector is not a number.
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vadd.l p0, [ds:r1 + r2 * 16], v0
; The target of PLOOP is a displacement.
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
ploop.l r1, r2, p0, [r3]
; The target of a predicate branch is a displacement.
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
bpany p1, [r1]
; No element is twice Q or half of B.
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
punpklo.q p1, p2
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
ppackhi.b p1, p2
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
pslideup.b 64, p1
; The index of a vector counts vectors, and the index of a predicate counts
; predicates.
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vadd.l p0, [ds:r1 + r2 * 4], v0
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vadd.l p0, [ds:r1 + r2 * pbytes], v0
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
pmov [ds:r4 + r7 * 2], p1
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
pmov [ds:r4 + r7 * vbytes], p1
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
mov.l [ds:r4 + r7 * vbytes], r1
