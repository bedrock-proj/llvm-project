# REQUIRES: bedrock
# RUN: split-file %s %t
# RUN: llvm-mc -triple=bedrock -filetype=obj %t/input.s -o %t/input.o
# RUN: ld.lld --emit-relocs -e _start %t/input.o -o %t/relaxed
# RUN: llvm-objdump --triple=bedrock -dr %t/relaxed | FileCheck %s --check-prefix=RELAX
# RUN: ld.lld --no-relax --emit-relocs -e _start %t/input.o -o %t/unrelaxed
# RUN: llvm-objdump --triple=bedrock -dr %t/unrelaxed | FileCheck %s --check-prefix=NORELAX
# RUN: ld.lld --emit-relocs -T %t/far.ld %t/input.o -o %t/far
# RUN: llvm-objdump --triple=bedrock -dr %t/far | FileCheck %s --check-prefix=FAR

## The ends of the 19-bit field, and the first distances outside it.
# RUN: llvm-mc -triple=bedrock -filetype=obj %t/ends.s -o %t/ends.o
# RUN: ld.lld -Ttext=0x100000 --defsym=high=0x13ffff --defsym=low=0xc0004 \
# RUN:   --defsym=above=0x140008 --defsym=below=0xc000e %t/ends.o -o %t/ends
# RUN: llvm-objdump --triple=bedrock -d %t/ends | FileCheck %s --check-prefix=ENDS
# ENDS:      100000: c7 e3 ff ff {{.*}}call 262143
# ENDS-NEXT: 100004: c7 e4 00 00 {{.*}}call -262144
# ENDS-NEXT: 100008: d2 7f 21 00 00 04 00 {{.*}}call 262144
# ENDS-NEXT: 10000f: d2 7f 21 ff ff fb ff {{.*}}call -262145

# RELAX-LABEL: <_start>:
# RELAX-NEXT: {{.*}}c7 e0 00 46 {{.*}}call
# RELAX-NEXT: {{.*}}R_BEDROCK_CALL19S{{.*}}target+0x1
# RELAX-NEXT: {{.*}}R_BEDROCK_RELAX
# RELAX-NEXT: {{.*}}ca 77 12 42 00 {{.*}}calleq
# RELAX-NEXT: {{.*}}R_BEDROCK_CALL16S{{.*}}target+0x3
# RELAX-NEXT: {{.*}}R_BEDROCK_RELAX
# RELAX-NEXT: {{.*}}c7 e0 00 05 {{.*}}call
# RELAX-NEXT: {{.*}}R_BEDROCK_CALL19S{{.*}}local_target
# RELAX: {{.*}}c7 e0 00 08 {{.*}}call
# RELAX-NEXT: {{.*}}R_BEDROCK_CALL19S{{.*}}adjusted_local_target
# RELAX-NEXT: {{.*}}c7 e0 00 33 {{.*}}call
# RELAX-NEXT: {{.*}}R_BEDROCK_PLT19S{{.*}}target+0x1
# RELAX: {{.*}}b0 2e {{.*}}jmp
# RELAX-NEXT: {{.*}}R_BEDROCK_BRDISP8S{{.*}}target+0x1
# RELAX-NEXT: {{.*}}R_BEDROCK_RELAX
# RELAX-NEXT: {{.*}}b2 2c {{.*}}jeq
# RELAX-NEXT: {{.*}}R_BEDROCK_BRDISP8S{{.*}}target+0x1
# RELAX-NEXT: {{.*}}R_BEDROCK_RELAX
# RELAX-NEXT: {{.*}}b0 03 {{.*}}jmp
# RELAX-NEXT: {{.*}}R_BEDROCK_BRDISP8S{{.*}}local_jump_target+0x1
# RELAX: {{.*}}b0 04 {{.*}}jmp
# RELAX-NEXT: {{.*}}R_BEDROCK_BRDISP8S{{.*}}adjusted_local_jump_target+0x1
# RELAX-NEXT: {{.*}}b0 24 {{.*}}jmp
# RELAX-NEXT: {{.*}}R_BEDROCK_BRDISP8S{{.*}}target+0x1
# RELAX-LABEL: <fixed>:
# RELAX-NEXT: {{.*}}da 7f 21 {{.*}}len 9, call
# RELAX-NEXT: {{.*}}R_BEDROCK_CALL32S{{.*}}target+0x3
# RELAX-NEXT: {{.*}}d2 7f 21 {{.*}}call
# RELAX-NEXT: {{.*}}R_BEDROCK_CALL32S{{.*}}target+0x3
# RELAX-LABEL: <short_before_relaxed_call>:
# RELAX-NEXT: {{.*}}b0 06 {{.*}}jmp{{.*}}6
# RELAX-NEXT: {{.*}}R_BEDROCK_BRDISP8S{{.*}}.Lshort_after_relaxed_call
# RELAX-LABEL: <ij_before_relaxed_call>:
# RELAX-NEXT: {{.*}}cb d4 84 12 09 {{.*}}ijult.l{{.*}}9
# RELAX-NEXT: {{.*}}R_BEDROCK_BRDISP8S{{.*}}.Lij_after_relaxed_call

# NORELAX-LABEL: <_start>:
# NORELAX-NEXT: {{.*}}d2 7f 21 {{[0-9a-f ]+}}{{.*}}call
# NORELAX-NEXT: {{.*}}R_BEDROCK_CALL32S{{.*}}target
# NORELAX-NEXT: {{.*}}R_BEDROCK_RELAX
# NORELAX-NEXT: {{.*}}d2 7f 12 {{[0-9a-f ]+}}{{.*}}calleq
# NORELAX-NEXT: {{.*}}R_BEDROCK_CALL32S{{.*}}target
# NORELAX-NEXT: {{.*}}R_BEDROCK_RELAX
# NORELAX-NEXT: {{.*}}c7 e0 00 05 {{.*}}call
# NORELAX-NEXT: {{.*}}R_BEDROCK_CALL19S{{.*}}local_target
# NORELAX: {{.*}}c7 e0 00 0b {{.*}}call
# NORELAX-NEXT: {{.*}}R_BEDROCK_CALL19S{{.*}}adjusted_local_target
# NORELAX-NEXT: {{.*}}d2 7f 21 {{[0-9a-f ]+}}{{.*}}call
# NORELAX-NEXT: {{.*}}R_BEDROCK_PLT32S{{.*}}target
# NORELAX-NEXT: {{.*}}R_BEDROCK_RELAX
# NORELAX: {{.*}}d2 7f 20 {{[0-9a-f ]+}}{{.*}}jmp
# NORELAX-NEXT: {{.*}}R_BEDROCK_BRDISP32S{{.*}}target
# NORELAX-NEXT: {{.*}}R_BEDROCK_RELAX
# NORELAX-NEXT: {{.*}}d2 7f 02 {{[0-9a-f ]+}}{{.*}}jeq
# NORELAX-NEXT: {{.*}}R_BEDROCK_BRDISP32S{{.*}}target
# NORELAX-NEXT: {{.*}}R_BEDROCK_RELAX
# NORELAX-NEXT: {{.*}}b0 03 {{.*}}jmp
# NORELAX-NEXT: {{.*}}R_BEDROCK_BRDISP8S{{.*}}local_jump_target
# NORELAX: {{.*}}b0 09 {{.*}}jmp
# NORELAX-NEXT: {{.*}}R_BEDROCK_BRDISP8S{{.*}}adjusted_local_jump_target
# NORELAX-NEXT: {{.*}}d2 7f 20 {{[0-9a-f ]+}}{{.*}}jmp
# NORELAX-NEXT: {{.*}}R_BEDROCK_BRDISP32S{{.*}}target
# NORELAX-NEXT: {{.*}}R_BEDROCK_RELAX
# NORELAX-LABEL: <short_before_relaxed_call>:
# NORELAX-NEXT: {{.*}}b0 09 {{.*}}jmp{{.*}}9
# NORELAX-NEXT: {{.*}}R_BEDROCK_BRDISP8S{{.*}}.Lshort_after_relaxed_call
# NORELAX-LABEL: <ij_before_relaxed_call>:
# NORELAX-NEXT: {{.*}}cb d4 84 12 0c {{.*}}ijult.l{{.*}}12
# NORELAX-NEXT: {{.*}}R_BEDROCK_BRDISP8S{{.*}}.Lij_after_relaxed_call

# FAR-LABEL: <_start>:
# FAR-NEXT: {{.*}}d2 7f 21 {{[0-9a-f ]+}}{{.*}}call
# FAR-NEXT: {{.*}}R_BEDROCK_CALL32S{{.*}}target
# FAR-NEXT: {{.*}}R_BEDROCK_RELAX
# FAR-NEXT: {{.*}}d2 7f 12 {{[0-9a-f ]+}}{{.*}}calleq
# FAR-NEXT: {{.*}}R_BEDROCK_CALL32S{{.*}}target
# FAR-NEXT: {{.*}}R_BEDROCK_RELAX
# FAR-NEXT: {{.*}}c7 e0 00 05 {{.*}}call
# FAR-NEXT: {{.*}}R_BEDROCK_CALL19S{{.*}}local_target
# FAR: {{.*}}c7 e0 00 0b {{.*}}call
# FAR-NEXT: {{.*}}R_BEDROCK_CALL19S{{.*}}adjusted_local_target
# FAR-NEXT: {{.*}}d2 7f 21 {{[0-9a-f ]+}}{{.*}}call
# FAR-NEXT: {{.*}}R_BEDROCK_PLT32S{{.*}}target
# FAR-NEXT: {{.*}}R_BEDROCK_RELAX
# FAR: {{.*}}d2 7f 20 {{[0-9a-f ]+}}{{.*}}jmp
# FAR-NEXT: {{.*}}R_BEDROCK_BRDISP32S{{.*}}target
# FAR-NEXT: {{.*}}R_BEDROCK_RELAX
# FAR-NEXT: {{.*}}d2 7f 02 {{[0-9a-f ]+}}{{.*}}jeq
# FAR-NEXT: {{.*}}R_BEDROCK_BRDISP32S{{.*}}target
# FAR-NEXT: {{.*}}R_BEDROCK_RELAX
# FAR-NEXT: {{.*}}b0 03 {{.*}}jmp
# FAR-NEXT: {{.*}}R_BEDROCK_BRDISP8S{{.*}}local_jump_target
# FAR: {{.*}}b0 09 {{.*}}jmp
# FAR-NEXT: {{.*}}R_BEDROCK_BRDISP8S{{.*}}adjusted_local_jump_target
# FAR-NEXT: {{.*}}d2 7f 20 {{[0-9a-f ]+}}{{.*}}jmp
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
  call target@plt32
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
  .byte 0xb0
.Lshort_field:
  .byte 0
  .reloc .Lshort_field, R_BEDROCK_BRDISP8S, .Lshort_after_relaxed_call+1
  call target
.Lshort_after_relaxed_call:
  ret

ij_before_relaxed_call:
  .byte 0xcb, 0xd4, 0x84, 0x12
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

#--- ends.s
.globl _start
_start:
  call high
  call low
  call above
  call below

#--- far.ld
SECTIONS {
  .text 0x10000 : { *(.text.entry) }
  .text.target 0x80000 : { *(.text.target) }
}
