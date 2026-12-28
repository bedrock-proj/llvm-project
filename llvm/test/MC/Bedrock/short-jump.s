# REQUIRES: bedrock-registered-target
# RUN: llvm-mc -triple=bedrock -filetype=obj %s -o %t.o
# RUN: llvm-objdump -dr %t.o | FileCheck %s

# A jump starts with the shortest form, which holds the target in its opcode.
# CHECK-LABEL: <near>:
# CHECK-NEXT: b0 {{.*}} jmp
# CHECK-NEXT: R_BEDROCK_BRDISP8S .Lend+0x1
# CHECK-NEXT: b2 {{.*}} jeq
# CHECK-NEXT: R_BEDROCK_BRDISP8S .Lend+0x1
near:
  jmp .Lend
  jeq .Lend
.Lend:
  ret

# CHECK-LABEL: <wider>:
# CHECK-NEXT: ca {{.*}} jmp
# CHECK-NEXT: R_BEDROCK_BRDISP16S .Lfar+0x3
# CHECK-NEXT: d2 {{.*}} jeq
# CHECK-NEXT: R_BEDROCK_BRDISP32S .Lfar+0x3
# CHECK-NEXT: d2 {{.*}} jmp
# CHECK-NEXT: R_BEDROCK_BRDISP32S other+0x3
wider:
  jmp .Lfar
  jeq .Lfar!l
  jmp other
  .zero 200
.Lfar:
  ret
