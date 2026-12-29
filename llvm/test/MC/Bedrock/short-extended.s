# RUN: llvm-mc -triple=bedrock -show-encoding %s | FileCheck %s
# RUN: llvm-mc -triple=bedrock -filetype=obj %s -o %t.o
# RUN: llvm-objdump -d %t.o | FileCheck %s --check-prefix=DISASM

# An extended opcode of 2 bytes always has a payload. T and F in the place of
# the condition give JMP, CALL, SUB and ADD.

# CHECK: jmp 128 {{.*}}encoding: [0xc4,0x00,0x80,0x00]
# DISASM: jmp 128{{$}}
jmp 128
# CHECK: jmp 32768 {{.*}}encoding: [0xcc,0x10,0x00,0x80,0x00,0x00]
# DISASM: jmp 32768{{$}}
jmp 32768
# CHECK: jeq -129 {{.*}}encoding: [0xc4,0x02,0x7f,0xff]
# DISASM: jeq -129{{$}}
jeq -129
# CHECK: jgt 32768 {{.*}}encoding: [0xcc,0x1f,0x00,0x80,0x00,0x00]
# DISASM: jgt 32768{{$}}
jgt 32768
# CHECK: call 262144 {{.*}}encoding: [0xcc,0x30,0x00,0x00,0x04,0x00]
# DISASM: call 262144{{$}}
call 262144
# CHECK: callne 5 {{.*}}encoding: [0xc4,0x23,0x05,0x00]
# DISASM: callne 5{{$}}
callne 5
# CHECK: callgt -32769 {{.*}}encoding: [0xcc,0x3f,0xff,0x7f,0xff,0xff]
# DISASM: callgt -32769{{$}}
callgt -32769
# CHECK: sub.q 256, sp {{.*}}encoding: [0xc4,0x01,0x00,0x01]
# DISASM: sub.q 256, sp{{$}}
sub.q 256, sp
# CHECK: sub.q -32769, sp {{.*}}encoding: [0xcc,0x11,0xff,0x7f,0xff,0xff]
# DISASM: sub.q -32769, sp{{$}}
sub.q -32769, sp
# CHECK: add.q -1, sp {{.*}}encoding: [0xc4,0x21,0xff,0xff]
# DISASM: add.q -1, sp{{$}}
add.q -1, sp
# CHECK: add.q 32768, sp {{.*}}encoding: [0xcc,0x31,0x00,0x80,0x00,0x00]
# DISASM: add.q 32768, sp{{$}}
add.q 32768, sp
# CHECK: mov -128, r0 {{.*}}encoding: [0xc0,0x40,0x80]
# DISASM: mov -128, r0{{$}}
mov -128, r0
# CHECK: mov -129, r15 {{.*}}encoding: [0xc4,0x5f,0x7f,0xff]
# DISASM: mov -129, r15{{$}}
mov -129, r15
# CHECK: mov -32769, r15 {{.*}}encoding: [0xcc,0x6f,0xff,0x7f,0xff,0xff]
# DISASM: mov -32769, r15{{$}}
mov -32769, r15
# CHECK: mov -2147483649, r15 {{.*}}encoding: [0xdc,0x7f,0xff,0xff,0xff,0x7f,0xff,0xff,0xff,0xff]
# DISASM: mov -2147483649, r15{{$}}
mov -2147483649, r15
# LEN gives padding, and takes no form that cannot have it.
# CHECK: len 4, mov 5!b, r1 {{.*}}encoding: [0xc4,0x41,0x05,0x00]
# DISASM: len 4, mov 5!b, r1{{$}}
len 4, mov 5, r1
# CHECK: len 17, sub.q 1, sp {{.*}}encoding: [0xf8,0x01,0x01,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00]
# DISASM: len 17, sub.q 1, sp{{$}}
len 17, sub.q 1, sp
# CHECK: len 5, jeq 5 {{.*}}encoding: [0xc8,0x02,0x05,0x00,0x00]
# DISASM: len 5, jeq 5{{$}}
len 5, jeq 5
