; RUN: llc -mtriple=bedrock < %s | FileCheck %s

; An offset stays with the symbol only while it surely fits beside it.

@a = external dso_local global i32

define i32 @near() nounwind {
; CHECK-LABEL: near:
; CHECK: mov.l [pc + a+4096], r0
  %v = load i32, ptr getelementptr (i8, ptr @a, i64 4096)
  ret i32 %v
}

define i32 @far() nounwind {
; CHECK-LABEL: far:
; CHECK-NOT: a+
; CHECK: lea.q [pc + a], [[SYM:r[0-9]+]]
; CHECK-NOT: a+
; CHECK: ret
  %v = load i32, ptr getelementptr (i8, ptr @a, i64 9600000000000000000)
  ret i32 %v
}
