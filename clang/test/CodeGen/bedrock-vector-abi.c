// REQUIRES: bedrock-registered-target
// RUN: %clang_cc1 -triple bedrock-unknown-elf -target-feature +vector -target-feature +vectorfp -O1 -emit-llvm -o - %s | FileCheck %s

// A tuple is one argument, so that its registers follow each other.

// CHECK: define{{.*}} <vscale x 4 x i32> @vector(<vscale x 16 x i1> %p, <vscale x 4 x i32> {{.*}}%v)
__bedrock_vint32_t vector(__bedrock_predicate_t p, __bedrock_vint32_t v) { return v; }

// CHECK: define{{.*}} { <vscale x 8 x half>, <vscale x 8 x half>, <vscale x 8 x half> } @tuple({ <vscale x 8 x half>, <vscale x 8 x half>, <vscale x 8 x half> } {{.*}}%t.coerce)
// CHECK: ret { <vscale x 8 x half>, <vscale x 8 x half>, <vscale x 8 x half> } %t.coerce
__bedrock_vfloat16x3_t tuple(__bedrock_vfloat16x3_t t) { return t; }

// CHECK: define{{.*}} half @half_value(half {{.*}}%x)
_Float16 half_value(_Float16 x) { return x; }

struct halves { _Float16 a, b, c; };
// CHECK: define{{.*}} [3 x half] @half_structure([3 x half] {{.*}}%s.coerce)
struct halves half_structure(struct halves s) { return s; }

// The slot of a scalable value has its address.
// CHECK-LABEL: @unnamed(
// CHECK: [[P:%.*]] = load ptr, ptr %argp.cur
// CHECK: load <vscale x 2 x double>, ptr [[P]], align 16
__bedrock_vfloat64_t unnamed(int n, ...) {
  __builtin_va_list ap;
  __builtin_va_start(ap, n);
  __bedrock_vfloat64_t v = __builtin_va_arg(ap, __bedrock_vfloat64_t);
  __builtin_va_end(ap);
  return v;
}
