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

; A float is in a 64-bit container where a double is in the loop too.
; CHECK-LABEL: define void @wider(
; CHECK: fpext <vscale x 2 x float> {{.*}} to <vscale x 2 x double>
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


; Elements at a stride.
; CHECK-LABEL: define void @apart(
; CHECK: call <vscale x 4 x i32> @llvm.masked.gather
; CHECK: call void @llvm.masked.scatter
; CHECK: ret void
define void @apart(ptr noalias %d, ptr noalias %a, ptr noalias %b, i64 %n) #0 {
entry:
  br label %loop

loop:
  %i = phi i64 [ 0, %entry ], [ %next, %loop ]
  %j = mul nuw nsw i64 %i, 3
  %pa = getelementptr inbounds i32, ptr %a, i64 %j
  %x = load i32, ptr %pa
  %pd = getelementptr inbounds i32, ptr %d, i64 %j
  store i32 %x, ptr %pd
  %next = add nuw nsw i64 %i, 1
  %end = icmp eq i64 %next, %n
  br i1 %end, label %exit, label %loop

exit:
  ret void
}

; All elements of a group come from whole vectors.
; CHECK-LABEL: define void @pairs(
; CHECK: call { <vscale x 4 x i32>, <vscale x 4 x i32> } @llvm.vector.deinterleave2
; CHECK: ret void
define void @pairs(ptr noalias %d, ptr noalias %a, ptr noalias %b, i64 %n) #0 {
entry:
  br label %loop

loop:
  %i = phi i64 [ 0, %entry ], [ %next, %loop ]
  %j = shl nuw nsw i64 %i, 1
  %pa = getelementptr inbounds i32, ptr %a, i64 %j
  %x = load i32, ptr %pa
  %k = or disjoint i64 %j, 1
  %pb = getelementptr inbounds i32, ptr %a, i64 %k
  %y = load i32, ptr %pb
  %z = add i32 %x, %y
  %pd = getelementptr inbounds i32, ptr %d, i64 %i
  store i32 %z, ptr %pd
  %next = add nuw nsw i64 %i, 1
  %end = icmp eq i64 %next, %n
  br i1 %end, label %exit, label %loop

exit:
  ret void
}

; An index is as wide as the elements.
; CHECK-LABEL: define void @table(
; CHECK: call <vscale x 4 x i32> @llvm.masked.gather
; CHECK: ret void
define void @table(ptr noalias %d, ptr noalias %a, ptr noalias %b, i64 %n) #0 {
entry:
  br label %loop

loop:
  %i = phi i64 [ 0, %entry ], [ %next, %loop ]
  %pb = getelementptr inbounds i32, ptr %b, i64 %i
  %x = load i32, ptr %pb
  %j = sext i32 %x to i64
  %pa = getelementptr inbounds i32, ptr %a, i64 %j
  %y = load i32, ptr %pa
  %pd = getelementptr inbounds i32, ptr %d, i64 %i
  store i32 %y, ptr %pd
  %next = add nuw nsw i64 %i, 1
  %end = icmp eq i64 %next, %n
  br i1 %end, label %exit, label %loop

exit:
  ret void
}

; An index is wider than the elements.
; CHECK-LABEL: define void @wide_table(
; CHECK-NOT: <vscale
; CHECK: ret void
define void @wide_table(ptr noalias %d, ptr noalias %a, ptr noalias %b, i64 %n) #0 {
entry:
  br label %loop

loop:
  %i = phi i64 [ 0, %entry ], [ %next, %loop ]
  %pb = getelementptr inbounds i64, ptr %b, i64 %i
  %j = load i64, ptr %pb
  %pa = getelementptr inbounds i32, ptr %a, i64 %j
  %y = load i32, ptr %pa
  %pd = getelementptr inbounds i32, ptr %d, i64 %i
  store i32 %y, ptr %pd
  %next = add nuw nsw i64 %i, 1
  %end = icmp eq i64 %next, %n
  br i1 %end, label %exit, label %loop

exit:
  ret void
}

; Two indices can be the same, and VSCATTER keeps the later element.
; CHECK-LABEL: define void @scattered(
; CHECK: call void @llvm.masked.scatter
; CHECK: ret void
define void @scattered(ptr noalias %d, ptr noalias %a, ptr noalias %b, i64 %n) #0 {
entry:
  br label %loop

loop:
  %i = phi i64 [ 0, %entry ], [ %next, %loop ]
  %pb = getelementptr inbounds i32, ptr %b, i64 %i
  %x = load i32, ptr %pb
  %j = sext i32 %x to i64
  %pd = getelementptr inbounds i32, ptr %d, i64 %j
  store i32 %x, ptr %pd
  %next = add nuw nsw i64 %i, 1
  %end = icmp eq i64 %next, %n
  br i1 %end, label %exit, label %loop

exit:
  ret void
}

; The element of the iteration before.
; CHECK-LABEL: define void @before(
; CHECK: call <vscale x 4 x i32> @llvm.vector.splice.right
; CHECK: ret void
define void @before(ptr noalias %d, ptr noalias %a, ptr noalias %b, i64 %n) #0 {
entry:
  br label %loop

loop:
  %i = phi i64 [ 0, %entry ], [ %next, %loop ]
  %last = phi i32 [ 7, %entry ], [ %x, %loop ]
  %pa = getelementptr inbounds i32, ptr %a, i64 %i
  %x = load i32, ptr %pa
  %y = sub i32 %x, %last
  %pd = getelementptr inbounds i32, ptr %d, i64 %i
  store i32 %y, ptr %pd
  %next = add nuw nsw i64 %i, 1
  %end = icmp eq i64 %next, %n
  br i1 %end, label %exit, label %loop

exit:
  ret void
}

; The pointers move, by three elements and by one.
; CHECK-LABEL: define void @moving(
; CHECK: call void @llvm.masked.scatter
; CHECK: ret void
define void @moving(ptr noalias %d, ptr noalias %a, ptr noalias %b, i64 %n) #0 {
entry:
  br label %loop

loop:
  %i = phi i64 [ 0, %entry ], [ %next, %loop ]
  %pd = phi ptr [ %d, %entry ], [ %nd, %loop ]
  %pa = phi ptr [ %a, %entry ], [ %na, %loop ]
  %x = load i8, ptr %pa
  %p1 = getelementptr inbounds i8, ptr %pd, i64 1
  store i8 %x, ptr %p1
  %nd = getelementptr inbounds i8, ptr %pd, i64 3
  %na = getelementptr inbounds i8, ptr %pa, i64 1
  %next = add nuw nsw i64 %i, 1
  %end = icmp eq i64 %next, %n
  br i1 %end, label %exit, label %loop

exit:
  ret void
}

; The stride is not known, and can be 0.
; CHECK-LABEL: define void @unknown_stride(
; CHECK: call void @llvm.masked.scatter
; CHECK: ret void
define void @unknown_stride(ptr noalias %d, ptr noalias %a, i64 %s, i64 %n) #0 {
entry:
  %twice = shl i64 %s, 1
  br label %loop

loop:
  %i = phi i64 [ 0, %entry ], [ %next, %loop ]
  %pa = getelementptr inbounds i32, ptr %a, i64 %i
  %x = load i32, ptr %pa
  %j = mul nsw i64 %i, %twice
  %pd = getelementptr inbounds i32, ptr %d, i64 %j
  store i32 %x, ptr %pd
  %next = add nuw nsw i64 %i, 1
  %end = icmp eq i64 %next, %n
  br i1 %end, label %exit, label %loop

exit:
  ret void
}

; An access to structures of three elements is a group.
; CHECK-LABEL: define void @three(
; CHECK: call { <vscale x {{[0-9]+}} x i8>, <vscale x {{[0-9]+}} x i8>, <vscale x {{[0-9]+}} x i8> } @llvm.vector.deinterleave3
; CHECK: call <vscale x {{[0-9]+}} x i8> @llvm.vector.interleave4
; CHECK: ret void
define void @three(ptr noalias %d, ptr noalias %a, i64 %n) #0 {
entry:
  br label %loop

loop:
  %i = phi i64 [ 0, %entry ], [ %next, %loop ]
  %a0 = getelementptr inbounds [3 x i8], ptr %a, i64 %i
  %a1 = getelementptr inbounds i8, ptr %a0, i64 1
  %a2 = getelementptr inbounds i8, ptr %a0, i64 2
  %x = load i8, ptr %a0
  %y = load i8, ptr %a1
  %z = load i8, ptr %a2
  %d0 = getelementptr inbounds [4 x i8], ptr %d, i64 %i
  %d1 = getelementptr inbounds i8, ptr %d0, i64 1
  %d2 = getelementptr inbounds i8, ptr %d0, i64 2
  %d3 = getelementptr inbounds i8, ptr %d0, i64 3
  store i8 %x, ptr %d0
  store i8 %y, ptr %d1
  store i8 %z, ptr %d2
  store i8 -1, ptr %d3
  %next = add nuw nsw i64 %i, 1
  %end = icmp eq i64 %next, %n
  br i1 %end, label %exit, label %loop

exit:
  ret void
}

attributes #0 = { vscale_range(1,16) "target-features"="+vector,+vectorfp" }

; A strict sum goes on from the sum of the elements before.
; CHECK-LABEL: define double @dot(
; CHECK: %[[SUM:.*]] = phi double [ 0.000000e+00,
; CHECK: %[[PRODUCT:.*]] = fmul <vscale x 2 x double>
; CHECK: %[[ACTIVE:.*]] = select <vscale x 2 x i1> {{.*}}, <vscale x 2 x double> %[[PRODUCT]], <vscale x 2 x double> splat (double -0.000000e+00)
; CHECK: call double @llvm.vector.reduce.fadd.nxv2f64(double %[[SUM]], <vscale x 2 x double> %[[ACTIVE]])
define double @dot(ptr %a, ptr %b, i64 %n) #0 {
entry:
  br label %loop

loop:
  %i = phi i64 [ 0, %entry ], [ %next, %loop ]
  %s = phi double [ 0.0, %entry ], [ %t, %loop ]
  %pa = getelementptr double, ptr %a, i64 %i
  %x = load double, ptr %pa
  %pb = getelementptr double, ptr %b, i64 %i
  %y = load double, ptr %pb
  %t = call double @llvm.fmuladd.f64(double %x, double %y, double %s)
  %next = add nuw nsw i64 %i, 1
  %end = icmp eq i64 %next, %n
  br i1 %end, label %exit, label %loop

exit:
  ret double %t
}
