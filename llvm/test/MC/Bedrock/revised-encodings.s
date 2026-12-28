; REQUIRES: bedrock-registered-target
; RUN: llvm-mc -triple=bedrock -show-encoding < %s \
; RUN:   | FileCheck %s --check-prefixes=CHECK-INST
; RUN: llvm-mc -triple=bedrock -show-encoding < %s \
; RUN:   | sed '/.text/d' | sed 's/.*encoding: //g' \
; RUN:   | llvm-mc -triple=bedrock -disassemble -show-encoding \
; RUN:   | FileCheck %s --check-prefixes=CHECK-INST

eret
// CHECK-INST: eret                                    ; encoding: [0x98,0x81]

syscall
// CHECK-INST: syscall                                 ; encoding: [0x98,0x80]

push cs
// CHECK-INST: push	cs                              ; encoding: [0x98,0x86]

push ds
// CHECK-INST: push	ds                              ; encoding: [0x98,0x90]

pop ss
// CHECK-INST: pop	ss                              ; encoding: [0x98,0x99]

rdseg ds, r1
// CHECK-INST: rdseg	ds, r1                          ; encoding: [0xc7,0xd3,0x31,0x01]

rdseg cs, r3
// CHECK-INST: rdseg	cs, r3                          ; encoding: [0xc7,0xd3,0xb2,0x23]

call [r1]
// CHECK-INST: call	[r1]                            ; encoding: [0xc2,0x63,0x81]

callne [r2]
// CHECK-INST: callne	[r2]                            ; encoding: [0xc7,0xc6,0x89,0x82]

jmp.l [r3]
// CHECK-INST: jmp.l	[r3]                            ; encoding: [0xc2,0x73,0x83]

jmp.q [r4]
// CHECK-INST: jmp.q	[r4]                            ; encoding: [0xc2,0x7b,0x84]

jeq.l [r5]
// CHECK-INST: jeq.l	[r5]                            ; encoding: [0xc7,0xc6,0x09,0x05]

jne.q [r6]
// CHECK-INST: jne.q	[r6]                            ; encoding: [0xc7,0xc6,0x49,0x86]

push gs4
// CHECK-INST: push	gs4                             ; encoding: [0x98,0x97]

pop gs4
// CHECK-INST: pop	gs4                             ; encoding: [0x98,0x9f]

rdseg gs4, r2
// CHECK-INST: rdseg	gs4, r2                         ; encoding: [0xc7,0xd3,0x31,0x72]

wrseg r4, gs4
// CHECK-INST: wrseg	r4, gs4                         ; encoding: [0xc7,0xd3,0x31,0xf4]

push xs
// CHECK-INST: push	xs                              ; encoding: [0x98,0x92]

rdseg xs, r2
// CHECK-INST: rdseg	xs, r2                          ; encoding: [0xc7,0xd3,0x31,0x22]
