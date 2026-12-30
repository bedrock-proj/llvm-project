; REQUIRES: bedrock-registered-target
; RUN: llc -mtriple=bedrock -filetype=obj < %s | llvm-readobj -r - | FileCheck %s

;; DW_OP_form_tls_address takes the offset of the variable in the TLS segment
;; of its object.

; CHECK:      .rela.debug_info {
; CHECK:        R_BEDROCK_TLS_MODULE_OFFSET64 t 0x0

@t = thread_local global i32 1, align 4, !dbg !0

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!5, !6}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "t", scope: !2, file: !3, line: 1, type: !7, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, emissionKind: FullDebug, globals: !4)
!3 = !DIFile(filename: "t.c", directory: "/")
!4 = !{!0}
!5 = !{i32 7, !"Dwarf Version", i32 5}
!6 = !{i32 2, !"Debug Info Version", i32 3}
!7 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
