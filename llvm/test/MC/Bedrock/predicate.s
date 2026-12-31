; REQUIRES: bedrock-registered-target
; RUN: llvm-mc -triple=bedrock -show-encoding %s | FileCheck %s
; RUN: llvm-mc -triple=bedrock %s | llvm-mc -triple=bedrock -show-encoding | FileCheck %s
; RUN: llvm-mc -triple=bedrock -show-encoding < %s \
; RUN:   | sed '/.text/d' | sed 's/.*encoding: //g' \
; RUN:   | llvm-mc -triple=bedrock -disassemble -show-encoding | FileCheck %s

; CHECK: pmov [r3++], p1 ; encoding: [0xcb,0xc3,0xf0,0xb4,0x9c]
pmov [r3++], p1
; CHECK: pmov p15, [sp + 8] ; encoding: [0xcb,0xc3,0xff,0x90,0x08]
pmov p15, [sp + 8]
; CHECK: pmov [ds:r4 + r7++ * pbytes], p1 ; encoding: [0xcf,0xc3,0xf0,0xbc,0x80,0x47]
pmov [ds:r4 + r7++ * pbytes], p1
; CHECK: pand p1, p2 ; encoding: [0xc1,0xbc,0x12]
pand p1, p2
; CHECK: por p3, p4 ; encoding: [0xc1,0xbd,0x34]
por p3, p4
; CHECK: pxor p5, p6 ; encoding: [0xc1,0xbe,0x56]
pxor p5, p6
; CHECK: pnot p7 ; encoding: [0xc1,0xbf,0x37]
pnot p7
; CHECK: psel p1, p2, p3 ; encoding: [0xcb,0xf0,0x48,0x01,0x23]
psel p1, p2, p3
; CHECK: ptrue.l p4 ; encoding: [0xc1,0xf4,0x64]
ptrue.l p4
; CHECK: pfalse p5 ; encoding: [0xc1,0xbf,0x25]
pfalse p5
; CHECK: phead.b r1, p2 ; encoding: [0xc7,0xef,0x32,0x12]
phead.b r1, p2
; CHECK: ptail.w r3, p4 ; encoding: [0xc7,0xef,0x73,0x34]
ptail.w r3, p4
; CHECK: pfirst.l p5, r6 ; encoding: [0xc7,0xef,0xb0,0x65]
pfirst.l p5, r6
; CHECK: plast.q p7, r8 ; encoding: [0xc7,0xef,0xf1,0x87]
plast.q p7, r8
; CHECK: pcount.b p9, r10 ; encoding: [0xc7,0xef,0x36,0xa9]
pcount.b p9, r10
; CHECK: pziplo.b p1, p2, p3 ; encoding: [0xcb,0xf2,0x46,0x81,0x23]
pziplo.b p1, p2, p3
; CHECK: pziphi.w p1, p2, p3 ; encoding: [0xcb,0xf2,0x56,0x91,0x23]
pziphi.w p1, p2, p3
; CHECK: puziplo.l p1, p2, p3 ; encoding: [0xcb,0xf2,0x66,0xa1,0x23]
puziplo.l p1, p2, p3
; CHECK: puziphi.q p1, p2, p3 ; encoding: [0xcb,0xf2,0x76,0xb1,0x23]
puziphi.q p1, p2, p3
; CHECK: ptrnlo.b p1, p2, p3 ; encoding: [0xcb,0xf2,0x46,0xc1,0x23]
ptrnlo.b p1, p2, p3
; CHECK: ptrnhi.q p1, p2, p3 ; encoding: [0xcb,0xf2,0x76,0xd1,0x23]
ptrnhi.q p1, p2, p3
; CHECK: punpklo.b p1, p2 ; encoding: [0xc7,0xef,0x34,0x12]
punpklo.b p1, p2
; CHECK: punpkhi.l p1, p2 ; encoding: [0xc7,0xef,0xb5,0x12]
punpkhi.l p1, p2
; CHECK: ppacklo.w p1, p2 ; encoding: [0xc1,0xee,0x12]
ppacklo.w p1, p2
; CHECK: ppackhi.q p1, p2 ; encoding: [0xc1,0xff,0x12]
ppackhi.q p1, p2
; CHECK: pperm.b v31, p2 ; encoding: [0xc7,0xef,0x28,0x5f]
pperm.b v31, p2
; CHECK: pslice.l p1, 63, p2 ; encoding: [0xcb,0xf2,0x67,0x04,0xbf]
pslice.l p1, 63, p2
; CHECK: pslideup.w 5, p1 ; encoding: [0xc7,0xef,0x60,0x45]
pslideup.w 5, p1
; CHECK: pslidedn.q 1, p15 ; encoding: [0xc7,0xef,0xe7,0xc1]
pslidedn.q 1, p15
; CHECK: vpushp vpair0 ; encoding: [0xc1,0xbf,0x40]
vpushp vpair0
; CHECK: vpushp vpair15 ; encoding: [0xc1,0xbf,0x4f]
vpushp vpair15
; CHECK: vpopp vpair8 ; encoding: [0xc1,0xbf,0x58]
vpopp vpair8
; CHECK: ppushp ppair4 ; encoding: [0xc1,0xbf,0x64]
ppushp ppair4
; CHECK: ppopp ppair7 ; encoding: [0xc1,0xbf,0x6f]
ppopp ppair7
