; Gathers, scatters and the vector user-state record.
; RUN: llvm-mc -triple=bedrock -show-encoding %s | FileCheck %s
; RUN: llvm-mc -triple=bedrock %s | llvm-mc -triple=bedrock -show-encoding | FileCheck %s
; RUN: llvm-mc -triple=bedrock -show-encoding < %s \
; RUN:   | sed '/.text/d' | sed 's/.*encoding: //g' \
; RUN:   | llvm-mc -triple=bedrock -disassemble -show-encoding | FileCheck %s

; CHECK: vgather.b p1, p2, [r1 + r3], v4 {{.*}}encoding: [0xcf,0xf8,0x14,0x02,0x24,0x64]
vgather.b p1, p2, [r1 + r3], v4
; CHECK: vgather.w p1, p2, [r1 + v3], v4 {{.*}}encoding: [0xcf,0xf8,0x10,0x44,0x48,0x83]
vgather.w p1, p2, [r1 + v3], v4
; CHECK: vgather.w p1, p2, [r1 + v3 * 2], v4 {{.*}}encoding: [0xcf,0xf8,0x12,0x44,0x48,0x83]
vgather.w p1, p2, [r1 + v3 * 2], v4
; CHECK: vgather.l p1, p2, [v3], v4 {{.*}}encoding: [0xcf,0xf8,0x15,0x00,0x48,0x83]
vgather.l p1, p2, [v3], v4
; CHECK: vgather.q p1, p2, [v31], v4 {{.*}}encoding: [0xcf,0xf8,0x15,0x40,0x48,0x9f]
VGATHER.Q P1, P2, [V31], V4
; CHECK: vgather.q p1, p2, [r1 + v3 * 8 + 16], v4 {{.*}}encoding: [0xd3,0xf8,0x08,0xc4,0x48,0x83,0x10]
vgather.q p1, p2, [r1 + v3 * 8 + 16], v4
; CHECK: vgather.b p1, p2, [r1 + v3 * 1 - 16], v4 {{.*}}encoding: [0xd3,0xf8,0x08,0x04,0x48,0x83,0xf0]
vgather.b p1, p2, [r1 + v3 * 1 - 16], v4
; CHECK: vgather.b p1, p2, [r1 + v3 * 1 - 1000], v4 {{.*}}encoding: [0xd7,0xf8,0x09,0x04,0x48,0x83,0x18,0xfc]
vgather.b p1, p2, [r1 + v3 * 1 - 1000], v4
; CHECK: vgather.b p1, p2, [r1 + v3 * 1 - 16!l], v4 {{.*}}encoding: [0xdf,0xf8,0x0a,0x04,0x48,0x83,0xf0,0xff,0xff,0xff]
vgather.b p1, p2, [r1 + v3 * 1 - 16!l], v4
; CHECK: vgather.b p1, p2, [r1 + v3 * 1 + 0], v4 {{.*}}encoding: [0xd3,0xf8,0x08,0x04,0x48,0x83,0x00]
vgather.b p1, p2, [r1 + v3 * 1 + 0], v4
; CHECK: vgather.b p1, p2, [r1 + v3 * 1 + 20015998343868], v4 {{.*}}encoding: [0xef,0xf8,0x0b,0x04,0x48,0x83,0xbc,0x9a,0x78,0x56,0x34,0x12,0x00,0x00]
vgather.b p1, p2, [r1 + v3 * 1 + 0x123456789abc], v4
; CHECK: vscatter.b p1, p2, v4, [r1 + r3] {{.*}}encoding: [0xcf,0xf8,0x14,0x22,0x24,0x64]
vscatter.b p1, p2, v4, [r1 + r3]
; CHECK: vscatter.q p1, p2, v4, [v3] {{.*}}encoding: [0xcf,0xf8,0x15,0x44,0x48,0x83]
vscatter.q p1, p2, v4, [v3]
; CHECK: vscatter.l p1, p2, v4, [r1 + v3] {{.*}}encoding: [0xcf,0xf8,0x11,0x84,0x48,0x83]
vscatter.l p1, p2, v4, [r1 + v3]
; CHECK: vscatter.l p1, p2, v4, [r1 + v3 * 4] {{.*}}encoding: [0xcf,0xf8,0x13,0x84,0x48,0x83]
vscatter.l p1, p2, v4, [r1 + v3 * 4]
; CHECK: vscatter.l p1, p2, v4, [r1 + v3 * 4 - 70000] {{.*}}encoding: [0xdf,0xf8,0x0e,0x84,0x48,0x83,0x90,0xee,0xfe,0xff]
vscatter.l p1, p2, v4, [r1 + v3 * 4 - 70000]
; CHECK: vsave r3 {{.*}}encoding: [0xc7,0xd3,0x72,0x83]
vsave r3
; CHECK: vrestore r15 {{.*}}encoding: [0xc7,0xd3,0x72,0x9f]
vrestore r15
