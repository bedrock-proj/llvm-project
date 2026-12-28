; REQUIRES: bedrock-registered-target
; RUN: llvm-mc -triple=bedrock -filetype=obj < %s -o %t.o
; RUN: llvm-objdump -d --triple=bedrock %t.o | FileCheck %s

nop
.p2align 2
ret

; CHECK: 0: 0a
; CHECK-SAME: nop
; CHECK: 1: 0a
; CHECK-SAME: nop
; CHECK: 2: 0a
; CHECK-SAME: nop
; CHECK: 3: 0a
; CHECK-SAME: nop
; CHECK: 4: 04
; CHECK-SAME: ret
