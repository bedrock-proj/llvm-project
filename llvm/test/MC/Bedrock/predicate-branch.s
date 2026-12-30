# REQUIRES: bedrock-registered-target
# RUN: llvm-mc -triple=bedrock -filetype=obj %s -o %t.o
# RUN: llvm-objdump -dr %t.o | FileCheck %s

# CHECK-LABEL: <loop>:
# CHECK-NEXT: bpany p1
# CHECK-NEXT: R_BEDROCK_BRDISP32S loop+0x4
# CHECK-NEXT: bpnone p2
# CHECK-NEXT: R_BEDROCK_BRDISP32S other+0x4
# CHECK-NEXT: bpall.w p3
# CHECK-NEXT: R_BEDROCK_BRDISP32S .Lend+0x4
loop:
  bpany p1, loop
  bpnone p2, other
  bpall.w p3, .Lend
.Lend:
  ret
