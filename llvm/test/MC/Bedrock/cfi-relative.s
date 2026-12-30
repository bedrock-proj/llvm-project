; REQUIRES: bedrock-registered-target
; RUN: llvm-mc -triple=bedrock -filetype=obj %s -o %t
; RUN: llvm-objdump -dr --no-show-raw-insn %t | FileCheck %s

; The target of a protected call is relative to the call. A near one takes 16 bits.
; CHECK-LABEL: <f>:
; CHECK: pcall
; CHECK-NEXT: R_BEDROCK_CALL16S f+0x3
; CHECK: fpcall
; CHECK-NEXT: R_BEDROCK_CALL16S g+0x3
; CHECK: pcall
; CHECK-NEXT: R_BEDROCK_CALL32S outside+0x3
; CHECK: fpcall
; CHECK-NEXT: R_BEDROCK_CALL32S outside+0x3
f:
  pcall f
  fpcall g
g:
  pcall outside
  fpcall outside
