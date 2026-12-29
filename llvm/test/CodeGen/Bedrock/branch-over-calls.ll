; REQUIRES: bedrock-registered-target
; RUN: llc -mtriple=bedrock -O2 -filetype=obj < %s -o %t.o
; RUN: llvm-objdump -dr --triple=bedrock %t.o | FileCheck %s

; The assembler widens each call of an external function to six bytes. The
; branch over them must have a displacement that reaches past the wide calls.

target triple = "bedrock"

declare void @external()

define void @branch_over_calls(i32 %x) {
; CHECK-LABEL: <branch_over_calls>:
; CHECK-NOT: R_BEDROCK_BRDISP8S
; CHECK: R_BEDROCK_BRDISP16S
; CHECK: R_BEDROCK_CALL32S
entry:
  %skip = icmp eq i32 %x, 0
  br i1 %skip, label %out, label %body

body:
  call void @external()
  call void @external()
  call void @external()
  call void @external()
  call void @external()
  call void @external()
  call void @external()
  call void @external()
  call void @external()
  call void @external()
  call void @external()
  call void @external()
  call void @external()
  call void @external()
  call void @external()
  call void @external()
  call void @external()
  call void @external()
  call void @external()
  call void @external()
  call void @external()
  call void @external()
  br label %out

out:
  ret void
}
