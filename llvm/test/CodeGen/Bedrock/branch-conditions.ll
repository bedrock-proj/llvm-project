; RUN: llc -mtriple=bedrock -verify-machineinstrs < %s | FileCheck %s
; RUN: llc -mtriple=bedrock -stop-after=bedrock-branch-conditions < %s | FileCheck %s --check-prefix=IR

declare void @g()

; A comparison with a jump is shorter than one that makes a value, so a branch on
; ANDs in an OR has a jump for each comparison.
define void @overlap(ptr %a, ptr %b, ptr %c, ptr %d, ptr %e, ptr %f) {
; CHECK-LABEL: overlap:
; CHECK-NOT:     {{^[[:space:]]}}set
; CHECK:         cmpj
; CHECK:         cmpj
; CHECK:         cmpj
; CHECK:         cmpj
; CHECK-NOT:     {{^[[:space:]]}}set
; CHECK:         ret
  %1 = icmp ult ptr %a, %d
  %2 = icmp ult ptr %c, %b
  %3 = and i1 %1, %2
  %4 = icmp ult ptr %a, %f
  %5 = icmp ult ptr %e, %b
  %6 = and i1 %4, %5
  %7 = or i1 %3, %6
  br i1 %7, label %yes, label %no
yes:
  call void @g()
  br label %no
no:
  ret void
}

; Every new edge gives a phi the value of the old one. The selection of
; instructions splits what is left, which has one operation.
; IR-LABEL: define i32 @phis(
; IR:         %both = and i1 %x, %y
; IR-NEXT:    br i1 %both, label %yes, label %entry.second
; IR:       entry.second:
; IR-NEXT:    %z = icmp
; IR-NEXT:    br i1 %z, label %yes, label %no
; IR:       yes:
; IR-NEXT:    %p = phi i32 [ 5, %entry ], [ 5, %entry.second ]
; IR:       no:
; IR-NEXT:    %q = phi i32 [ 7, %entry.second ]
define i32 @phis(i32 %a, i32 %b, i32 %c) {
entry:
  %x = icmp slt i32 %a, %b
  %y = icmp slt i32 %b, %c
  %z = icmp eq i32 %a, %c
  %both = and i1 %x, %y
  %any = or i1 %both, %z
  br i1 %any, label %yes, label %no
yes:
  %p = phi i32 [ 5, %entry ]
  ret i32 %p
no:
  %q = phi i32 [ 7, %entry ]
  ret i32 %q
}

; IR-LABEL: define void @same(
; IR:         %any2 = or i1 %any, %z
; IR-NEXT:    br i1 %any2
define void @same(i32 %a, i32 %b, i32 %c) {
  %x = icmp slt i32 %a, %b
  %y = icmp slt i32 %b, %c
  %z = icmp eq i32 %a, %c
  %any = or i1 %x, %y
  %any2 = or i1 %any, %z
  br i1 %any2, label %yes, label %no
yes:
  call void @g()
  br label %no
no:
  ret void
}

; A loop keeps its one jump back.
; IR-LABEL: define void @latch(
; IR:         br i1 %any, label %loop, label %no
define void @latch(ptr %p, i32 %b, i32 %c) {
entry:
  br label %loop
loop:
  %a = load volatile i32, ptr %p
  %x = icmp slt i32 %a, %b
  %y = icmp slt i32 %a, %c
  %z = icmp eq i32 %a, 9
  %both = and i1 %x, %y
  %any = or i1 %both, %z
  br i1 %any, label %loop, label %no
no:
  ret void
}

; Conditions inside of others go to the new block in their order.
; IR-LABEL: define void @nested(
; IR:         br i1 %z, label %no, label %.second
; IR:       .second:
; IR-NEXT:    %x = icmp
; IR-NEXT:    %w = xor i1 %x, true
; IR-NEXT:    %y = icmp
; IR-NEXT:    %both = select i1 %w, i1 %y, i1 false
; IR-NEXT:    br i1 %both, label %no, label %yes
define void @nested(i32 %a, i32 %b, i32 %c) {
  %x = icmp slt i32 %a, %b
  %w = xor i1 %x, true
  %y = icmp slt i32 %b, %c
  %z = icmp eq i32 %a, %c
  %both = select i1 %w, i1 %y, i1 false
  %any = select i1 %z, i1 true, i1 %both
  br i1 %any, label %no, label %yes
yes:
  call void @g()
  br label %no
no:
  ret void
}
