# REQUIRES: bedrock-registered-target
# RUN: llvm-mc -triple=bedrock -filetype=obj %s -o %t.o
# RUN: llvm-objdump -dr %t.o | FileCheck %s
# RUN: not llvm-mc -triple=bedrock -filetype=obj --defsym=BAD=1 %s -o /dev/null \
# RUN:   2>&1 | FileCheck %s --check-prefix=ERROR

# CHECK-LABEL: <loop>:
# CHECK-NEXT: c7 ef 2c 12 ptest p1, p2
# CHECK-NEXT: cb ec 03 12 00 ptestjne p1, p2, 0
# CHECK-NEXT: R_BEDROCK_BRDISP8S loop+0x4
# CHECK-NEXT: ptestjult p15, p0, 0
# CHECK-NEXT: R_BEDROCK_BRDISP8S near+0x4
# CHECK-NEXT: cf ec 82 34 00 00 ptestjeq p3, p4, 0!w
# CHECK-NEXT: R_BEDROCK_BRDISP16S far+0x4
# CHECK-NEXT: ptestjuge p3, p4, 0!w
# CHECK-NEXT: R_BEDROCK_BRDISP16S other+0x4
loop:
  ptest p1, p2
  ptestjne p1, p2, loop
  ptestjult p15, p0, near
  ptestjeq p3, p4, far
  ptestjuge p3, p4, other
near:
  ret
  .space 200
far:
  ret

.ifdef BAD
# ERROR: error:
  ptestjt p1, p2, loop
# ERROR: error:
  ptestjf p1, p2, loop
# ERROR: error:
  ptest.l p1, p2
# ERROR: error:
  bpany p1, loop
.endif
