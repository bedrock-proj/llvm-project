// REQUIRES: bedrock-registered-target
// RUN: %clang_cc1 -triple bedrock -std=c11 -emit-llvm -o - %s | FileCheck %s

struct AttributePacked {
  char tag;
  long value;
} __attribute__((packed));
_Static_assert(sizeof(struct AttributePacked) == 9, "");
_Static_assert(_Alignof(struct AttributePacked) == 1, "");

#pragma pack(push, 2)
struct PragmaPacked {
  char tag;
  long value;
};
#pragma pack(pop)
_Static_assert(sizeof(struct PragmaPacked) == 10, "");
_Static_assert(_Alignof(struct PragmaPacked) == 2, "");

struct FieldPacked {
  char tag;
  long value __attribute__((packed));
  long natural;
};
_Static_assert(__builtin_offsetof(struct FieldPacked, value) == 1, "");
_Static_assert(__builtin_offsetof(struct FieldPacked, natural) == 16, "");

struct AlignasInPacked {
  char tag;
  _Alignas(8) long value;
  char last;
} __attribute__((packed));
_Static_assert(__builtin_offsetof(struct AlignasInPacked, value) == 8, "");
_Static_assert(sizeof(struct AlignasInPacked) == 24, "");

// The unit of a bit-field has the size of the declared type.
struct PackedBitField {
  char tag;
  int narrow : 3;
  long value;
} __attribute__((packed));
_Static_assert(__builtin_offsetof(struct PackedBitField, value) == 5, "");

struct PackedZeroWidth {
  char tag;
  int : 0;
  char next;
} __attribute__((packed));
_Static_assert(__builtin_offsetof(struct PackedZeroWidth, next) == 4, "");

// CHECK: @packed_array = external global [4 x %struct.AttributePacked], align 1
extern struct AttributePacked packed_array[4];

// Packed aggregates pass and return as other aggregates of their size do.
// CHECK: define{{.*}} i64 @read_packed(ptr noundef byval(%struct.AttributePacked) align 16
long read_packed(struct AttributePacked value) {
  return value.value + packed_array[1].value;
}

// CHECK: define{{.*}} [2 x i64] @return_packed(
struct PragmaPacked return_packed(struct PragmaPacked value) { return value; }

// CHECK: declare{{.*}} @consume(ptr
void consume(struct FieldPacked, struct AlignasInPacked, struct PackedBitField,
             struct PackedZeroWidth);
void call_consume(void) {
  consume((struct FieldPacked){0}, (struct AlignasInPacked){0},
          (struct PackedBitField){0}, (struct PackedZeroWidth){0});
}
