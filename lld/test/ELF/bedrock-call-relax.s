# REQUIRES: bedrock
# RUN: split-file %s %t
# RUN: llvm-mc -triple=bedrock -filetype=obj %t/input.s -o %t/input.o
# RUN: ld.lld --emit-relocs -e _start %t/input.o -o %t/relaxed
# RUN: llvm-objdump --triple=bedrock -dr %t/relaxed | FileCheck %s --check-prefix=RELAX
# RUN: ld.lld --no-relax --emit-relocs -e _start %t/input.o -o %t/unrelaxed
# RUN: llvm-objdump --triple=bedrock -dr %t/unrelaxed | FileCheck %s --check-prefix=NORELAX
# RUN: ld.lld --emit-relocs -T %t/far.ld %t/input.o -o %t/far
# RUN: llvm-objdump --triple=bedrock -dr %t/far | FileCheck %s --check-prefix=FAR

# RELAX-LABEL: <_start>:
# RELAX-NEXT: {{.*}}cb bc 02 4c 00 {{.*}}call
# RELAX-NEXT: {{.*}}R_BEDROCK_CALL16S{{.*}}target+0x3
# RELAX-NEXT: {{.*}}R_BEDROCK_RELAX
# RELAX-NEXT: {{.*}}cb b8 02 47 00 {{.*}}calleq
# RELAX-NEXT: {{.*}}R_BEDROCK_CALL16S{{.*}}target+0x3
# RELAX-NEXT: {{.*}}R_BEDROCK_RELAX
# RELAX-NEXT: {{.*}}cb bc 02 06 00 {{.*}}call
# RELAX-NEXT: {{.*}}R_BEDROCK_CALL16S{{.*}}local_target
# RELAX: {{.*}}cb bc 02 0a 00 {{.*}}call
# RELAX-NEXT: {{.*}}R_BEDROCK_CALL16S{{.*}}adjusted_local_target
# RELAX-NEXT: {{.*}}cb bc 02 36 00 {{.*}}call
# RELAX-NEXT: {{.*}}R_BEDROCK_CALL16S{{.*}}target+0x3
# RELAX: {{.*}}a4 30 {{.*}}jmp
# RELAX-NEXT: {{.*}}R_BEDROCK_BRDISP8S{{.*}}target+0x1
# RELAX-NEXT: {{.*}}R_BEDROCK_RELAX
# RELAX-NEXT: {{.*}}b2 2e {{.*}}jeq
# RELAX-NEXT: {{.*}}R_BEDROCK_BRDISP8S{{.*}}target+0x1
# RELAX-NEXT: {{.*}}R_BEDROCK_RELAX
# RELAX-NEXT: {{.*}}a4 03 {{.*}}jmp
# RELAX-NEXT: {{.*}}R_BEDROCK_BRDISP8S{{.*}}local_jump_target+0x1
# RELAX: {{.*}}a4 04 {{.*}}jmp
# RELAX-NEXT: {{.*}}R_BEDROCK_BRDISP8S{{.*}}adjusted_local_jump_target+0x1
# RELAX-NEXT: {{.*}}a4 26 {{.*}}jmp
# RELAX-NEXT: {{.*}}R_BEDROCK_BRDISP8S{{.*}}target+0x1
# RELAX-LABEL: <fixed>:
# RELAX-NEXT: {{.*}}db bc 03 {{.*}}len 9, call
# RELAX-NEXT: {{.*}}R_BEDROCK_CALL32S{{.*}}target+0x3
# RELAX-NEXT: {{.*}}d3 bc 03 {{.*}}call{{.*}}!l
# RELAX-NEXT: {{.*}}R_BEDROCK_CALL32S{{.*}}target+0x3
# RELAX-LABEL: <short_before_relaxed_call>:
# RELAX-NEXT: {{.*}}a4 07 {{.*}}jmp{{.*}}7
# RELAX-NEXT: {{.*}}R_BEDROCK_BRDISP8S{{.*}}.Lshort_after_relaxed_call
# RELAX-LABEL: <ij_before_relaxed_call>:
# RELAX-NEXT: {{.*}}cb da 24 12 0a {{.*}}ijult.l{{.*}}10
# RELAX-NEXT: {{.*}}R_BEDROCK_BRDISP8S{{.*}}.Lij_after_relaxed_call

# NORELAX-LABEL: <_start>:
# NORELAX-NEXT: {{.*}}d3 bc 03 {{[0-9a-f ]+}}{{.*}}call
# NORELAX-NEXT: {{.*}}R_BEDROCK_CALL32S{{.*}}target
# NORELAX-NEXT: {{.*}}R_BEDROCK_RELAX
# NORELAX-NEXT: {{.*}}d3 b8 12 {{[0-9a-f ]+}}{{.*}}calleq
# NORELAX-NEXT: {{.*}}R_BEDROCK_CALL32S{{.*}}target
# NORELAX-NEXT: {{.*}}R_BEDROCK_RELAX
# NORELAX-NEXT: {{.*}}cb bc 02 06 00 {{.*}}call
# NORELAX-NEXT: {{.*}}R_BEDROCK_CALL16S{{.*}}local_target
# NORELAX: {{.*}}cb bc 02 0c 00 {{.*}}call
# NORELAX-NEXT: {{.*}}R_BEDROCK_CALL16S{{.*}}adjusted_local_target
# NORELAX-NEXT: {{.*}}d3 bc 03 {{[0-9a-f ]+}}{{.*}}call
# NORELAX-NEXT: {{.*}}R_BEDROCK_CALL32S{{.*}}target
# NORELAX-NEXT: {{.*}}R_BEDROCK_RELAX
# NORELAX: {{.*}}d3 bc 07 {{[0-9a-f ]+}}{{.*}}jmp
# NORELAX-NEXT: {{.*}}R_BEDROCK_BRDISP32S{{.*}}target
# NORELAX-NEXT: {{.*}}R_BEDROCK_RELAX
# NORELAX-NEXT: {{.*}}d3 b8 32 {{[0-9a-f ]+}}{{.*}}jeq
# NORELAX-NEXT: {{.*}}R_BEDROCK_BRDISP32S{{.*}}target
# NORELAX-NEXT: {{.*}}R_BEDROCK_RELAX
# NORELAX-NEXT: {{.*}}a4 03 {{.*}}jmp
# NORELAX-NEXT: {{.*}}R_BEDROCK_BRDISP8S{{.*}}local_jump_target
# NORELAX: {{.*}}a4 09 {{.*}}jmp
# NORELAX-NEXT: {{.*}}R_BEDROCK_BRDISP8S{{.*}}adjusted_local_jump_target
# NORELAX-NEXT: {{.*}}d3 bc 07 {{[0-9a-f ]+}}{{.*}}jmp
# NORELAX-NEXT: {{.*}}R_BEDROCK_BRDISP32S{{.*}}target
# NORELAX-NEXT: {{.*}}R_BEDROCK_RELAX
# NORELAX-LABEL: <short_before_relaxed_call>:
# NORELAX-NEXT: {{.*}}a4 09 {{.*}}jmp{{.*}}9
# NORELAX-NEXT: {{.*}}R_BEDROCK_BRDISP8S{{.*}}.Lshort_after_relaxed_call
# NORELAX-LABEL: <ij_before_relaxed_call>:
# NORELAX-NEXT: {{.*}}cb da 24 12 0c {{.*}}ijult.l{{.*}}12
# NORELAX-NEXT: {{.*}}R_BEDROCK_BRDISP8S{{.*}}.Lij_after_relaxed_call

# FAR-LABEL: <_start>:
# FAR-NEXT: {{.*}}d3 bc 03 {{[0-9a-f ]+}}{{.*}}call
# FAR-NEXT: {{.*}}R_BEDROCK_CALL32S{{.*}}target
# FAR-NEXT: {{.*}}R_BEDROCK_RELAX
# FAR-NEXT: {{.*}}d3 b8 12 {{[0-9a-f ]+}}{{.*}}calleq
# FAR-NEXT: {{.*}}R_BEDROCK_CALL32S{{.*}}target
# FAR-NEXT: {{.*}}R_BEDROCK_RELAX
# FAR-NEXT: {{.*}}cb bc 02 06 00 {{.*}}call
# FAR-NEXT: {{.*}}R_BEDROCK_CALL16S{{.*}}local_target
# FAR: {{.*}}cb bc 02 0c 00 {{.*}}call
# FAR-NEXT: {{.*}}R_BEDROCK_CALL16S{{.*}}adjusted_local_target
# FAR-NEXT: {{.*}}d3 bc 03 {{[0-9a-f ]+}}{{.*}}call
# FAR-NEXT: {{.*}}R_BEDROCK_CALL32S{{.*}}target
# FAR-NEXT: {{.*}}R_BEDROCK_RELAX
# FAR: {{.*}}d3 bc 07 {{[0-9a-f ]+}}{{.*}}jmp
# FAR-NEXT: {{.*}}R_BEDROCK_BRDISP32S{{.*}}target
# FAR-NEXT: {{.*}}R_BEDROCK_RELAX
# FAR-NEXT: {{.*}}d3 b8 32 {{[0-9a-f ]+}}{{.*}}jeq
# FAR-NEXT: {{.*}}R_BEDROCK_BRDISP32S{{.*}}target
# FAR-NEXT: {{.*}}R_BEDROCK_RELAX
# FAR-NEXT: {{.*}}a4 03 {{.*}}jmp
# FAR-NEXT: {{.*}}R_BEDROCK_BRDISP8S{{.*}}local_jump_target
# FAR: {{.*}}a4 09 {{.*}}jmp
# FAR-NEXT: {{.*}}R_BEDROCK_BRDISP8S{{.*}}adjusted_local_jump_target
# FAR-NEXT: {{.*}}d3 bc 07 {{[0-9a-f ]+}}{{.*}}jmp
# FAR-NEXT: {{.*}}R_BEDROCK_BRDISP32S{{.*}}target
# FAR-NEXT: {{.*}}R_BEDROCK_RELAX

#--- input.s
.section .text.entry,"ax",@progbits
.p2align 0
.globl _start
_start:
  call target
  calleq target
  call local_target
  nop

local_target:
  ret

  call adjusted_local_target
  call target
adjusted_local_target:
  ret

  jmp target
  jeq target
  jmp local_jump_target
  nop

local_jump_target:
  ret

  jmp adjusted_local_jump_target
  jmp target
adjusted_local_jump_target:
  ret

## The text gives the length, or the size of the target. The linker keeps them.
fixed:
  len 9, call target
  call target!l

short_before_relaxed_call:
  .byte 0xa4
.Lshort_field:
  .byte 0
  .reloc .Lshort_field, R_BEDROCK_BRDISP8S, .Lshort_after_relaxed_call+1
  call target
.Lshort_after_relaxed_call:
  ret

ij_before_relaxed_call:
  .byte 0xcb, 0xda, 0x24, 0x12
.Lij_field:
  .byte 0
  .reloc .Lij_field, R_BEDROCK_BRDISP8S, .Lij_after_relaxed_call+4
  call target
.Lij_after_relaxed_call:
  ret

.section .text.target,"ax",@progbits
.p2align 0
.globl target
target:
  ret

#--- far.ld
SECTIONS {
  .text 0x10000 : { *(.text.entry) }
  .text.target 0x20000 : { *(.text.target) }
}
