; REQUIRES: bedrock-registered-target
; RUN: opt -S -mtriple=bedrock -mattr=+vector,+vectorfp -passes=loop-vectorize < %s | FileCheck %s

; A loop that is known to run a few times is not worth the work around it.
; CHECK-LABEL: @five(
; CHECK-NOT: <vscale
; CHECK: ret void
define void @five(ptr noalias %a, ptr noalias %b) {
entry:
  br label %loop

loop:
  %i = phi i64 [ 0, %entry ], [ %next, %loop ]
  %p = getelementptr float, ptr %a, i64 %i
  %q = getelementptr float, ptr %b, i64 %i
  %x = load float, ptr %p
  %y = fneg float %x
  store float %y, ptr %q
  %next = add nuw nsw i64 %i, 1
  %done = icmp eq i64 %next, 5
  br i1 %done, label %exit, label %loop

exit:
  ret void
}

; CHECK-LABEL: @twelve(
; CHECK: fneg <vscale x 4 x float>
define void @twelve(ptr noalias %a, ptr noalias %b) {
entry:
  br label %loop

loop:
  %i = phi i64 [ 0, %entry ], [ %next, %loop ]
  %p = getelementptr float, ptr %a, i64 %i
  %q = getelementptr float, ptr %b, i64 %i
  %x = load float, ptr %p
  %y = fneg float %x
  store float %y, ptr %q
  %next = add nuw nsw i64 %i, 1
  %done = icmp eq i64 %next, 12
  br i1 %done, label %exit, label %loop

exit:
  ret void
}
