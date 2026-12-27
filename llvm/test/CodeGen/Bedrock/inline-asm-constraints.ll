; REQUIRES: bedrock-registered-target
; RUN: llc -mtriple=bedrock -O2 -verify-machineinstrs < %s | FileCheck %s
; RUN: llc -mtriple=bedrock -O0 -verify-machineinstrs -filetype=obj < %s -o /dev/null

target triple = "bedrock"

define i64 @register(i64 %x, ptr %p) {
; CHECK-LABEL: register:
; CHECK: mov.q r0, [r1]
; CHECK: add.q r1, r0
  call void asm sideeffect "mov.q $0, [$1]", "r,r"(i64 %x, ptr %p)
  %sum = call i64 asm "add.q $2, $0", "=r,0,r"(i64 %x, ptr %p)
  ret i64 %sum
}

define i32 @narrow_register(i32 %x) {
; CHECK-LABEL: narrow_register:
; CHECK: add.l 1, r0
  %y = call i32 asm "add.l $2, $0", "=r,0,n"(i32 %x, i32 1)
  ret i32 %y
}

define void @memory(ptr %p) {
; CHECK-LABEL: memory:
; CHECK: inc.q [r0]
; CHECK: inc.q [r0 + 24]
; CHECK: inc.q [r0 - 8]
  %after = getelementptr i8, ptr %p, i64 24
  %before = getelementptr i8, ptr %p, i64 -8
  call void asm sideeffect "inc.q $0", "*m"(ptr elementtype(i64) %p)
  call void asm sideeffect "inc.q $0", "*m"(ptr elementtype(i64) %after)
  call void asm sideeffect "inc.q $0", "*m"(ptr elementtype(i64) %before)
  ret void
}

define i64 @frame_slot(i64 %x) {
; CHECK-LABEL: frame_slot:
; CHECK: inc.q [sp{{( [+] [0-9]+)?}}]
  %slot = alloca i64
  store i64 %x, ptr %slot
  call void asm sideeffect "inc.q $0", "*m"(ptr elementtype(i64) %slot)
  %y = load i64, ptr %slot
  ret i64 %y
}

define i64 @frame_slot_with_dynamic_stack(i64 %x, i64 %n) {
; CHECK-LABEL: frame_slot_with_dynamic_stack:
; CHECK: inc.q [r15{{( [+-] [0-9]+)?}}]
  %slot = alloca i64
  %area = alloca i8, i64 %n
  store i64 %x, ptr %slot
  call void asm sideeffect "inc.q $0", "*m"(ptr elementtype(i64) %slot)
  call void asm sideeffect "", "r"(ptr %area)
  %y = load i64, ptr %slot
  ret i64 %y
}

; A 64-bit constant keeps its upper half.
define i64 @wide_constant() {
; CHECK-LABEL: wide_constant:
; CHECK: mov.q 8590262273, r0
; CHECK: cpuid r0
  %y = call i64 asm "cpuid $0", "=r,0"(i64 8590262273)
  ret i64 %y
}

; So does a result that the function uses in 64 bits.
define i64 @wide_result(i64 %x) {
; CHECK-LABEL: wide_result:
; CHECK: cpuid r0
; CHECK-NOT: .l
; CHECK: ret
  %y = call i64 asm "cpuid $0", "=r,0"(i64 %x)
  %z = lshr i64 %y, 3
  ret i64 %z
}
