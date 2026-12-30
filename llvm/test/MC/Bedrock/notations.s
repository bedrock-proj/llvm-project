; REQUIRES: bedrock-registered-target
; RUN: llvm-mc -triple=bedrock -filetype=obj %s -o %t.o
; RUN: llvm-readobj -r %t.o | FileCheck %s
; RUN: llvm-mc -triple=bedrock %s | llvm-mc -triple=bedrock -filetype=obj -o %t2.o
; RUN: cmp %t.o %t2.o

;; The notation of a relocation is its name in lowercase. Every relocation that
;; source can select is here, at a place where the ABI allows it.

; CHECK:      Section ({{.*}}) .rela.text {
; CHECK-NEXT:   R_BEDROCK_IMM8S x 0x0
; CHECK-NEXT:   R_BEDROCK_IMM16S x 0x0
; CHECK-NEXT:   R_BEDROCK_IMM32S x 0x0
; CHECK-NEXT:   R_BEDROCK_IMM64 x 0x8
.text
add.q x@imm8s, r1
add.q x@imm16s, r1
mov x@imm32s, r1
mov x@imm64+8, r1

; CHECK-NEXT:   R_BEDROCK_DISP8S x 0x0
; CHECK-NEXT:   R_BEDROCK_DISP16S x 0x0
; CHECK-NEXT:   R_BEDROCK_DISP32S x 0x0
; CHECK-NEXT:   R_BEDROCK_DISP64 x 0x0
; CHECK-NEXT:   R_BEDROCK_DISP32S x 0x0
; CHECK-NEXT:   R_BEDROCK_DISP64 x 0x0
mov.q [r1 + x@disp8s], r2
mov.q [r1 + x@disp16s], r2
mov.q [r1 + x@disp32s], r2
mov.q [ds:r1 + x@disp64], r2
mov.q [x@disp32s], r2
mov.q [x@disp64], r2

; CHECK-NEXT:   R_BEDROCK_PCREL8S x 0x3
; CHECK-NEXT:   R_BEDROCK_PCREL16S x 0x3
; CHECK-NEXT:   R_BEDROCK_PCREL32S x 0xB
; CHECK-NEXT:   R_BEDROCK_PCREL64 x 0x3
; CHECK-NEXT:   R_BEDROCK_PCREL32S x 0x5
; CHECK-NEXT:   R_BEDROCK_PCREL32S x 0x5
; CHECK-NEXT:   R_BEDROCK_PCREL32S x 0x5
; CHECK-NEXT:   R_BEDROCK_GOTPCREL32S x 0x3
; CHECK-NEXT:   R_BEDROCK_GOTPCREL64 x 0x3
; CHECK-NEXT:   R_BEDROCK_GOT_BASE_PCREL32S _GLOBAL_OFFSET_TABLE_ 0x3
; CHECK-NEXT:   R_BEDROCK_GOT_BASE_PCREL64 _GLOBAL_OFFSET_TABLE_ 0x3
; CHECK-NEXT:   R_BEDROCK_TLSDESC_GOTPCREL32S t 0x3
; CHECK-NEXT:   R_BEDROCK_TLSDESC_GOTPCREL64 t 0x3
mov.q [pc + x@pcrel8s], r2
mov.q [pc + x@pcrel16s], r2
mov.q [pc + x@pcrel32s + 8], r2
mov.q [pc + x@pcrel64], r2
mov.q [pc + r1 * 8 + x@pcrel32s], r2
mov.q [pc + r1 * 8 + x], r2
mov.q [pc + r1++ * 8 + x], r2
mov.q [pc + x@gotpcrel32s], r2
mov.q [pc + x@gotpcrel64], r2
lea.q [pc + _GLOBAL_OFFSET_TABLE_@got_base_pcrel32s], r2
lea.q [pc + _GLOBAL_OFFSET_TABLE_@got_base_pcrel64], r2
lea.q [pc + t@tlsdesc_gotpcrel32s], r0
lea.q [pc + t@tlsdesc_gotpcrel64], r0

; CHECK-NEXT:   R_BEDROCK_GOTOFF32S x 0x0
; CHECK-NEXT:   R_BEDROCK_GOTOFF64 x 0x0
; CHECK-NEXT:   R_BEDROCK_IMAGE_REL32S x 0x0
; CHECK-NEXT:   R_BEDROCK_IMAGE_REL64 x 0x0
; CHECK-NEXT:   R_BEDROCK_TLS_OFFSET32S t 0x0
; CHECK-NEXT:   R_BEDROCK_TLS_OFFSET64 t 0x0
; CHECK-NEXT:   R_BEDROCK_TLS_OFFSET32S t 0x0
lea.q [r1 + x@gotoff32s], r2
mov x@gotoff64, r2
lea.q [r1 + x@image_rel32s], r2
mov x@image_rel64, r2
mov t@tls_offset32s, r2
mov t@tls_offset64, r2
mov.q [gs0:0 + t@tls_offset32s], r2

; CHECK-NEXT:   R_BEDROCK_BRDISP8S x 0x1
; CHECK-NEXT:   R_BEDROCK_BRDISP16S x 0x2
; CHECK-NEXT:   R_BEDROCK_RELAX - 0x0
; CHECK-NEXT:   R_BEDROCK_BRDISP32S x 0x2
; CHECK-NEXT:   R_BEDROCK_RELAX - 0x0
; CHECK-NEXT:   R_BEDROCK_PLT32S f 0x2
; CHECK-NEXT:   R_BEDROCK_RELAX - 0x0
; CHECK-NEXT:   R_BEDROCK_CALL16S f 0x2
; CHECK-NEXT:   R_BEDROCK_CALL19S f 0x1
; CHECK-NEXT:   R_BEDROCK_CALL32S f 0x2
; CHECK-NEXT:   R_BEDROCK_RELAX - 0x0
; CHECK-NEXT:   R_BEDROCK_PLT16S f 0x2
; CHECK-NEXT:   R_BEDROCK_PLT19S f 0x1
; CHECK-NEXT:   R_BEDROCK_PLT32S f 0x2
; CHECK-NEXT:   R_BEDROCK_RELAX - 0x0
; CHECK-NEXT: }
jmp x@brdisp8s
jeq x@brdisp16s
jmp x@brdisp32s
jmp f@plt32s
callne f@call16s
call f@call19s
call f@call32s
callne f@plt16s
call f@plt19s
call f@plt32s

; CHECK:      Section ({{.*}}) .rela.data {
; CHECK-NEXT:   R_BEDROCK_ABS8 x 0x0
; CHECK-NEXT:   R_BEDROCK_ABS16 x 0x0
; CHECK-NEXT:   R_BEDROCK_ABS32S x 0x0
; CHECK-NEXT:   R_BEDROCK_ABS64 x 0x0
; CHECK-NEXT:   R_BEDROCK_PCREL16S x 0x0
; CHECK-NEXT:   R_BEDROCK_PCREL32S x 0x4
; CHECK-NEXT:   R_BEDROCK_PCREL64 x 0x0
; CHECK-NEXT:   R_BEDROCK_SECTION_REL32 x 0x0
; CHECK-NEXT:   R_BEDROCK_SECTION_REL64 x 0x0
; CHECK-NEXT:   R_BEDROCK_GOT64 x 0x0
; CHECK-NEXT:   R_BEDROCK_GOTPCREL32S x 0x0
; CHECK-NEXT:   R_BEDROCK_GOTOFF64 x 0x0
; CHECK-NEXT:   R_BEDROCK_PLT64 f 0x0
; CHECK-NEXT:   R_BEDROCK_PLTPCREL32S f 0x0
; CHECK-NEXT:   R_BEDROCK_SIZE32 x 0x0
; CHECK-NEXT:   R_BEDROCK_SIZE64 local 0x0
; CHECK-NEXT:   R_BEDROCK_TLS_MODULE_OFFSET32 t 0x0
; CHECK-NEXT:   R_BEDROCK_TLS_MODULE_OFFSET64 t 0x0
; CHECK-NEXT:   R_BEDROCK_IMAGE_REL32S x 0x0
; CHECK-NEXT:   R_BEDROCK_IMAGE_REL64 x 0x0
; CHECK-NEXT: }
.data
.byte x@abs8
.short x@abs16
.long x@abs32s
.quad x@abs64
.short x@pcrel16s
.long x@pcrel32s+4
.quad x@pcrel64
.long x@section_rel32
.quad x@section_rel64
.quad x@got64
.long x@gotpcrel32s
.quad x@gotoff64
.quad f@plt64
.long f@pltpcrel32s
.long x@size32
.quad local@size64
.long t@tls_module_offset32
.quad t@tls_module_offset64
.long x@image_rel32s
.quad x@image_rel64
local:
.quad 0
.size local, 8
