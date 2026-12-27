; REQUIRES: bedrock-registered-target
; RUN: llc -mtriple=bedrock -O2 -filetype=obj < %s -o %t.o
; RUN: llvm-objdump -d -r --triple=bedrock %t.o | FileCheck %s

; A load or a store that took the increment of its address keeps it when it
; becomes a part of one MOV.

@object = external global i8

define void @copy_column(ptr %dst, ptr %src, i64 %n, i64 %step) {
; CHECK-LABEL: <copy_column>:
; CHECK: mov.w [r1++], [r0]
; CHECK: ret
entry:
  br label %loop

loop:
  %i = phi i64 [ %n, %entry ], [ %i.next, %loop ]
  %s = phi ptr [ %src, %entry ], [ %s.next, %loop ]
  %d = phi ptr [ %dst, %entry ], [ %d.next, %loop ]
  %v = load i16, ptr %s, align 2
  store i16 %v, ptr %d, align 2
  %s.next = getelementptr i8, ptr %s, i64 2
  %d.next = getelementptr i8, ptr %d, i64 %step
  %i.next = add i64 %i, -1
  %done = icmp eq i64 %i.next, 0
  br i1 %done, label %exit, label %loop

exit:
  ret void
}
