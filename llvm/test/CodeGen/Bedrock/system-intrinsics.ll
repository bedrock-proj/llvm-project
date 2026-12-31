; RUN: llc -mtriple=bedrock < %s | FileCheck %s
; RUN: llc -mtriple=bedrock -mattr=+vector < %s | FileCheck %s
; RUN: llc -mtriple=bedrock -filetype=obj < %s | llvm-objdump -d - | FileCheck %s --check-prefix=DIS

declare void @llvm.bedrock.write.status(i64)
declare i64 @llvm.bedrock.read.control.register(i32 immarg)
declare void @llvm.bedrock.write.control.register(i32 immarg, i64)
declare i64 @llvm.bedrock.read.segment.register(i32 immarg)
declare i64 @llvm.bedrock.read.code.segment()
declare void @llvm.bedrock.write.segment.register(i32 immarg, i64)

; CHECK-LABEL: sysreg:
; CHECK: wrstatus
; CHECK: rdcr 4660
; CHECK: wrcr {{.*}}, 22136
; CHECK: rdseg ds
; CHECK: rdseg cs
; CHECK: wrseg {{.*}}, gs3
; DIS: wrstatus
; DIS: rdcr 4660
; DIS: wrcr {{.*}}, 22136
; DIS: rdseg ds
; DIS: rdseg cs
; DIS: wrseg {{.*}}, gs3
define i64 @sysreg(i64 %value) {
  call void @llvm.bedrock.write.status(i64 %value)
  %cr = call i64 @llvm.bedrock.read.control.register(i32 4660)
  call void @llvm.bedrock.write.control.register(i32 22136, i64 %value)
  %segment = call i64 @llvm.bedrock.read.segment.register(i32 0)
  %code_segment = call i64 @llvm.bedrock.read.code.segment()
  call void @llvm.bedrock.write.segment.register(i32 6, i64 %value)
  %sum = add i64 %cr, %segment
  %result = add i64 %sum, %code_segment
  ret i64 %result
}
