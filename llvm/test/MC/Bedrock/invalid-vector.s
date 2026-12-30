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
; The scale is the size of an element.
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vadd.l p0, [ds:r1 + r2 * 16], v0
; The target of PLOOP is a displacement.
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
ploop.l r1, r2, p0, [r3]
