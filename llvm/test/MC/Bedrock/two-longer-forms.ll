; RUN: llc -mtriple=bedrock -function-sections -filetype=obj < %s -o %t.o
; RUN: llvm-objdump -dr %t.o | FileCheck %s

; The only instruction of a section takes its longest form at once.
; CHECK-LABEL: <tail>:
; CHECK-NEXT: d3 bc 07 00 00 00 00 {{.*}}jmp
; CHECK-NEXT: R_BEDROCK_BRDISP32S{{.*}}far+0x3
define i32 @tail(i32 %a) nounwind {
  %r = tail call i32 @far(i32 %a)
  ret i32 %r
}

declare i32 @far(i32)
