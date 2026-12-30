; RUN: llc -mtriple=bedrock -mattr=+vector,+vectorfp -verify-machineinstrs < %s | FileCheck %s

; CHECK-LABEL: small:
; CHECK:         mov 100, r0
; CHECK-NEXT:    vdup.q r0, v0
define <vscale x 2 x i64> @small() {
  ret <vscale x 2 x i64> splat (i64 100)
}

; CHECK-LABEL: negative:
; CHECK:         mov -1, r0
; CHECK-NEXT:    vdup.q r0, v0
define <vscale x 2 x i64> @negative() {
  ret <vscale x 2 x i64> splat (i64 -1)
}

; CHECK-LABEL: whole:
; CHECK:         vdup.q 81985529216486895, v0
define <vscale x 2 x i64> @whole() {
  ret <vscale x 2 x i64> splat (i64 81985529216486895)
}

; CHECK-LABEL: half:
; CHECK:         fmov.d 0x1p-1, f0
; CHECK-NEXT:    vfdup.d f0, v0
define <vscale x 2 x double> @half() {
  ret <vscale x 2 x double> splat (double 0.5)
}

; CHECK-LABEL: tenth:
; CHECK:         vdup.q 4591870180066957722, v0
define <vscale x 2 x double> @tenth() {
  ret <vscale x 2 x double> splat (double 0.1)
}
