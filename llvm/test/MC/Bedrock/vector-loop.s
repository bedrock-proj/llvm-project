# REQUIRES: bedrock-registered-target
# RUN: llvm-mc -triple=bedrock -filetype=obj %s -o %t.o
# RUN: llvm-objdump -dr %t.o | FileCheck %s

# PLOOP starts with a displacement of 8 bits and takes 16 when the target is far.
# CHECK-LABEL: <loop>:
# CHECK-NEXT: cb {{.*}} ploop.l r1, r2, p0
# CHECK-NEXT: R_BEDROCK_BRDISP8S .Lnear+0x4
# CHECK-NEXT: cf {{.*}} ploop.q r1, r2, p1
# CHECK-NEXT: R_BEDROCK_BRDISP16S .Lfar+0x4
# CHECK-NEXT: cf {{.*}} ploop.b r1, r2, p2
# CHECK-NEXT: R_BEDROCK_BRDISP16S .Lnear+0x4
# CHECK-NEXT: cb {{.*}} ploop.w r3, r4, p15
# CHECK-NEXT: R_BEDROCK_BRDISP8S loop+0x4
# CHECK-NEXT: cf {{.*}} ploop.l r1, r2, p0
# CHECK-NEXT: R_BEDROCK_BRDISP16S other+0x4
loop:
  ploop.l r1, r2, p0, .Lnear
  ploop.q r1, r2, p1, .Lfar
  ploop.b r1, r2, p2, .Lnear!w
  ploop.w r3, r4, p15, loop
  ploop.l r1, r2, p0, other
.Lnear:
  .zero 200
.Lfar:
  ret
