; REQUIRES: bedrock-registered-target
; RUN: llvm-mc -triple=bedrock -show-encoding %s | FileCheck %s
; RUN: llvm-mc -triple=bedrock %s | llvm-mc -triple=bedrock -show-encoding | FileCheck %s
; RUN: llvm-mc -triple=bedrock -show-encoding < %s \
; RUN:   | sed '/.text/d' | sed 's/.*encoding: //g' \
; RUN:   | llvm-mc -triple=bedrock -disassemble -show-encoding | FileCheck %s

; The protected calls and returns, the landing, and the record of the key.
; CHECK: cfiland ; encoding: [0x04]
cfiland
; CHECK: pcall r4 ; encoding: [0xc7,0xd3,0xf2,0x44]
pcall r4
; CHECK: pcall [r5++] ; encoding: [0xcb,0xc6,0x5b,0xb4,0xac]
pcall [r5++]
; CHECK: pcall [sp + 8] ; encoding: [0xcb,0xc6,0x5b,0x90,0x08]
pcall [sp + 8]
; CHECK: fpcall r4 ; encoding: [0xc7,0xd3,0xf2,0x34]
fpcall r4
; CHECK: fpcall [ds:r2 + r3 * 8 + 4] ; encoding: [0xd3,0xc6,0x1b,0xb8,0x82,0x23,0x04]
fpcall [ds:r2 + r3 * 8 + 4]
; CHECK: plcall r3, r4 ; encoding: [0xc7,0xd3,0xae,0x34]
plcall r3, r4
; CHECK: plcall r3, [r5] ; encoding: [0xc7,0xc6,0x81,0x85]
plcall r3, [r5]
; CHECK: pret ; encoding: [0x98,0x8c]
pret
; CHECK: plret ; encoding: [0x98,0x8d]
plret
; CHECK: cfissave r5 ; encoding: [0x99,0xa5]
cfissave r5
; CHECK: cfisrestore r15 ; encoding: [0x99,0xbf]
cfisrestore r15
