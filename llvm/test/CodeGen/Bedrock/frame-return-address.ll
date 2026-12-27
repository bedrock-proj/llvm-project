; RUN: llc -mtriple=bedrock < %s | FileCheck %s

; The return address is the first thing above the frame. The frames of the
; callers are not linked, so the answer for them is zero.

declare ptr @llvm.returnaddress(i32)
declare ptr @llvm.frameaddress(i32)
declare void @use(ptr)

define ptr @return_address() nounwind {
; CHECK-LABEL: return_address:
; CHECK: mov.q [sp], r0
; CHECK-NEXT: ret
  %a = call ptr @llvm.returnaddress(i32 0)
  ret ptr %a
}

define ptr @return_address_after_call(ptr %p) nounwind {
; CHECK-LABEL: return_address_after_call:
; CHECK: sub.q 8, sp
; CHECK: call use
; CHECK: mov.q [sp + 8], r0
; CHECK-NEXT: add.q 8, sp
; CHECK-NEXT: ret
  call void @use(ptr %p)
  %a = call ptr @llvm.returnaddress(i32 0)
  ret ptr %a
}

define ptr @return_address_of_caller() nounwind {
; CHECK-LABEL: return_address_of_caller:
; CHECK: clr.q r0
  %a = call ptr @llvm.returnaddress(i32 1)
  ret ptr %a
}

define ptr @frame_address() nounwind {
; CHECK-LABEL: frame_address:
; CHECK: mov.q sp, r15
; CHECK: mov.q r15, r0
  %a = call ptr @llvm.frameaddress(i32 0)
  ret ptr %a
}
