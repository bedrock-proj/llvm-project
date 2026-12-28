# RUN: llvm-mc -triple=bedrock -show-encoding %s | FileCheck %s
# RUN: llvm-mc -triple=bedrock -filetype=obj %s -o %t
# RUN: llvm-objdump -d %t | FileCheck %s --check-prefix=DISASM
# RUN: not llvm-mc -triple=bedrock --defsym=ERR=1 %s 2>&1 \
# RUN:   | FileCheck %s --check-prefix=ERROR

# A move to a register has no operation size. It takes the shortest payload,
# signed or unsigned, that gives the 64-bit value.

# CHECK: mov 5, r1 {{.*}}encoding: [0xa1,0x05]
# DISASM: mov 5, r1
mov 5, r1
# The form that holds an unsigned byte has no payload to give a size to.
# CHECK: mov 5!b, r1 {{.*}}encoding: [0xc7,0x84,0x01,0x05]
# DISASM: mov 5!b, r1
mov 5!b, r1
# CHECK: mov -1, r1 {{.*}}encoding: [0xc7,0x84,0x01,0xff]
# DISASM: mov -1, r1
mov -1, r1
# CHECK: mov 200, r1 {{.*}}encoding: [0xa1,0xc8]
# DISASM: mov 200, r1
mov 200, r1
# CHECK: mov 40000, r1 {{.*}}encoding: [0xcb,0x8c,0x11,0x40,0x9c]
# DISASM: mov 40000, r1
mov 40000, r1
# CHECK: mov 4294967295, r1 {{.*}}encoding: [0xd3,0x8c,0x21,0xff,0xff,0xff,0xff]
# DISASM: mov 4294967295, r1
mov 0xffffffff, r1
# CHECK: mov 200!w, r1 {{.*}}encoding: [0xcb,0x84,0x11,0xc8,0x00]
# DISASM: mov 200!w, r1
mov 200!w, r1

# A move to memory has one.

# CHECK: mov.q 4294967295, [r1] {{.*}}encoding: [0xd2,0x5b,0x01,0xff,0xff,0xff,0xff]
# DISASM: mov.q 4294967295, [r1]
mov.q 0xffffffff, [r1]
# CHECK: mov.l -1, [r1] {{.*}}encoding: [0xc6,0x50,0x01,0xff]
# DISASM: mov.l -1, [r1]
mov.l 0xffffffff, [r1]

.ifdef ERR
# ERROR: [[#@LINE+1]]:10: error: invalid operand for instruction
mov.l 5, r1
# ERROR: [[#@LINE+1]]:9: error: invalid operand for instruction
extsq.b 5, r1
# ERROR: [[#@LINE+1]]:9: error: invalid operand for instruction
extzq.b 5, [r1]
.endif
