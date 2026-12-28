; REQUIRES: bedrock-registered-target
; RUN: not llvm-mc -triple=bedrock -filetype=obj %s -o /dev/null 2>&1 \
; RUN:   | FileCheck %s
; RUN: echo '[0xc3,0xbf,0xff]' \
; RUN:   | not llvm-mc -triple=bedrock -disassemble -show-encoding 2>&1 \
; RUN:   | FileCheck %s --check-prefix=CLRF
; RUN: echo '[0xc0,0x39,0x1c]' \
; RUN:   | not llvm-mc -triple=bedrock -disassemble -show-encoding 2>&1 \
; RUN:   | FileCheck %s --check-prefix=EA-IMM8
; RUN: echo '[0xc0,0x39,0x1f]' \
; RUN:   | not llvm-mc -triple=bedrock -disassemble -show-encoding 2>&1 \
; RUN:   | FileCheck %s --check-prefix=EA-IMM64
; RUN: echo '[0xc0,0x18,0x9c]' \
; RUN:   | not llvm-mc -triple=bedrock -disassemble -show-encoding 2>&1 \
; RUN:   | FileCheck %s --check-prefix=EA-IMM-DEST
; RUN: echo '[0xcb,0xc6,0x14,0x1c,0x01]' \
; RUN:   | not llvm-mc -triple=bedrock -disassemble -show-encoding 2>&1 \
; RUN:   | FileCheck %s --check-prefix=EA-IMM-ALU
; RUN: echo '[0xc7,0xd4,0x50,0x12]' \
; RUN:   | not llvm-mc -triple=bedrock -disassemble -show-encoding 2>&1 \
; RUN:   | FileCheck %s --check-prefix=DJ-FALSE
; RUN: echo '[0xcb,0xd5,0xc1,0x23,0x00]' \
; RUN:   | not llvm-mc -triple=bedrock -disassemble -show-encoding 2>&1 \
; RUN:   | FileCheck %s --check-prefix=IJ-FALSE
; RUN: echo '[0xb1,0x00]' \
; RUN:   | not llvm-mc -triple=bedrock -disassemble -show-encoding 2>&1 \
; RUN:   | FileCheck %s --check-prefix=SUB-ZERO
; RUN: echo '[0xc2,0x76,0x10]' \
; RUN:   | not llvm-mc -triple=bedrock -disassemble -show-encoding 2>&1 \
; RUN:   | FileCheck %s --check-prefix=REP

; CLRF: warning: invalid instruction encoding
; EA-IMM8: warning: invalid instruction encoding
; EA-IMM64: warning: invalid instruction encoding
; EA-IMM-DEST: warning: invalid instruction encoding
; EA-IMM-ALU: warning: invalid instruction encoding
; DJ-FALSE: warning: invalid instruction encoding
; IJ-FALSE: warning: invalid instruction encoding
; SUB-ZERO: warning: invalid instruction encoding
; REP: warning: invalid instruction encoding

iret
; CHECK: error: invalid instruction mnemonic

encinst [r2]
; CHECK: error: invalid instruction mnemonic

clrf 2
; CHECK: error: invalid instruction mnemonic

clc
; CHECK: error: invalid instruction mnemonic

stc
; CHECK: error: invalid instruction mnemonic

djf.q r1, 8
; CHECK: error: invalid instruction mnemonic

ijf.q r1, r2, 8
; CHECK: error: invalid instruction mnemonic

djmp.q r1, r2
; CHECK: error: invalid operand for instruction

djmp.q r1, [r2]
; CHECK: error: invalid operand for instruction

ijmp.q r1, r2, [r3]
; CHECK: error: invalid operand for instruction

pop cs
; CHECK: error: invalid operand for instruction

wrseg r0, cs
; CHECK: error: invalid operand for instruction

jmp r1
; CHECK: error: invalid operand for instruction

jmp.w r1
; CHECK: error: invalid instruction mnemonic

fmovcr.q 0, f0
; CHECK: error: invalid instruction mnemonic

fmov.s f3, 1
; CHECK: error: invalid operand for instruction

LEN 2, bndsii.q r1, r2, r3
; CHECK: error: instruction length must be between 3 and 17

LEN 18, bndsii.q r1, r2, r3
; CHECK: error: instruction length must be between 3 and 17

LEN 3, bndsii.q r1, r2, r3
; CHECK: error: LEN requires an extended instruction and must cover its required length

LEN 3, ret
; CHECK: error: LEN requires an extended instruction and must cover its required length

LEN 3, jmp 1
; CHECK: error: LEN requires an extended instruction and must cover its required length

bndsii.q r1, r2, r3 : LEN 8
; CHECK: error: expected newline

LEN 8 bndsii.q r1, r2, r3
; CHECK: error: expected ',' after the length

LEN 8,
; CHECK: error: expected an instruction
