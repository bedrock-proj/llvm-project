; REQUIRES: bedrock-registered-target
; RUN: llc -mtriple=bedrock -O2 -verify-machineinstrs \
; RUN:   -stop-after=finalize-isel < %s | FileCheck %s --check-prefix=MIR
; RUN: llc -mtriple=bedrock -O2 -verify-machineinstrs < %s | \
; RUN:   FileCheck %s --check-prefix=ASM

target triple = "bedrock"

declare { i64, i1 } @llvm.uadd.with.overflow.i64(i64, i64)

define i128 @wide_add(i128 %lhs, i128 %rhs) {
; MIR-LABEL: name: wide_add
; MIR: ADD_reg_reg_Q
; MIR-NEXT: CMP_reg_reg_Q {{.*}}, implicit-def $flags
; MIR-NEXT: {{.*}}ADC_reg_reg_Q {{.*}}, implicit-def dead $flags, implicit $flags
; ASM-LABEL: wide_add:
; ASM: add.q r0, [[LOW:r[0-9]+]]
; ASM-NEXT: cmp.q r0, [[LOW]]
; ASM-NEXT: adc.q
  %result = add i128 %lhs, %rhs
  ret i128 %result
}

define i1 @unsigned_add_overflow(i64 %lhs, i64 %rhs) {
; MIR-LABEL: name: unsigned_add_overflow
; MIR: ADD_reg_reg_Q
; MIR-NEXT: CMP_reg_reg_Q {{.*}}, implicit-def $flags
; MIR-NEXT: {{.*}}SETcc_reg 4, implicit $flags
  %pair = call { i64, i1 } @llvm.uadd.with.overflow.i64(i64 %lhs, i64 %rhs)
  %overflow = extractvalue { i64, i1 } %pair, 1
  ret i1 %overflow
}

define i64 @integer_compare(i64 %lhs, i64 %rhs) {
; MIR-LABEL: name: integer_compare
; MIR: CMP_reg_reg_Q {{.*}}, implicit-def $flags
; MIR-NEXT: {{.*}}SETcc_reg 4, implicit $flags
  %condition = icmp ult i64 %lhs, %rhs
  %result = zext i1 %condition to i64
  ret i64 %result
}

define i64 @integer_branch(i64 %lhs, i64 %rhs) {
; MIR-LABEL: name: integer_branch
; MIR: CMP_reg_reg_Q {{.*}}, implicit-def $flags
; MIR-NEXT: Jcc_rel_I16 {{.*}}, implicit $flags
  %condition = icmp ult i64 %lhs, %rhs
  br i1 %condition, label %true, label %false

true:
  ret i64 1

false:
  ret i64 0
}

define i64 @bit_update_keeps_flags(i64 %value) {
; MIR-LABEL: name: bit_update_keeps_flags
; MIR: OR_imm_reg_Q_I8
; MIR-NOT: $flags
; MIR: RET_ret
  %result = or i64 %value, 8
  ret i64 %result
}

