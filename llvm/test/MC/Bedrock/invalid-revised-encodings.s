; REQUIRES: bedrock-registered-target
; RUN: not llvm-mc -triple=bedrock -filetype=obj %s -o /dev/null 2>&1 \
; RUN:   | FileCheck %s
; RUN: echo '[0xc3,0xb9,0x02]' \
; RUN:   | not llvm-mc -triple=bedrock -disassemble -show-encoding 2>&1 \
; RUN:   | FileCheck %s --check-prefix=CLRF
; RUN: echo '[0xc1,0x19,0x1c]' \
; RUN:   | not llvm-mc -triple=bedrock -disassemble -show-encoding 2>&1 \
; RUN:   | FileCheck %s --check-prefix=EA-IMM8
; RUN: echo '[0xc1,0x19,0x1f]' \
; RUN:   | not llvm-mc -triple=bedrock -disassemble -show-encoding 2>&1 \
; RUN:   | FileCheck %s --check-prefix=EA-IMM64
; RUN: echo '[0xc0,0x18,0x9c]' \
; RUN:   | not llvm-mc -triple=bedrock -disassemble -show-encoding 2>&1 \
; RUN:   | FileCheck %s --check-prefix=EA-IMM-DEST
; RUN: echo '[0xc7,0x80,0x9c,0x01]' \
; RUN:   | not llvm-mc -triple=bedrock -disassemble -show-encoding 2>&1 \
; RUN:   | FileCheck %s --check-prefix=EA-IMM-ALU
; RUN: echo '[0xc7,0xd1,0x01,0x12]' \
; RUN:   | not llvm-mc -triple=bedrock -disassemble -show-encoding 2>&1 \
; RUN:   | FileCheck %s --check-prefix=DJ-FALSE
; RUN: echo '[0xcb,0xf0,0x20,0x11,0x23]' \
; RUN:   | not llvm-mc -triple=bedrock -disassemble -show-encoding 2>&1 \
; RUN:   | FileCheck %s --check-prefix=IJ-FALSE
; RUN: echo '[0xa5,0x00]' \
; RUN:   | not llvm-mc -triple=bedrock -disassemble -show-encoding 2>&1 \
; RUN:   | FileCheck %s --check-prefix=SUB-ZERO
; RUN: echo '[0xc3,0xb4,0x01]' \
; RUN:   | not llvm-mc -triple=bedrock -disassemble -show-encoding 2>&1 \
; RUN:   | FileCheck %s --check-prefix=CPUID
; RUN: echo '[0xc3,0xbe,0x10]' \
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
; CPUID: warning: invalid instruction encoding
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

djf r1, r2
; CHECK: error: invalid instruction mnemonic

ijf r1, r2, r3
; CHECK: error: invalid instruction mnemonic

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
; CHECK: error: invalid instruction mnemonic

bndsii.q r1, r2, r3 : LEN 2
; CHECK: error: instruction length must be between 3 and 17

bndsii.q r1, r2, r3 : LEN 18
; CHECK: error: instruction length must be between 3 and 17

bndsii.q r1, r2, r3 : LEN 3
; CHECK: error: LEN requires an extended instruction and must cover its required length

ret : LEN 3
; CHECK: error: LEN requires an extended instruction and must cover its required length

jmp 1 : LEN 3
; CHECK: error: LEN requires an extended instruction and must cover its required length

bndsii.q r1, r2, r3 : LEN 8, NOP
; CHECK: error: explicit LEN padding byte count must equal requested length minus required instruction length

bndsii.q r1, r2, r3 : LEN 8, 256, ILLEGAL, NOP
; CHECK: error: padding byte must be ILLEGAL, NOP, or an integer from 0 through 255

bndsii.q r1, r2, r3 : LEN 8, padding_symbol, ILLEGAL, NOP
; CHECK: error: padding byte must be ILLEGAL, NOP, or an integer from 0 through 255

LEN 6, bndsii.q r1, r2, r3
; CHECK: error:
