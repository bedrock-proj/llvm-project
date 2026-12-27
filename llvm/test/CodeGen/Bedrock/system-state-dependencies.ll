; RUN: llc -mtriple=bedrock -stop-after=finalize-isel < %s | FileCheck %s

declare i64 @llvm.bedrock.read.status()
declare void @llvm.bedrock.write.status(i64)
declare i64 @llvm.bedrock.read.segment.register(i32 immarg)
declare i64 @llvm.bedrock.read.code.segment()
declare void @llvm.bedrock.write.segment.register(i32 immarg, i64)
declare void @callee()

; CHECK-LABEL: name: status_state
; CHECK: %{{[0-9]+}}:gpr64 = RDSTATUS_reg
; CHECK: WRSTATUS_reg {{(killed )?}}%{{[0-9]+}}
define void @status_state() {
  %status = call i64 @llvm.bedrock.read.status()
  call void @llvm.bedrock.write.status(i64 %status)
  ret void
}

; CHECK-LABEL: name: call_status_state
; CHECK: CALL_rel_I16 @callee, csr_bedrock
; CHECK: RDSTATUS_reg
define i64 @call_status_state() {
  call void @callee()
  %status = call i64 @llvm.bedrock.read.status()
  ret i64 %status
}

; CHECK-LABEL: name: read_segment_state
; CHECK: RDSEG_selector 0
; CHECK: RDSEG_selector 1
; CHECK: RDSEG_selector 2
; CHECK: RDSEG_selector 3
; CHECK: RDSEG_selector 4
; CHECK: RDSEG_selector 5
; CHECK: RDSEG_selector 6
; CHECK: RDSEG_selector 7
; CHECK: RDSEG_cs
define void @read_segment_state() {
  %ds = call i64 @llvm.bedrock.read.segment.register(i32 0)
  %ss = call i64 @llvm.bedrock.read.segment.register(i32 1)
  %xs = call i64 @llvm.bedrock.read.segment.register(i32 2)
  %gs0 = call i64 @llvm.bedrock.read.segment.register(i32 3)
  %gs1 = call i64 @llvm.bedrock.read.segment.register(i32 4)
  %gs2 = call i64 @llvm.bedrock.read.segment.register(i32 5)
  %gs3 = call i64 @llvm.bedrock.read.segment.register(i32 6)
  %gs4 = call i64 @llvm.bedrock.read.segment.register(i32 7)
  %cs = call i64 @llvm.bedrock.read.code.segment()
  ret void
}

; CHECK-LABEL: name: write_segment_state
; CHECK: WRSEG_selector 0, %{{[0-9]+}}
; CHECK: WRSEG_selector 1, %{{[0-9]+}}
; CHECK: WRSEG_selector 2, %{{[0-9]+}}
; CHECK: WRSEG_selector 3, %{{[0-9]+}}
; CHECK: WRSEG_selector 4, %{{[0-9]+}}
; CHECK: WRSEG_selector 5, %{{[0-9]+}}
; CHECK: WRSEG_selector 6, %{{[0-9]+}}
; CHECK: WRSEG_selector 7, %{{[0-9]+}}
define void @write_segment_state(i64 %value) {
  call void @llvm.bedrock.write.segment.register(i32 0, i64 %value)
  call void @llvm.bedrock.write.segment.register(i32 1, i64 %value)
  call void @llvm.bedrock.write.segment.register(i32 2, i64 %value)
  call void @llvm.bedrock.write.segment.register(i32 3, i64 %value)
  call void @llvm.bedrock.write.segment.register(i32 4, i64 %value)
  call void @llvm.bedrock.write.segment.register(i32 5, i64 %value)
  call void @llvm.bedrock.write.segment.register(i32 6, i64 %value)
  call void @llvm.bedrock.write.segment.register(i32 7, i64 %value)
  ret void
}
