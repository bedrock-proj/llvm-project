# RUN: llvm-mc -triple=bedrock -filetype=obj %s -o %t.o
# RUN: llvm-readobj -r %t.o | FileCheck %s --check-prefix=RELOC
# RUN: llvm-readelf -x .data %t.o | FileCheck %s --check-prefix=DATA

## The linker changes only the distance over the call.
# RELOC:      Section {{.*}} .rela.text {
# RELOC-NEXT:   0x5 R_BEDROCK_CALL32S target 0x3
# RELOC-NEXT:   0x5 R_BEDROCK_RELAX - 0x0
# RELOC-NEXT: }
# RELOC-NEXT: Section {{.*}} .rela.data {
# RELOC-NEXT:   0x2 R_BEDROCK_SET_ULEB128 .Lafter 0x0
# RELOC-NEXT:   0x2 R_BEDROCK_SUB_ULEB128 start 0x0
# RELOC-NEXT:   0x3 R_BEDROCK_ADD8 .Lafter 0x0
# RELOC-NEXT:   0x3 R_BEDROCK_SUB8 start 0x0
# RELOC-NEXT: }

# DATA: 0x00000000 02020900

.text
start:
  nop
  nop
.Lbefore:
  call target
.Lafter:
  ret

.data
.uleb128 .Lbefore - start
.byte .Lbefore - start
.uleb128 .Lafter - start
.byte .Lafter - start
