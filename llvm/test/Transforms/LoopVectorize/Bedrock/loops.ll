; RUN: opt -passes=loop-vectorize -mtriple=bedrock -S < %s | FileCheck %s

; The loop vectorizer uses vectors whose length the program finds when it runs,
; and leaves a loop alone when an operation has no vector instruction. PLOOP can
; make the mask of each iteration, so no scalar loop follows for the rest.

target datalayout = "e-m:e-p:64:64-i64:64-i128:128-n64-S128"

; CHECK-LABEL: define void @sum(
; CHECK: call <vscale x 4 x i1> @llvm.get.active.lane.mask.nxv4i1.i64(i64 0, i64 %n)
; CHECK: %[[LANES:.*]] = phi <vscale x 4 x i1>
; CHECK: call <vscale x 4 x i32> @llvm.masked.load.nxv4i32.p0({{.*}}, <vscale x 4 x i1> %[[LANES]],
; CHECK: add <vscale x 4 x i32>
; CHECK: call void @llvm.masked.store.nxv4i32.p0({{.*}}, <vscale x 4 x i1> %[[LANES]])
; CHECK-NOT: load i32
define void @sum(ptr noalias %d, ptr noalias %a, ptr noalias %b, i64 %n) #0 {
entry:
  br label %loop

loop:
  %i = phi i64 [ 0, %entry ], [ %next, %loop ]
  %pa = getelementptr i32, ptr %a, i64 %i
  %x = load i32, ptr %pa
  %pb = getelementptr i32, ptr %b, i64 %i
  %y = load i32, ptr %pb
  %pd = getelementptr i32, ptr %d, i64 %i
  %s = add i32 %x, %y
  store i32 %s, ptr %pd
  %next = add nuw nsw i64 %i, 1
  %end = icmp eq i64 %next, %n
  br i1 %end, label %exit, label %loop

exit:
  ret void
}

; CHECK-LABEL: define void @when_greater(
; CHECK: %[[GREATER:.*]] = icmp sgt <vscale x 8 x i16>
; CHECK: %[[MASK:.*]] = select <vscale x 8 x i1> %{{.*}}, <vscale x 8 x i1> %[[GREATER]], <vscale x 8 x i1> zeroinitializer
; CHECK: call void @llvm.masked.store.nxv8i16.p0({{.*}}, <vscale x 8 x i1> %[[MASK]])
define void @when_greater(ptr noalias %d, ptr noalias %a, ptr noalias %b, i64 %n) #0 {
entry:
  br label %loop

loop:
  %i = phi i64 [ 0, %entry ], [ %next, %latch ]
  %pa = getelementptr i16, ptr %a, i64 %i
  %x = load i16, ptr %pa
  %pb = getelementptr i16, ptr %b, i64 %i
  %y = load i16, ptr %pb
  %pd = getelementptr i16, ptr %d, i64 %i
  %c = icmp sgt i16 %x, %y
  br i1 %c, label %then, label %latch

then:
  store i16 %x, ptr %pd
  br label %latch

latch:
  %next = add nuw nsw i64 %i, 1
  %end = icmp eq i64 %next, %n
  br i1 %end, label %exit, label %loop

exit:
  ret void
}

; CHECK-LABEL: define void @quotient(
; CHECK-NOT: <vscale
; CHECK: ret void
define void @quotient(ptr noalias %d, ptr noalias %a, ptr noalias %b, i64 %n) #0 {
entry:
  br label %loop

loop:
  %i = phi i64 [ 0, %entry ], [ %next, %loop ]
  %pa = getelementptr i32, ptr %a, i64 %i
  %x = load i32, ptr %pa
  %pb = getelementptr i32, ptr %b, i64 %i
  %y = load i32, ptr %pb
  %pd = getelementptr i32, ptr %d, i64 %i
  %o = or i32 %y, 1
  %s = udiv i32 %x, %o
  store i32 %s, ptr %pd
  %next = add nuw nsw i64 %i, 1
  %end = icmp eq i64 %next, %n
  br i1 %end, label %exit, label %loop

exit:
  ret void
}

; CHECK-LABEL: define void @product(
; CHECK: fmul <vscale x 2 x double>
define void @product(ptr noalias %d, ptr noalias %a, ptr noalias %b, i64 %n) #0 {
entry:
  br label %loop

loop:
  %i = phi i64 [ 0, %entry ], [ %next, %loop ]
  %pa = getelementptr double, ptr %a, i64 %i
  %x = load double, ptr %pa
  %pb = getelementptr double, ptr %b, i64 %i
  %y = load double, ptr %pb
  %pd = getelementptr double, ptr %d, i64 %i
  %s = fmul double %x, %y
  store double %s, ptr %pd
  %next = add nuw nsw i64 %i, 1
  %end = icmp eq i64 %next, %n
  br i1 %end, label %exit, label %loop

exit:
  ret void
}

; There is no conversion between the elements of these sizes in a loop yet.
; CHECK-LABEL: define void @wider(
; CHECK-NOT: <vscale
; CHECK: ret void
define void @wider(ptr noalias %d, ptr noalias %a, ptr noalias %b, i64 %n) #0 {
entry:
  br label %loop

loop:
  %i = phi i64 [ 0, %entry ], [ %next, %loop ]
  %pa = getelementptr float, ptr %a, i64 %i
  %x = load float, ptr %pa
  %pb = getelementptr float, ptr %b, i64 %i
  %y = load float, ptr %pb
  %pd = getelementptr float, ptr %d, i64 %i
  %w = fpext float %x to double
  %m = fmul double %w, 3.0
  %pw = getelementptr double, ptr %d, i64 %i
  store double %m, ptr %pw
  %next = add nuw nsw i64 %i, 1
  %end = icmp eq i64 %next, %n
  br i1 %end, label %exit, label %loop

exit:
  ret void
}

; A saturating operation without a cost of its own is not a call to no function.
; CHECK-LABEL: define void @saturating(
; CHECK-NOT: <vscale
; CHECK: ret void
define void @saturating(ptr noalias %d, ptr noalias %a, ptr noalias %b, i64 %n) #0 {
entry:
  br label %loop

loop:
  %i = phi i64 [ 0, %entry ], [ %next, %loop ]
  %pa = getelementptr i32, ptr %a, i64 %i
  %x = load i32, ptr %pa
  %pb = getelementptr i32, ptr %b, i64 %i
  %y = load i32, ptr %pb
  %pd = getelementptr i32, ptr %d, i64 %i
  %s = call i32 @llvm.sshl.sat.i32(i32 %x, i32 %y)
  store i32 %s, ptr %pd
  %next = add nuw nsw i64 %i, 1
  %end = icmp eq i64 %next, %n
  br i1 %end, label %exit, label %loop

exit:
  ret void
}

declare i32 @llvm.sshl.sat.i32(i32, i32)

attributes #0 = { vscale_range(1,16) "target-features"="+vector,+vectorfp" }
