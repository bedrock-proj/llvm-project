// REQUIRES: bedrock-registered-target
// RUN: not %clang_cc1 -triple bedrock -std=c11 -ferror-limit 0 -emit-llvm -o /dev/null %s 2>&1 | FileCheck %s
// RUN: not %clang_cc1 -triple bedrock -std=c11 -DTEST_CALL -emit-llvm -o /dev/null %s 2>&1 | FileCheck %s --check-prefix=CALL

#pragma pack(push, 1)
struct AlignasAbovePack {
  char tag;
  _Alignas(8) long value;
};
#pragma pack(pop)

// CHECK: error: Bedrock C ABI does not permit aggregate type with an _Alignas above its #pragma pack 'struct AlignasAbovePack' across an external ABI boundary

struct Empty {};

// CHECK: error: Bedrock C ABI does not permit empty or zero-length aggregate type 'struct Empty' across an external ABI boundary

struct ZeroLength {
  unsigned char bytes[0];
};

// CHECK: error: Bedrock C ABI does not permit empty or zero-length aggregate type 'struct ZeroLength' across an external ABI boundary

struct OverAligned {
  long value;
} __attribute__((aligned(32)));

// CHECK: error: Bedrock C ABI does not permit over-aligned aggregate type 'struct OverAligned' across an external ABI boundary

struct NarrowBitField {
  unsigned char value : 3;
};

// CHECK: error: Bedrock C ABI does not permit aggregate type with a non-baseline bit-field base type 'struct NarrowBitField' across an external ABI boundary

enum WideEnum { WideEnumValue = 0xffffffffu };

// CHECK: error: Bedrock C ABI does not permit enum type with a non-int representation 'enum WideEnum' across an external ABI boundary

struct WideEnumMember {
  enum WideEnum value;
};

// CHECK: error: Bedrock C ABI does not permit type containing an enum with a non-int representation 'struct WideEnumMember' across an external ABI boundary
typedef int IntVector __attribute__((vector_size(16)));

struct VectorMember {
  IntVector value;
};

// CHECK: error: Bedrock C ABI does not permit bit-precise integer type without an extension ABI '_BitInt(17)' across an external ABI boundary
// CHECK: error: Bedrock C ABI does not permit fixed-length vector type without an extension ABI 'IntVector' across an external ABI boundary
// CHECK: error: Bedrock C ABI does not permit fixed-length vector type without an extension ABI 'struct VectorMember' across an external ABI boundary
#ifndef TEST_CALL
void exported_nonbaseline_aggregates(struct AlignasAbovePack above_pack,
                                     struct Empty empty,
                                     struct ZeroLength zero_length,
                                     struct OverAligned over_aligned,
                                     struct NarrowBitField narrow_bit_field,
                                     enum WideEnum wide_enum,
                                     struct WideEnumMember wide_member,
                                     _BitInt(17) bit_int,
                                     IntVector vector,
                                     struct VectorMember vector_member) {}
#endif

// The aggregate remains usable within one translation unit when it does not
// cross an external ABI boundary.
static struct AlignasAbovePack
internal_packed(struct AlignasAbovePack value) {
  return value;
}

#ifdef TEST_CALL
extern void consume_above_pack(struct AlignasAbovePack);
extern void consume_wide_enum(enum WideEnum);
extern void consume_bit_int(_BitInt(17));
extern void consume_vector(IntVector);

// CALL: error: Bedrock C ABI does not permit aggregate type with an _Alignas above its #pragma pack 'struct AlignasAbovePack' across an external ABI boundary
// CALL: error: Bedrock C ABI does not permit enum type with a non-int representation 'enum WideEnum' across an external ABI boundary
// CALL: error: Bedrock C ABI does not permit bit-precise integer type without an extension ABI '_BitInt(17)' across an external ABI boundary
// CALL: error: Bedrock C ABI does not permit fixed-length vector type without an extension ABI '{{.*}}int' across an external ABI boundary
void call_external_boundary(void) {
  struct AlignasAbovePack value = {0};
  consume_above_pack(value);
  consume_wide_enum(WideEnumValue);
  consume_bit_int(0);
  consume_vector((IntVector){0});
}
#endif

struct ValidBoundaries {
  unsigned int first : 3;
  unsigned int : 0;
  long values[];
};

// Zero-width bit-fields and correctly aligned flexible arrays are baseline
// aggregate features and must not trigger the layout diagnostic.
void exported_valid_boundaries(struct ValidBoundaries *value) {
  struct AlignasAbovePack local = {0};
  enum WideEnum internal_wide = WideEnumValue;
  struct WideEnumMember internal_member = {internal_wide};
  _BitInt(17) internal_bit_int = 0;
  IntVector internal_vector = {0};
  (void)value;
  (void)internal_packed(local);
  (void)internal_member;
  (void)internal_bit_int;
  (void)internal_vector;
}
