; REQUIRES: bedrock-registered-target
; RUN: llvm-mc -triple=bedrock -show-encoding %s | FileCheck %s
; RUN: llvm-mc -triple=bedrock %s | llvm-mc -triple=bedrock -show-encoding | FileCheck %s
; RUN: llvm-mc -triple=bedrock -show-encoding < %s \
; RUN:   | sed '/.text/d' | sed 's/.*encoding: //g' \
; RUN:   | llvm-mc -triple=bedrock -disassemble -show-encoding | FileCheck %s

; An index counts tuples of vectors.
; CHECK: vmovuzip.b p1, [r0], vpair0 ; encoding: [0xcb,0xf2,0xc4,0x10,0x00]
vmovuzip.b p1, [r0], vpair0
; CHECK: vmovuzip.w p2, [r0], vpair15 ; encoding: [0xcb,0xf2,0xd4,0x27,0x80]
vmovuzip.w p2, [r0], vpair15
; CHECK: vmovuzip.l p3, [r0], vtrio0 ; encoding: [0xcb,0xf2,0xe6,0x30,0x00]
vmovuzip.l p3, [r0], vtrio0
; CHECK: vmovuzip.q p4, [r0], vtrio7 ; encoding: [0xcb,0xf2,0xf6,0x43,0x80]
vmovuzip.q p4, [r0], vtrio7
; CHECK: vmovuzip.b p5, [r0], vquad0 ; encoding: [0xcb,0xf2,0xc6,0x58,0x00]
vmovuzip.b p5, [r0], vquad0
; CHECK: vmovuzip.b p15, [r0], vquad7 ; encoding: [0xcb,0xf2,0xc6,0xfb,0x80]
vmovuzip.b p15, [r0], vquad7
; CHECK: vmovzip.b p1, vpair1, [r0] ; encoding: [0xcb,0xf2,0xc5,0x10,0x80]
vmovzip.b p1, vpair1, [r0]
; CHECK: vmovzip.l p1, vtrio1, [r0] ; encoding: [0xcb,0xf2,0xe7,0x10,0x80]
vmovzip.l p1, vtrio1, [r0]
; CHECK: vmovzip.q p1, vquad1, [r0] ; encoding: [0xcb,0xf2,0xf7,0x18,0x80]
vmovzip.q p1, vquad1, [r0]
; CHECK: vmovuzip.b p1, [r1++], vtrio0 ; encoding: [0xcf,0xf2,0xc6,0x10,0x34,0x8c]
vmovuzip.b p1, [r1++], vtrio0
; CHECK: vmovuzip.l p4, [ds:r2 + r3 * 2 * vbytes], vpair15 ; encoding: [0xd3,0xf2,0xe4,0x47,0xbc,0x82,0x23]
vmovuzip.l p4, [ds:r2 + r3 * 2 * vbytes], vpair15
; CHECK: vmovzip.q p15, vtrio7, [ds:r2 + r3 * 3 * vbytes + 4] ; encoding: [0xd7,0xf2,0xf7,0xf3,0xb8,0x82,0x23,0x04]
vmovzip.q p15, vtrio7, [ds:r2 + r3 * 3 * vbytes + 4]
; CHECK: vmovzip.b p0, vquad2, [ds:r2 + r3 * 4 * vbytes]
vmovzip.b p0, vquad2, [ds:r2 + r3 * 4 * VBYTES]
; A trio or a quad starts at any even register, and v0 follows v31.
; CHECK: vmovuzip.l p3, [r0], vtrio15 ; encoding: [0xcb,0xf2,0xe6,0x37,0x80]
vmovuzip.l p3, [r0], vtrio15
; CHECK: vmovzip.l p3, vquad15, [r0] ; encoding: [0xcb,0xf2,0xe7,0x3f,0x80]
vmovzip.l p3, vquad15, [r0]
