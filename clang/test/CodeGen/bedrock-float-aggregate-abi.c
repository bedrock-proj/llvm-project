// REQUIRES: bedrock-registered-target
// RUN: %clang_cc1 -triple bedrock -std=c11 -O1 -emit-llvm -o - %s | FileCheck %s --check-prefix=IR
// RUN: %clang_cc1 -triple bedrock -std=c11 -O1 -S -o - %s | FileCheck %s --check-prefix=ASM

// A structure of one to four values of one floating-point format passes and
// returns in floating-point registers.
struct f2 { float x, y; };
struct d3 { double x; struct { double v[2]; } rest; };
struct d4 { double v[4]; };
struct cf { float _Complex c; float z; };
struct f5 { float v[5]; };
struct mixed { float x; double y; };
struct with_int { float x; int y; };
struct with_union { union { float f; } u; float y; };
struct padded { float x; _Alignas(16) float y; };

// IR-LABEL: define{{.*}} [2 x float] @add_f2([2 x float] %a.coerce, [2 x float] %b.coerce)
// ASM-LABEL: add_f2:
// ASM: fadd.s f2, f0
// ASM-NEXT: fadd.s f3, f1
// ASM-NEXT: ret
struct f2 add_f2(struct f2 a, struct f2 b) {
  return (struct f2){a.x + b.x, a.y + b.y};
}

// IR-LABEL: define{{.*}} [3 x double] @return_d3([3 x double] returned %a.coerce)
struct d3 return_d3(struct d3 a) { return a; }

// The result takes F0 through F3.
// IR-LABEL: define{{.*}} [4 x double] @second_d4([4 x double] %a.coerce, [4 x double] returned %b.coerce)
// ASM-LABEL: second_d4:
// ASM-DAG: fmov.d f4, f0
// ASM-DAG: fmov.d f5, f1
// ASM-DAG: fmov.d f6, f2
// ASM-DAG: fmov.d f7, f3
// ASM: ret
struct d4 second_d4(struct d4 a, struct d4 b) { return b; }

// IR-LABEL: define{{.*}} [3 x float] @return_cf([3 x float] returned %a.coerce)
struct cf return_cf(struct cf a) { return a; }

// These structures pass by address.
// IR-LABEL: define{{.*}} void @return_f5(ptr {{.*}}sret(%struct.f5) {{.*}}, ptr {{.*}}byval(%struct.f5)
struct f5 return_f5(struct f5 a) { return a; }
// IR-LABEL: define{{.*}} [2 x i64] @return_mixed(ptr {{.*}}byval(%struct.mixed)
struct mixed return_mixed(struct mixed a) { return a; }
// IR-LABEL: define{{.*}} i64 @return_with_int(ptr {{.*}}byval(%struct.with_int)
struct with_int return_with_int(struct with_int a) { return a; }
// IR-LABEL: define{{.*}} i64 @return_with_union(ptr {{.*}}byval(%struct.with_union)
struct with_union return_with_union(struct with_union a) { return a; }
// IR-LABEL: define{{.*}} void @return_padded(ptr {{.*}}sret(%struct.padded) {{.*}}, ptr {{.*}}byval(%struct.padded)
struct padded return_padded(struct padded a) { return a; }

// With only F7 left, the structure passes by address in R0. F7 stays unused,
// and the float goes on the stack.
// IR-LABEL: define{{.*}} float @exhausted([4 x double] %a.coerce, [3 x double] %b.coerce, [1 x float] %0, ptr {{.*}}byval(%struct.f2) {{.*}}%c, float noundef %tail)
// ASM-LABEL: exhausted:
// ASM-DAG: [r0 + 4]
// ASM-DAG: [sp + 16]
// ASM: ret
float exhausted(struct d4 a, struct d3 b, struct f2 c, float tail) {
  return c.y + tail;
}

void variadic(struct f2 named, ...);

// An unnamed structure passes by address in a stack slot.
// IR-LABEL: define{{.*}} void @call_variadic(
// IR: call void ([2 x float], ...) @variadic([2 x float] %{{.*}}, ptr {{.*}}byval(%struct.f2)
void call_variadic(struct f2 a) { variadic(a, a); }
