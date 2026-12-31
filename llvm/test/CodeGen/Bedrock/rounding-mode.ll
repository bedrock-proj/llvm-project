; REQUIRES: bedrock-registered-target
; RUN: llc -mtriple=bedrock -verify-machineinstrs < %s | FileCheck %s

declare i32 @llvm.get.rounding()
declare void @change()

; CHECK-LABEL: rounding:
; CHECK: rdfflags [[FLAGS:r[0-9]+]]
; CHECK: shr.{{[lq]}} 10, [[FLAGS]]
; CHECK: ret
define i32 @rounding() {
  %mode = call i32 @llvm.get.rounding()
  ret i32 %mode
}

; A call can change the rounding mode, so the second query reads it again.
; CHECK-LABEL: twice:
; CHECK: rdfflags
; CHECK: call change
; CHECK: rdfflags
; CHECK: ret
define i32 @twice() {
  %before = call i32 @llvm.get.rounding()
  call void @change()
  %after = call i32 @llvm.get.rounding()
  %sum = add i32 %before, %after
  ret i32 %sum
}
