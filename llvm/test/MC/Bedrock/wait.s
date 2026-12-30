; REQUIRES: bedrock-registered-target
; RUN: llvm-mc -triple=bedrock -show-encoding %s | FileCheck %s
; RUN: llvm-mc -triple=bedrock %s | llvm-mc -triple=bedrock -show-encoding | FileCheck %s
; RUN: llvm-mc -triple=bedrock -show-encoding < %s \
; RUN:   | sed '/.text/d' | sed 's/.*encoding: //g' \
; RUN:   | llvm-mc -triple=bedrock -disassemble -show-encoding | FileCheck %s

; WAIT compares a register with memory, and WAKE takes only an address.
; CHECK: wait.b r1, [r2] ; encoding: [0xcf,0xf8,0x00,0x00,0x00,0x82]
wait.b r1, [r2]
; CHECK: wait.w r2, [sp + 4] ; encoding: [0xd3,0xf8,0x00,0x40,0x01,0x10,0x04]
wait.w r2, [sp + 4]
; CHECK: wait.l r3, [ds:r4 + r5++ * 4 + 8] ; encoding: [0xdb,0xf8,0x00,0x80,0x01,0xb8,0x80,0x45,0x08]
wait.l r3, [ds:r4 + r5++ * 4 + 8]
; CHECK: wait.q r15, [--r2] ; encoding: [0xd3,0xf8,0x00,0xc0,0x07,0xb4,0x95]
wait.q r15, [--r2]
; CHECK: wake [r2] ; encoding: [0xcf,0xf8,0x01,0x00,0x00,0x02]
wake [r2]
; CHECK: wake [sp + 8] ; encoding: [0xd3,0xf8,0x01,0x00,0x00,0x10,0x08]
wake [sp + 8]
; CHECK: wake [r4++] ; encoding: [0xd3,0xf8,0x01,0x00,0x00,0x34,0xa4]
wake [r4++]
