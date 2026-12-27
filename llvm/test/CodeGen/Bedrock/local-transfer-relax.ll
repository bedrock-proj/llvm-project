; REQUIRES: bedrock-registered-target
; RUN: llc -mtriple=bedrock -O2 -verify-machineinstrs < %s | FileCheck %s
; RUN: llc -mtriple=bedrock -O2 -filetype=obj < %s -o %t.o
; RUN: llvm-objdump -dr --triple=bedrock %t.o | FileCheck %s --check-prefix=OBJ

; The assembler starts with 16 bits. It takes 32 bits for a function, whose
; address only the linker knows, and keeps 16 for a label.

target triple = "bedrock"

define dso_local i64 @local_callee(i64 %x) noinline {
; CHECK-LABEL: local_callee:
; CHECK: ret
  ret i64 %x
}

define dso_local i64 @local_call(i64 %x) noinline {
; CHECK-LABEL: local_call:
; CHECK: call local_callee
; OBJ-LABEL: <local_call>:
; OBJ: d3 bc 03 00 00 00 00 {{.*}}call
; OBJ-NEXT: {{.*}}R_BEDROCK_CALL32S{{.*}}local_callee
  %value = call i64 @local_callee(i64 %x)
  %result = add i64 %value, 1
  ret i64 %result
}

define dso_local i64 @local_tail(i64 %x) noinline {
; CHECK-LABEL: local_tail:
; CHECK: jmp local_callee
; OBJ-LABEL: <local_tail>:
; OBJ: d3 bc 07 00 00 00 00 {{.*}}jmp
; OBJ-NEXT: {{.*}}R_BEDROCK_BRDISP32S{{.*}}local_callee
  %value = tail call i64 @local_callee(i64 %x)
  ret i64 %value
}

define dso_preemptable i64 @replaceable_callee(i64 %x) noinline {
  ret i64 %x
}

define dso_local i64 @replaceable_call(i64 %x) noinline {
; OBJ-LABEL: <replaceable_call>:
; OBJ: d3 bc 03 00 00 00 00 {{.*}}call
; OBJ-NEXT: {{.*}}R_BEDROCK_CALL32S{{.*}}replaceable_callee
  %value = call i64 @replaceable_callee(i64 %x)
  %result = add i64 %value, 1
  ret i64 %result
}

define dso_local i64 @local_branch(i64 %x) noinline {
; OBJ-LABEL: <local_branch>:
; OBJ: test.q r0, r0
; OBJ-NEXT: jeq
; OBJ-NEXT: {{.*}}R_BEDROCK_BRDISP16S{{.*}}.L
  %is.zero = icmp eq i64 %x, 0
  br i1 %is.zero, label %zero, label %nonzero

zero:
  ret i64 0

nonzero:
  ret i64 1
}

define dso_local void @local_index_loop(ptr %dst, i64 %count) noinline {
; CHECK-LABEL: local_index_loop:
; CHECK: inc.q [[INDEX:r[0-9]+]]
; CHECK-NEXT: cmp.q [[BOUND:r[0-9]+]], [[INDEX]]
; CHECK-NEXT: jult
; CHECK: ret
; OBJ-LABEL: <local_index_loop>:
; OBJ: inc.q [[OBJ_INDEX:r[0-9]+]]
; OBJ-NEXT: cmp.q [[OBJ_BOUND:r[0-9]+]], [[OBJ_INDEX]]
; OBJ-NEXT: jult
; OBJ: ret
entry:
  br label %loop

loop:
  %index = phi i64 [ 0, %entry ], [ %next, %loop ]
  %address = getelementptr i8, ptr %dst, i64 %index
  store volatile i8 1, ptr %address
  %next = add nuw i64 %index, 1
  %more = icmp ult i64 %next, %count
  br i1 %more, label %loop, label %exit

exit:
  ret void
}

define dso_local void @padding() noinline {
  call void asm sideeffect ".space 32768", ""()
  ret void
}

define dso_local i64 @far_local_call(i64 %x) noinline {
; OBJ-LABEL: <far_local_call>:
; OBJ: d3 bc 03 00 00 00 00 {{.*}}call
; OBJ-NEXT: {{.*}}R_BEDROCK_CALL32S{{.*}}local_callee
  %value = call i64 @local_callee(i64 %x)
  %result = add i64 %value, 1
  ret i64 %result
}
