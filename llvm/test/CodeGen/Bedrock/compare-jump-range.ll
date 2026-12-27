; REQUIRES: bedrock-registered-target
; RUN: llc -mtriple=bedrock -verify-machineinstrs < %s | FileCheck %s
; RUN: llc -mtriple=bedrock -filetype=obj < %s -o /dev/null

; CMPJcc and TESTJcc reach 32 KiB.

define void @near(i64 %a, ptr %p) nounwind {
; CHECK-LABEL: near:
; CHECK: testjeq.q r0, r0, .L
  %c = icmp eq i64 %a, 0
  br i1 %c, label %done, label %body
body:
  call void asm sideeffect ".space 30000", ""()
  store i64 1, ptr %p
  br label %done
done:
  ret void
}

define void @far(i64 %a, ptr %p) nounwind {
; CHECK-LABEL: far:
; CHECK: test.q r0, r0
; CHECK-NEXT: jeq .L
  %c = icmp eq i64 %a, 0
  br i1 %c, label %done, label %body
body:
  call void asm sideeffect ".space 40000", ""()
  store i64 1, ptr %p
  br label %done
done:
  ret void
}
