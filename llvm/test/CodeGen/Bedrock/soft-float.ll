; RUN: llc -mtriple=bedrock -O2 -verify-machineinstrs < %s | FileCheck %s

; The spec has no form for the floating-point instructions yet. float and
; double are in general registers, and each operation is a library call.

define double @mul_add(double %a, double %b) {
; CHECK-LABEL: mul_add:
; CHECK: call __muldf3
; CHECK: call __adddf3
; CHECK: ret
  %m = fmul double %a, %b
  %s = fadd double %m, %a
  ret double %s
}

define i64 @less(double %a, double %b) {
; CHECK-LABEL: less:
; CHECK: call __ltdf2
; CHECK: ret
  %c = fcmp olt double %a, %b
  %z = zext i1 %c to i64
  ret i64 %z
}

; An unsigned int must not reach a helper with sign extension.
define double @from_unsigned(i32 %a) {
; CHECK-LABEL: from_unsigned:
; CHECK: mov.l r0, r0
; CHECK-NOT: extsq
; CHECK: call __floatundidf
  %d = uitofp i32 %a to double
  ret double %d
}

define double @from_signed(i32 %a) {
; CHECK-LABEL: from_signed:
; CHECK: sar.q {{r[0-9]+}}, r0
; CHECK: call __floatsidf
  %d = sitofp i32 %a to double
  ret double %d
}
