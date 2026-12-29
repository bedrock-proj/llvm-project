# REQUIRES: bedrock-registered-target
# RUN: llvm-mc -triple=bedrock -filetype=obj %s -o %t.o
# RUN: llvm-objdump -dr %t.o | FileCheck %s

# The relocation of the target is after the immediate. The linker has no shorter
# form for an instruction that compares, so nothing marks the relocation.
# CHECK: cmpjeq.l 5, r1
# CHECK-NEXT: R_BEDROCK_BRDISP16S f+0x4
# CHECK-NEXT: cmpjne.q 100000, r1
# CHECK-NEXT: R_BEDROCK_BRDISP16S f+0x7
# CHECK-NEXT: cmpjne.q r2, r1
# CHECK-NEXT: R_BEDROCK_BRDISP16S f+0x3
# CHECK-NEXT: jmp
# CHECK-NEXT: R_BEDROCK_BRDISP32S f+0x2
# CHECK-NEXT: R_BEDROCK_RELAX
cmpjeq.l 5, r1, f
cmpjne.q 100000, r1, f
cmpjne.q r2, r1, f
jmp f
