; REQUIRES: bedrock-registered-target
; RUN: llvm-mc -triple=bedrock -show-encoding %s | FileCheck %s
; RUN: llvm-mc -triple=bedrock %s | llvm-mc -triple=bedrock -show-encoding | FileCheck %s
; RUN: llvm-mc -triple=bedrock -show-encoding < %s \
; RUN:   | sed '/.text/d' | sed 's/.*encoding: //g' \
; RUN:   | llvm-mc -triple=bedrock -disassemble -show-encoding | FileCheck %s

; The operations of two and of three operands. A size is a floating-point format.
; CHECK: vfadd.h p1, v2, v3 ; encoding: [0xcb,0xf7,0xd1,0x04,0x43]
vfadd.h p1, v2, v3
; CHECK: vfadd.s p1, [r4++], v3 ; encoding: [0xd3,0xf8,0x30,0x82,0x11,0xb4,0xa4]
vfadd.s p1, [r4++], v3
; CHECK: vfadd.d p1, v2, [sp + 8] ; encoding: [0xd3,0xf8,0x30,0xc3,0x11,0x10,0x08]
vfadd.d p1, v2, [sp + 8]
; CHECK: vfsub.s p1, v2, v3 ; encoding: [0xcb,0xf7,0xe1,0x44,0x43]
vfsub.s p1, v2, v3
; CHECK: vfmul.d p1, v2, v3 ; encoding: [0xcb,0xf7,0xf1,0x84,0x43]
vfmul.d p1, v2, v3
; CHECK: vfdiv.s p1, [ds:r4 + r7++ * vbytes], v3 ; encoding: [0xd7,0xf8,0x03,0x90,0x11,0xbc,0x80,0x47]
vfdiv.s p1, [ds:r4 + r7++ * vbytes], v3
; CHECK: vfmin.h p1, v2, v3 ; encoding: [0xcb,0xf3,0x1f,0xc4,0x43]
vfmin.h p1, v2, v3
; CHECK: vfmax.d p1, v2, v3 ; encoding: [0xcb,0xf3,0x3f,0x84,0x43]
vfmax.d p1, v2, v3
; CHECK: vfcopysign.s p1, v2, v3 ; encoding: [0xcb,0xf3,0x68,0xc4,0x43]
vfcopysign.s p1, v2, v3
; CHECK: vfmadd.s p1, v2, v3, v4 ; encoding: [0xcb,0xf3,0x20,0x88,0x64]
vfmadd.s p1, v2, v3, v4
; CHECK: vfmsub.d p1, v2, v3, v4 ; encoding: [0xcb,0xf3,0x70,0x88,0x64]
vfmsub.d p1, v2, v3, v4
; CHECK: vfnmadd.h p1, v2, v3, v4 ; encoding: [0xcb,0xf3,0x90,0x88,0x64]
vfnmadd.h p1, v2, v3, v4
; CHECK: vfnmsub.s p1, v2, v3, v4 ; encoding: [0xcb,0xf3,0xe0,0x88,0x64]
vfnmsub.s p1, v2, v3, v4

; One register is the source and the destination, or one of the two is in memory.
; CHECK: vfsqrt.s p1, v2 ; encoding: [0xc7,0xef,0xac,0x22]
vfsqrt.s p1, v2
; CHECK: vfsqrt.d p1, [r4], v2 ; encoding: [0xcf,0xf8,0x03,0xd4,0x11,0x04]
vfsqrt.d p1, [r4], v2
; CHECK: vfsqrt.h p1, v2, [r4] ; encoding: [0xcf,0xf8,0x03,0x55,0x11,0x04]
vfsqrt.h p1, v2, [r4]
; CHECK: vfabs.s p1, v2 ; encoding: [0xcb,0xf7,0xe0,0xc4,0x22]
vfabs.s p1, v2
; CHECK: vfneg.d p1, [r4], v2 ; encoding: [0xcf,0xf8,0x30,0xc8,0x11,0x04]
vfneg.d p1, [r4], v2
; CHECK: vfint.h p1, v2, [--r4] ; encoding: [0xd3,0xf8,0x30,0x45,0x11,0x34,0xa5]
vfint.h p1, v2, [--r4]
; CHECK: vfround.s p1, v2 ; encoding: [0xc7,0xef,0xaa,0x22]
vfround.s p1, v2
; CHECK: vftrunc.s p1, v2 ; encoding: [0xc7,0xef,0xae,0x22]
vftrunc.s p1, v2
; CHECK: vffloor.d p1, v2 ; encoding: [0xc7,0xef,0xdc,0x22]
vffloor.d p1, v2
; CHECK: vfceil.h p1, v2 ; encoding: [0xc7,0xef,0x5e,0x22]
vfceil.h p1, v2
; CHECK: vfclass.s p1, v2 ; encoding: [0xc7,0xef,0xa8,0x22]
vfclass.s p1, v2

; The size of a conversion is the format of its source.
; CHECK: vfcvts.h p1, v2, v3 ; encoding: [0xcb,0xf2,0x93,0x84,0x43]
vfcvts.h p1, v2, v3
; CHECK: vfcvts.d p1, v2, v3 ; encoding: [0xcb,0xf2,0xb3,0x84,0x43]
vfcvts.d p1, v2, v3
; CHECK: vfcvts.l p1, v2, v3 ; encoding: [0xcb,0xf2,0xa3,0x44,0x43]
vfcvts.l p1, v2, v3
; CHECK: vfcvts.q p1, v2, v3 ; encoding: [0xcb,0xf2,0xb3,0x44,0x43]
vfcvts.q p1, v2, v3
; CHECK: vfcvtd.s p1, v2, v3 ; encoding: [0xcb,0xf2,0xa7,0x04,0x43]
vfcvtd.s p1, v2, v3
; CHECK: vfcvtd.q p1, v2, v3 ; encoding: [0xcb,0xf2,0xb4,0x44,0x43]
vfcvtd.q p1, v2, v3
; CHECK: vfcvth.d p1, v2, v3 ; encoding: [0xcb,0xf2,0xb4,0x04,0x43]
vfcvth.d p1, v2, v3
; CHECK: vfcvth.l p1, v2, v3 ; encoding: [0xcb,0xf2,0xa3,0xc4,0x43]
vfcvth.l p1, v2, v3
; CHECK: vfcvtus.l p1, v2, v3 ; encoding: [0xcb,0xf2,0xa2,0x84,0x43]
vfcvtus.l p1, v2, v3
; CHECK: vfcvtud.q p1, v2, v3 ; encoding: [0xcb,0xf2,0xb3,0x04,0x43]
vfcvtud.q p1, v2, v3
; CHECK: vfcvtuh.l p1, v2, v3 ; encoding: [0xcb,0xf2,0xa2,0xc4,0x43]
vfcvtuh.l p1, v2, v3
; CHECK: vfcvtl.h p1, v2, v3 ; encoding: [0xcb,0xf2,0x95,0x04,0x43]
vfcvtl.h p1, v2, v3
; CHECK: vfcvtul.s p1, v2, v3 ; encoding: [0xcb,0xf2,0xa5,0x44,0x43]
vfcvtul.s p1, v2, v3
; CHECK: vfcvtq.d p1, v2, v3 ; encoding: [0xcb,0xf2,0xb4,0x84,0x43]
vfcvtq.d p1, v2, v3
; CHECK: vfcvtuq.h p1, v2, v3 ; encoding: [0xcb,0xf2,0x94,0xc4,0x43]
vfcvtuq.h p1, v2, v3

; A comparison takes a floating-point condition.
; CHECK: vfcmpf.s p1, v2, v3, p4 ; encoding: [0xcb,0xf5,0x80,0x50,0x43]
vfcmpf.s p1, v2, v3, p4
; CHECK: vfcmpgt.s p1, v2, v3, p4 ; encoding: [0xcb,0xf5,0x84,0x50,0x43]
vfcmpgt.s p1, v2, v3, p4
; CHECK: vfcmpeq.s p1, v2, [r4], p4 ; encoding: [0xcf,0xf8,0x26,0x21,0x41,0x04]
vfcmpeq.s p1, v2, [r4], p4
; CHECK: vfcmpge.h p1, v2, v3, p4 ; encoding: [0xcb,0xf5,0x4c,0x50,0x43]
vfcmpge.h p1, v2, v3, p4
; CHECK: vfcmplt.s p1, v2, v3, p4 ; encoding: [0xcb,0xf5,0x90,0x50,0x43]
vfcmplt.s p1, v2, v3, p4
; CHECK: vfcmplg.s p1, v2, v3, p4 ; encoding: [0xcb,0xf5,0x94,0x50,0x43]
vfcmplg.s p1, v2, v3, p4
; CHECK: vfcmple.s p1, v2, v3, p4 ; encoding: [0xcb,0xf5,0x98,0x50,0x43]
vfcmple.s p1, v2, v3, p4
; CHECK: vfcmpor.d p1, v2, v3, p4 ; encoding: [0xcb,0xf5,0xdc,0x50,0x43]
vfcmpor.d p1, v2, v3, p4
; CHECK: vfcmpun.s p1, v2, v3, p4 ; encoding: [0xcb,0xf5,0xa0,0x50,0x43]
vfcmpun.s p1, v2, v3, p4
; CHECK: vfcmpugt.s p1, v2, v3, p4 ; encoding: [0xcb,0xf5,0xa4,0x50,0x43]
vfcmpugt.s p1, v2, v3, p4
; CHECK: vfcmpueq.s p1, v2, v3, p4 ; encoding: [0xcb,0xf5,0xa8,0x50,0x43]
vfcmpueq.s p1, v2, v3, p4
; CHECK: vfcmpuge.s p1, v2, v3, p4 ; encoding: [0xcb,0xf5,0xac,0x50,0x43]
vfcmpuge.s p1, v2, v3, p4
; CHECK: vfcmpult.s p1, v2, v3, p4 ; encoding: [0xcb,0xf5,0xb0,0x50,0x43]
vfcmpult.s p1, v2, v3, p4
; CHECK: vfcmpne.s p1, v2, [r4++], p4 ; encoding: [0xd3,0xf8,0x26,0xd1,0x41,0x34,0xa4]
vfcmpne.s p1, v2, [r4++], p4
; CHECK: vfcmpule.s p1, v2, v3, p4 ; encoding: [0xcb,0xf5,0xb8,0x50,0x43]
vfcmpule.s p1, v2, v3, p4
; CHECK: vfcmpt.s p1, v2, v3, p4 ; encoding: [0xcb,0xf5,0xbc,0x50,0x43]
vfcmpt.s p1, v2, v3, p4

; One value is in an F register.
; CHECK: vfredadd.s p1, v2, f3 ; encoding: [0xcb,0xf3,0x6e,0x82,0x62]
vfredadd.s p1, v2, f3
; CHECK: vfredmin.d p1, [r4++], f3 ; encoding: [0xd3,0xf8,0x03,0xfa,0x89,0xb4,0xa4]
vfredmin.d p1, [r4++], f3
; CHECK: vfredmax.h p1, v2, f3 ; encoding: [0xcb,0xf3,0x5d,0xc2,0x62]
vfredmax.h p1, v2, f3
; CHECK: vfdup.d f3, v2 ; encoding: [0xc7,0xef,0xd6,0x62]
vfdup.d f3, v2
; CHECK: vfextract.s v2, r3, f4 ; encoding: [0xcb,0xf2,0xa7,0xe6,0x82]
vfextract.s v2, r3, f4
; CHECK: vfinsert.h f4, r3, v2 ; encoding: [0xcb,0xf2,0x97,0xc8,0x62]
vfinsert.h f4, r3, v2
