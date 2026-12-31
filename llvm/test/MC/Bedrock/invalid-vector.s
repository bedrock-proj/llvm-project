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
ptestjne p1, p2, [r1]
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
; A conversion has a narrower and a wider size.
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vextsw.w p1, v1, v2
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vtruncl.l p1, v1, v2
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vrevbyte.b p1, v1
; An immediate has the size of the elements, and a count has 6 bits.
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vdup.b 256, v1
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vshl.b p1, 64, v1
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vecadd.b 128, r1
; One operand at most is in memory.
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vneg.b p1, [r1], [r2]
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vshl.b p1, [r1], [r2]
; The address of a gather or a scatter is not an EA. An index alone is an L or a Q
; offset, and only a scaled index has a displacement.
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vgather.b p1, p2, [v3], v4
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vgather.l p1, p2, [r1 + v3 * 8], v4
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vgather.l p1, p2, [r1 + v3 + 8], v4
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vgather.l p1, p2, [r1], v4
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vgather.l p1, p2, [ds:r1 + v3], v4
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vgather.l p1, p2, [r1 + r3 * 4], v4
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vscatter.l p1, p2, v4, [v3 + r1]
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vgather.l p1, p2, [r1 + v3 * r2], v4
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vsave [r3]
; A floating-point size is H, S or D. The source of a conversion has another format.
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vfadd.l p1, v2, v3
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vfcvts.s p1, v2, v3
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vfcvtud.b p1, v2, v3
; A floating-point comparison and an integer one have different conditions.
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vfcmpmi.s p1, v2, v3, p4
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vcmpun.l p1, v2, v3, p4
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vfredadd.s p1, v2, r3
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vfsqrt.s p1, v2, v3
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vpushp vpair16
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vpushp vpair01
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vpopp ppair1
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
ppushp ppair8
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
ppopp vpair1
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vpushp v2
; The scale is the bytes of the tuple.
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vmovuzip.l p1, [ds:r2 + r3 * vbytes], vpair1
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vmovuzip.l p1, [ds:r2 + r3 * 3 * vbytes], vpair1
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vmovuzip.l p1, [ds:r2 + r3 * 5 * vbytes], vpair1
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vmovuzip.l p1, [ds:r2 + r3 * 2 * pbytes], vpair1
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vmov.l p1, [ds:r2 + r3 * 2 * vbytes], v1
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vmovzip.l p1, vtrio16, [r2]
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vmovzip.l p1, vquad16, [r2]
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vmovzip.l p1, v4, [r2]
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
vmov.l p1, vpair1, [r2]
