; RUN: llc -mtriple=bedrock < %s | FileCheck %s
; RUN: llc -mtriple=bedrock -mattr=+vector < %s | FileCheck %s
; RUN: llc -mtriple=bedrock -filetype=obj < %s | llvm-objdump -d - | FileCheck %s --check-prefix=DIS

declare i64 @llvm.bedrock.read.status()
declare i64 @llvm.bedrock.clmul.u8(i64, i64)
declare i64 @llvm.bedrock.clmul.u16(i64, i64)
declare i64 @llvm.bedrock.clmul.u32(i64, i64)
declare i64 @llvm.bedrock.clmul.u64(i64, i64)

; CHECK-LABEL: integer:
; CHECK-DAG: clmul.b
; CHECK-DAG: clmul.w
; CHECK-DAG: clmul.l
; CHECK-DAG: clmul.q
; DIS-DAG: clmul.b
; DIS-DAG: clmul.w
; DIS-DAG: clmul.l
; DIS-DAG: clmul.q
define i64 @integer(i64 %a, i64 %b) {
  %b8 = call i64 @llvm.bedrock.clmul.u8(i64 %a, i64 %b)
  %b16 = call i64 @llvm.bedrock.clmul.u16(i64 %a, i64 %b)
  %b32 = call i64 @llvm.bedrock.clmul.u32(i64 %a, i64 %b)
  %b64 = call i64 @llvm.bedrock.clmul.u64(i64 %a, i64 %b)
  %x = xor i64 %b8, %b16
  %y = xor i64 %b32, %b64
  %z = xor i64 %x, %y
  ret i64 %z
}

; CHECK-LABEL: read_status:
; CHECK: rdstatus
; DIS: rdstatus
define i64 @read_status() {
  %status = call i64 @llvm.bedrock.read.status()
  ret i64 %status
}
