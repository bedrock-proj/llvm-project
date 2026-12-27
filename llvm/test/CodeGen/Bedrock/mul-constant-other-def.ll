; REQUIRES: bedrock-registered-target
; RUN: llc -mtriple=bedrock -O1 < %s | FileCheck %s

; Two multiplies whose constants take the same register one after the other
; keep their own constants.

declare void @use(i32)

define void @two_loops(ptr %p) {
; CHECK-LABEL: two_loops:
; CHECK: mul.l 7,
; CHECK: call use
; CHECK: {{mul.l 13,|mov.[lq] 13,}}
; CHECK-NOT: mul.l 7,
; CHECK: ret
entry:
  br label %a

a:
  %i = phi i32 [ 0, %entry ], [ %i.next, %a ]
  %x = mul i32 %i, 7
  store volatile i32 %x, ptr %p
  %i.next = add i32 %i, 1
  %adone = icmp eq i32 %i.next, 100
  br i1 %adone, label %mid, label %a

mid:
  call void @use(i32 1)
  br label %b

b:
  %j = phi i32 [ 0, %mid ], [ %j.next, %b ]
  %y = mul i32 %j, 13
  store volatile i32 %y, ptr %p
  %j.next = add i32 %j, 1
  %bdone = icmp eq i32 %j.next, 100
  br i1 %bdone, label %exit, label %b

exit:
  ret void
}
