; REQUIRES: bedrock-registered-target
; RUN: llvm-mc -triple=bedrock -show-encoding %s | FileCheck %s
; RUN: llvm-mc -triple=bedrock %s | llvm-mc -triple=bedrock -show-encoding | FileCheck %s
; RUN: llvm-mc -triple=bedrock -show-encoding < %s \
; RUN:   | sed '/.text/d' | sed 's/.*encoding: //g' \
; RUN:   | llvm-mc -triple=bedrock -disassemble -show-encoding | FileCheck %s

; CHECK: vmov v1, v2 ; encoding: [0xc7,0xee,0x04,0x22]
vmov v1, v2
; CHECK: vmov.b p0, v0, v31 ; encoding: [0xcb,0xf2,0x87,0x40,0x1f]
vmov.b p0, v0, v31
; CHECK: vmov.l p3, v31, v0 ; encoding: [0xcb,0xf2,0xa7,0x4f,0xe0]
VMOV.L P3, V31, V0
; CHECK: vmov.q p15, [r4++], v31 ; encoding: [0xd3,0xf8,0x02,0xdf,0xff,0xb4,0xa4]
vmov.q p15, [r4++], v31
; CHECK: vmov.w p1, v16, [ds:r2 + --r3 * vbytes + 4] ; encoding: [0xdb,0xf8,0x02,0x5e,0x18,0x38,0x81,0x23,0x04]
vmov.w p1, v16, [ds:r2 + --r3 * vbytes + 4]
; CHECK: vadd.l p0, v17, v2 ; encoding: [0xcb,0xf7,0xe0,0x02,0x22]
vadd.l p0, v17, v2
; CHECK: vadd.l p0, [sp + 8], v0 ; encoding: [0xd3,0xf8,0x05,0x80,0x00,0x10,0x08]
vadd.l p0, [sp + 8], v0
; CHECK: vadd.b p2, v30, [--r5] ; encoding: [0xd3,0xf8,0x05,0x01,0x2f,0x34,0xad]
vadd.b p2, v30, [--r5]
; CHECK: rdvstatus r3 ; encoding: [0xcb,0xf7,0x40,0x00,0x03]
rdvstatus r3
; CHECK: wrvstatus r12 ; encoding: [0xcb,0xf7,0x40,0x00,0x1c]
wrvstatus r12
