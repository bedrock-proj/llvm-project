; RUN: llc -mtriple=bedrock -O0 < %s | FileCheck %s --check-prefix=O0
; RUN: llc -mtriple=bedrock -O2 -verify-machineinstrs < %s | FileCheck %s --check-prefix=O2

declare void @use(ptr)
declare i32 @narrow(i32 signext)
declare i64 @take(i64)

; A spill stores eight bytes, so its slot has eight bytes for an i32 too.
define i32 @spill(i32 %a, i32 %b) {
; O0-LABEL: spill:
; O0-DAG: mov.q {{r[0-9]+}}, [sp + [[#A:]]]
; O0-DAG: mov.q {{r[0-9]+}}, [sp + [[#A-8]]]
; O0: call narrow
  %r = call i32 @narrow(i32 signext %a)
  %s = add i32 %r, %b
  %t = add i32 %s, %a
  ret i32 %t
}

; r8, r9 and r10 are saved, and the slot of r10 joins the padding in a pair.
; The local object moves down, and the incoming stack argument stays.
define i64 @incoming(i64 %a, i64 %b, i64 %c, i64 %d, i64 %e, i64 %f, i64 %g,
                     i64 %h, i64 %stack) {
; O2-LABEL: incoming:
; O2: pushp 4
; O2-NEXT: pushp 5
; O2-NEXT: sub.q 8, sp
; O2-DAG: mov.q r0, [sp]
; O2-DAG: mov.q [sp + 56], {{r[0-9]+}}
  %p = alloca i64
  store i64 %a, ptr %p
  call void @use(ptr %p)
  %x = call i64 @take(i64 %b)
  %y = call i64 @take(i64 %c)
  %s = add i64 %x, %y
  %t = add i64 %s, %stack
  ret i64 %t
}

; SP is eight modulo sixteen in the body, so an object with an alignment of
; sixteen is at eight modulo sixteen from SP.
define i64 @aligned(i64 %a, i64 %b, i64 %c) {
; O2-LABEL: aligned:
; O2: mov.q r0, [sp + 8]
  %p = alloca [2 x i64], align 16
  store i64 %a, ptr %p
  call void @use(ptr %p)
  %x = call i64 @take(i64 %b)
  %y = call i64 @take(i64 %c)
  %s = add i64 %x, %y
  ret i64 %s
}

define i64 @select_widths(i32 %a, i32 %b, i64 %x, i64 %y) {
; O2-LABEL: select_widths:
; O2: cmp.l
; O2: ret
  %c = icmp slt i32 %a, %b
  %r = select i1 %c, i64 %x, i64 %y
  ret i64 %r
}
