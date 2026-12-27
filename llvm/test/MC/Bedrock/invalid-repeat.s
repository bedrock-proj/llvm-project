; REQUIRES: bedrock-registered-target
; RUN: not llvm-mc -triple=bedrock %s 2>&1 | FileCheck %s
; RUN: echo '[0xc3,0xbe,0x00,0x05]' \
; RUN:   | not llvm-mc -triple=bedrock -disassemble 2>&1 \
; RUN:   | FileCheck %s --check-prefix=DISASM
; RUN: echo '[0xc3,0xbe,0x00]' \
; RUN:   | not llvm-mc -triple=bedrock -disassemble 2>&1 \
; RUN:   | FileCheck %s --check-prefix=DISASM

; DISASM: warning: invalid instruction encoding

rep r0, (ret)
; CHECK: error: instruction is not eligible as a repeat body

; Only REP can have this body.
repeq r0, (xchg.q r1, r2)
; CHECK: error: instruction is not eligible as a repeat body

rep r0, (rep r1, (mov.q r2, r3))
; CHECK: error: instruction is not eligible as a repeat body

rep r0, mov.q
; CHECK: error: invalid operand for instruction

rep r0, (mov.q r1, r2
; CHECK: error: expected ')'

rep r0, ()
; CHECK: error: expected an instruction

rep r0, (unknown r1)
; CHECK: error: invalid instruction mnemonic

rep r0
; CHECK: error: invalid operand for instruction

mov.q (nop), r1
; CHECK: error: expected operand

repf r0, (mov.q r1, r2)
; CHECK: error: invalid instruction mnemonic
