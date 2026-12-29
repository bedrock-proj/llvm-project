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
# CHECK-NEXT: c4 00 {{.*}} jmp
# CHECK-NEXT: R_BEDROCK_BRDISP16S .Lfar+0x2
# CHECK-NEXT: cc 12 {{.*}} jeq
# CHECK-NEXT: R_BEDROCK_BRDISP32S .Lfar+0x2
# CHECK-NEXT: cc 10 {{.*}} jmp
# CHECK-NEXT: R_BEDROCK_BRDISP32S other+0x2
wider:
  jmp .Lfar
  jeq .Lfar!l
  jmp other
  .zero 200
.Lfar:
  ret

# A test if one register is zero names the register twice in every form.
# CHECK-LABEL: <zero_test>:
# CHECK-NEXT: c3 13 {{.*}} testjeq.q r3, r3
# CHECK-NEXT: R_BEDROCK_BRDISP8S .Lnear_zero+0x2
# CHECK-NEXT: cb 63 44 {{.*}} testjne.l r4, r4
# CHECK-NEXT: R_BEDROCK_BRDISP16S .Lfar_zero+0x3
# CHECK-NEXT: c7 32 33 {{.*}} testjeq.q r3, r3
# CHECK-NEXT: R_BEDROCK_BRDISP8S .Lnear_zero+0x3
zero_test:
  testjeq.q r3, r3, .Lnear_zero
  testjne.l r4, r4, .Lfar_zero
  testjeq.q r3, r3, .Lnear_zero!b
.Lnear_zero:
  .zero 200
.Lfar_zero:
  ret
