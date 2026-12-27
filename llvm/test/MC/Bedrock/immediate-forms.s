# REQUIRES: bedrock-registered-target
# RUN: llvm-mc -triple=bedrock -show-encoding %s | FileCheck %s
# RUN: llvm-mc -triple=bedrock -filetype=obj %s -o %t
# RUN: llvm-objdump -d %t | FileCheck %s --check-prefix=DISASM
# RUN: not llvm-mc -triple=bedrock --defsym=ERR=1 %s 2>&1 \
# RUN:   | FileCheck %s --check-prefix=ERROR

# The forms that take an immediate or a register besides their EA forms.

# CHECK: shl.l 5, r1 {{.*}}encoding: [0xc2,0x88,0x51]
# DISASM: shl.l 5, r1
shl.l 5, r1
# CHECK: ror.b 63, r2 {{.*}}encoding: [0xc2,0xc3,0xf2]
# DISASM: ror.b 63, r2
ror.b 63, r2
# CHECK: shl.l 5, [r1] {{.*}}encoding: [0xc7,0xd5,0xa2,0x81]
# DISASM: shl.l 5, [r1]
shl.l 5, [r1]
# CHECK: crc32.l r2, r1 {{.*}}encoding: [0xcb,0xf4,0x00,0x02,0x21]
# DISASM: crc32.l r2, r1
crc32.l r2, r1
# CHECK: crc32c.q r2, r1 {{.*}}encoding: [0xcb,0xf4,0x00,0x07,0x21]
# DISASM: crc32c.q r2, r1
crc32c.q r2, r1
# CHECK: test.l 5, [r1] {{.*}}encoding: [0xcf,0xf4,0x00,0x0c,0x01,0x05]
# DISASM: test.l 5, [r1]
test.l 5, [r1]
# CHECK: test.w -1!w, [r1 + 8] {{.*}}encoding: [0xd7,0xf4,0x00,0x0a,0xc4,0x08,0xff,0xff]
# DISASM: test.w -1!w, [r1 + 8]
test.w -1!w, [r1 + 8]
# CHECK: moveq 5, r1 {{.*}}encoding: [0xcf,0xf4,0x00,0xe0,0x84,0x05]
# DISASM: moveq 5, r1
moveq 5, r1
# CHECK: moveq 200, r1 {{.*}}encoding: [0xcf,0xf4,0x00,0xe4,0x84,0xc8]
# DISASM: moveq 200, r1
moveq 200, r1
# CHECK: movne 4294967295, r1 {{.*}}encoding: [0xdb,0xf4,0x00,0xe4,0xc6,0xff,0xff,0xff,0xff]
# DISASM: movne 4294967295, r1
movne 0xffffffff, r1
# CHECK: movne 5!l, r1 {{.*}}encoding: [0xdb,0xf4,0x00,0xe0,0xc6,0x05,0x00,0x00,0x00]
# DISASM: movne 5!l, r1
movne 5!l, r1
# CHECK: movf 0, r1 {{.*}}encoding: [0xcf,0xf4,0x00,0xe0,0x44,0x00]
# DISASM: movf 0, r1
movf 0, r1
# CHECK: cmpjeq.l 5, r1, 4 {{.*}}encoding: [0xd3,0xf4,0x01,0x68,0x84,0x05,0x04]
# DISASM: cmpjeq.l 5, r1, 4
cmpjeq.l 5, r1, 4
# CHECK: cmpjlt.q 1000, r1, 400 {{.*}}encoding: [0xdb,0xf4,0x01,0x7f,0x05,0xe8,0x03,0x90,0x01]
# DISASM: cmpjlt.q 1000, r1, 400
cmpjlt.q 1000, r1, 400

.ifdef ERR
# A constant result needs no instruction of its own, and an order that gives the
# same flags has one form.
# ERROR: :[[@LINE+1]]:{{[0-9]+}}: error: invalid operand for instruction
clz.q 5, r1
# ERROR: :[[@LINE+1]]:{{[0-9]+}}: error: invalid operand for instruction
cls.q 5, r1
# ERROR: :[[@LINE+1]]:{{[0-9]+}}: error: invalid operand for instruction
ctz.q 5, r1
# ERROR: :[[@LINE+1]]:{{[0-9]+}}: error: invalid operand for instruction
cts.q 5, r1
# ERROR: :[[@LINE+1]]:{{[0-9]+}}: error: invalid operand for instruction
popcnt.q 5, r1
# ERROR: :[[@LINE+1]]:{{[0-9]+}}: error: invalid operand for instruction
parity.q 5, r1
# ERROR: :[[@LINE+1]]:{{[0-9]+}}: error: invalid operand for instruction
cmp.l 5, 6
# ERROR: :[[@LINE+1]]:{{[0-9]+}}: error: invalid operand for instruction
btest 5, 6
# ERROR: :[[@LINE+1]]:{{[0-9]+}}: error: invalid operand for instruction
test.l r1, 5
# ERROR: :[[@LINE+1]]:{{[0-9]+}}: error: invalid operand for instruction
moveq.l 5, r1
.endif
