; RUN: llc -mtriple=bedrock -O2 -verify-machineinstrs < %s | FileCheck %s

; The spec has no form for ILLEGAL, BKPT and RDPMC yet, so the generic
; expansions stand in for them.

declare void @llvm.trap()
declare void @llvm.debugtrap()
declare i64 @llvm.readcyclecounter()
declare i64 @llvm.readsteadycounter()

define void @trap() {
; CHECK-LABEL: trap:
; CHECK: call abort
  call void @llvm.trap()
  unreachable
}

define void @debugtrap() {
; CHECK-LABEL: debugtrap:
; CHECK: call abort
; CHECK: ret
  call void @llvm.debugtrap()
  ret void
}

define i64 @cycle_counter() {
; CHECK-LABEL: cycle_counter:
; CHECK: clr.q r0
; CHECK-NEXT: ret
  %value = call i64 @llvm.readcyclecounter()
  ret i64 %value
}

define i64 @steady_counter() {
; CHECK-LABEL: steady_counter:
; CHECK: rdtime r0
; CHECK-NEXT: ret
  %value = call i64 @llvm.readsteadycounter()
  ret i64 %value
}
