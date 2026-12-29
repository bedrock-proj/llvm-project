; REQUIRES: bedrock-registered-target
; RUN: llc -mtriple=bedrock -verify-machineinstrs < %s | FileCheck %s
; RUN: llc -mtriple=bedrock -verify-machineinstrs -enable-machine-outliner=never < %s \
; RUN:   | FileCheck %s --check-prefix=NEVER

; NEVER-NOT: OUTLINED

declare void @use(i64, i64, i64)
declare void @take(ptr)
@g = external global [64 x i64]
@h = external global [64 x i64]
@v = external global i64

; The call at the end of a sequence becomes a jump in the outlined function, and
; the callee returns to the place that the sequence was in.
define void @thunk1(i64 %x) minsize nounwind {
; CHECK-LABEL: thunk1:
; CHECK: call [[THUNK:OUTLINED_FUNCTION_[0-9]+]]
  call void @use(i64 1111111, i64 2222222, i64 3333333)
  store volatile i64 1, ptr @v
  ret void
}
define void @thunk2(i64 %x) minsize nounwind {
; CHECK-LABEL: thunk2:
; CHECK: call [[THUNK]]
  call void @use(i64 1111111, i64 2222222, i64 3333333)
  store volatile i64 2, ptr @v
  ret void
}
define void @thunk3(i64 %x) minsize nounwind {
; CHECK-LABEL: thunk3:
; CHECK: call [[THUNK]]
  call void @use(i64 1111111, i64 2222222, i64 3333333)
  store volatile i64 3, ptr @v
  ret void
}

; A function that is not for the least size keeps its instructions.
define void @fast(i64 %x) nounwind {
; CHECK-LABEL: fast:
; CHECK-NOT: OUTLINED
; CHECK: call use
; CHECK: ret
  call void @use(i64 1111111, i64 2222222, i64 3333333)
  store volatile i64 1, ptr @v
  ret void
}

; A sequence that returns is jumped to, so it can restore registers.
define i64 @tail1(ptr %p, i64 %x) minsize nounwind {
; CHECK-LABEL: tail1:
; CHECK: jmp [[TAIL:OUTLINED_FUNCTION_[0-9]+]]
  call void @take(ptr %p)
  %a = load i64, ptr %p
  %b = mul i64 %a, 1234567
  %c = xor i64 %b, 7654321
  ret i64 %c
}
define i64 @tail2(ptr %p, i64 %x) minsize nounwind {
; CHECK-LABEL: tail2:
; CHECK: jmp [[TAIL]]
  store i64 %x, ptr %p
  call void @take(ptr %p)
  %a = load i64, ptr %p
  %b = mul i64 %a, 1234567
  %c = xor i64 %b, 7654321
  ret i64 %c
}

; The unwinder needs the frame of each function, and the outlined function has
; its own. The pops stay with their frame information.
define i64 @unwind1(ptr %p, i64 %x) minsize uwtable {
; CHECK-LABEL: unwind1:
; CHECK: call [[UNWIND:OUTLINED_FUNCTION_[0-9]+]]
; CHECK: .cfi_def_cfa_offset
; CHECK: ret
  %a = load i64, ptr %p
  %b = mul i64 %a, 2234567
  %c = xor i64 %b, 8654321
  store i64 %c, ptr %p
  call void @take(ptr %p)
  ret i64 %c
}
define i64 @unwind2(ptr %p, i64 %x) minsize uwtable {
; CHECK-LABEL: unwind2:
; CHECK: call [[UNWIND]]
; CHECK: ret
  %a = load i64, ptr %p
  %b = mul i64 %a, 2234567
  %c = xor i64 %b, 8654321
  store i64 %c, ptr %p
  call void @take(ptr %p)
  store volatile i64 1, ptr @v
  ret i64 %c
}

; This one is in a section that its code has to stay in.
define i64 @section(ptr %p, i64 %x) minsize nounwind section ".init.text" {
; CHECK-LABEL: section:
; CHECK-NOT: OUTLINED
; CHECK: ret
  store i64 %x, ptr %p
  call void @take(ptr %p)
  %a = load i64, ptr %p
  %b = mul i64 %a, 1234567
  %c = xor i64 %b, 7654321
  ret i64 %c
}

; SP is 8 bytes lower in a function that is called.
declare void @many(i64, i64, i64, i64, i64, i64, i64, i64, i64, i64)
define void @stack1(i64 %x) minsize nounwind {
; CHECK-LABEL: stack1:
; CHECK: call [[STACK:OUTLINED_FUNCTION_[0-9]+]]
  call void @many(i64 %x, i64 1, i64 2, i64 3, i64 4, i64 5, i64 6, i64 7, i64 888888, i64 999999)
  store volatile i64 1, ptr @v
  ret void
}
define void @stack2(i64 %x) minsize nounwind {
; CHECK-LABEL: stack2:
; CHECK: call [[STACK]]
  call void @many(i64 %x, i64 1, i64 2, i64 3, i64 4, i64 5, i64 6, i64 7, i64 888888, i64 999999)
  store volatile i64 2, ptr @v
  ret void
}

; CHECK: {{^}}[[THUNK]]:
; CHECK: mov 1111111, r0
; CHECK-NEXT: jmp use

; The arguments are at [sp + 24] and [sp + 8] before the call.
; CHECK: {{^}}[[STACK]]:
; CHECK: mov.q 999999, [sp + 32]
; CHECK-NEXT: mov.q 888888, [sp + 16]
; CHECK: jmp many

; CHECK: {{^}}[[UNWIND]]:
; CHECK: .cfi_def_cfa sp, 8
; CHECK-NEXT: .cfi_offset pc, -8
; CHECK: jmp take
; CHECK-NEXT: {{^}}.Lfunc_end

; CHECK: {{^}}[[TAIL]]:
; CHECK: call take
; CHECK: pop r8
; CHECK-NEXT: ret
