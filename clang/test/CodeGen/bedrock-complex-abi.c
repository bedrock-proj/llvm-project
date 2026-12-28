// REQUIRES: bedrock-registered-target
// RUN: %clang_cc1 -triple bedrock -std=c11 -O1 -emit-llvm -o - %s | FileCheck %s --check-prefix=IR
// RUN: %clang_cc1 -triple bedrock -std=c11 -O1 -S -o - %s | FileCheck %s --check-prefix=ASM

// IR-LABEL: define{{.*}} { float, float } @return_complex_f32(
// IR-SAME: { float, float } inreg noundef returned %value.coerce)
float _Complex return_complex_f32(float _Complex value) { return value; }

// IR-LABEL: define{{.*}} { double, double } @return_complex_f64(
// IR-SAME: { double, double } inreg noundef returned %value.coerce)
double _Complex return_complex_f64(double _Complex value) { return value; }

// Bedrock long double has the binary64 representation and therefore uses the
// same carrier as double complex.
// IR-LABEL: define{{.*}} { double, double } @return_complex_long_double(
// IR-SAME: { double, double } inreg noundef returned %value.coerce)
long double _Complex
return_complex_long_double(long double _Complex value) {
  return value;
}

// The two parts take the next two floating-point registers and do not impose
// even alignment: lead uses F0, small uses F1:F2, and wide uses F3:F4. The
// returned wide value moves to F0:F1.
// IR-LABEL: define{{.*}} { double, double } @mixed_complex_pairs(
// IR-SAME: float noundef %lead,
// IR-SAME: { float, float } inreg noundef %small.coerce,
// IR-SAME: { double, double } inreg noundef returned %wide.coerce)
// ASM-LABEL: mixed_complex_pairs:
// ASM: fmov.d f4, f1
// ASM: fmov.d f3, f0
// ASM: ret
double _Complex mixed_complex_pairs(float lead, float _Complex small,
                                    double _Complex wide) {
  return wide;
}

// With only F7 left, the complete pair uses [SP+16] and exhausts the
// floating-point class. The following float therefore uses [SP+32].
// ASM-LABEL: complex_pair_exhaustion:
// ASM: fmov.d [sp + 16], f0
// ASM: ret
double complex_pair_exhaustion(double f0, double f1, double f2, double f3,
                               double f4, double f5, double f6,
                               double _Complex pair, float tail) {
  return __real__ pair;
}

// ASM-LABEL: complex_pair_exhausted_tail:
// ASM: fmov.s [sp + 32], f0
// ASM: ret
float complex_pair_exhausted_tail(double f0, double f1, double f2, double f3,
                                  double f4, double f5, double f6,
                                  double _Complex pair, float tail) {
  return tail;
}

extern void consume_variadic(int tag, ...);

// An unnamed double complex value occupies one 16-byte slot, not two slots.
// ASM-LABEL: pass_variadic_complex:
// ASM: sub.q 24, sp
// ASM: fmov.d f1, [sp + 16]
// ASM: fmov.d f0, [sp + 8]
// ASM: call consume_variadic
// ASM: add.q 24, sp
void pass_variadic_complex(double _Complex value) {
  consume_variadic(0, value);
}

// ASM-LABEL: read_variadic_complex:
// ASM: fmov.d [sp + {{[0-9]+}}], f0
// ASM-NOT: [r
// ASM: ret
double read_variadic_complex(int tag, ...) {
  __builtin_va_list ap;
  __builtin_va_start(ap, tag);
  double _Complex value = __builtin_va_arg(ap, double _Complex);
  __builtin_va_end(ap);
  return __real__ value;
}
