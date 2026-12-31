// REQUIRES: bedrock-registered-target
// RUN: %clang --target=bedrock-unknown-elf -mvector -mvectorfp -g -O0 -c -o %t %s
// RUN: llvm-dwarfdump --verify %t
// RUN: llvm-dwarfdump --debug-info %t | FileCheck %s

// The number of elements comes from VSTATUS, whose number is 176.

// CHECK: DW_AT_location (DW_OP_{{.*}}DW_OP_bregx 0xb0 +0, DW_OP_{{(constu 0x7|lit7)}}, DW_OP_and, DW_OP_shl, DW_OP_{{plus|minus}}
// CHECK: DW_TAG_array_type
// CHECK: DW_AT_GNU_vector (true)
// CHECK: DW_AT_type ({{.*}} "int")
// CHECK: DW_TAG_subrange_type
// CHECK: DW_AT_upper_bound (DW_OP_lit4, DW_OP_bregx 0xb0 +0, DW_OP_lit7, DW_OP_and, DW_OP_shl, DW_OP_lit1, DW_OP_minus)
// CHECK: DW_TAG_base_type
// CHECK: DW_AT_name ("__bedrock_predicate_bit")
int f(__bedrock_vint32_t a, __bedrock_vfloat16x3_t t,
      __bedrock_predicate_t p) {
  __bedrock_vint32_t b = a;
  __bedrock_predicate_t q = p;
  return 1;
}
