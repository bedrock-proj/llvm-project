//===- IntrinsicsBedrock.td - Bedrock intrinsics -------------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

// The intrinsic of the clang builtin of the same name. An intrinsic without
// memory properties orders every memory access of the compiler.
class BedrockIntrinsic<list<LLVMType> results, list<LLVMType> arguments,
                       list<IntrinsicProperty> properties>
    : ClangBuiltin<!subst("int_bedrock_", "__builtin_bedrock_", NAME)>,
      Intrinsic<results, arguments, properties>;

let TargetPrefix = "bedrock" in {
  // CPUID gives the same result for a selector each time.
  def int_bedrock_cpuid :
      BedrockIntrinsic<[llvm_i64_ty], [llvm_i64_ty], [IntrNoMem]>;
  def int_bedrock_rdpmc :
      BedrockIntrinsic<[llvm_i64_ty], [llvm_i32_ty],
                       [IntrNoMem, IntrHasSideEffects, ImmArg<ArgIndex<0>>]>;
  def int_bedrock_trace :
      BedrockIntrinsic<[], [llvm_i32_ty],
                       [IntrNoMem, IntrHasSideEffects, ImmArg<ArgIndex<0>>]>;
  foreach Name = ["read_time", "read_status", "read_code_segment"] in
    def int_bedrock_#Name :
        BedrockIntrinsic<[llvm_i64_ty], [], [IntrNoMem, IntrHasSideEffects]>;
  foreach Name = ["relax", "yield"] in
    def int_bedrock_#Name :
        BedrockIntrinsic<[], [], [IntrNoMem, IntrHasSideEffects]>;
  foreach Name = ["breakpoint", "speculation_fence", "read_fence",
                  "write_fence", "address_fence", "invalidate_tlb",
                  "timer_cancel", "halt", "reset"] in
    def int_bedrock_#Name : BedrockIntrinsic<[], [], [IntrHasSideEffects]>;

  foreach Name = ["clmul_u8", "clmul_u16", "clmul_u32", "clmul_u64",
                  "clmulh_u64", "crc32_u8", "crc32_u16", "crc32_u32",
                  "crc32_u64", "crc32c_u8", "crc32c_u16", "crc32c_u32",
                  "crc32c_u64"] in
    def int_bedrock_#Name :
        BedrockIntrinsic<[llvm_i64_ty], [llvm_i64_ty, llvm_i64_ty],
                         [IntrNoMem]>;

  foreach Name = ["wait_u8", "wait_u16", "wait_u32", "wait_u64"] in
    def int_bedrock_#Name :
        BedrockIntrinsic<[], [llvm_ptr_ty, llvm_i64_ty], [IntrHasSideEffects]>;
  foreach Name = ["wake", "flush_dcache_block", "invalidate_dcache_block",
                  "invalidate_icache_block", "writeback_dcache_block",
                  "sync_cache_block"] in
    def int_bedrock_#Name :
        BedrockIntrinsic<[], [llvm_ptr_ty], [IntrHasSideEffects]>;

  def int_bedrock_read_fflags :
      BedrockIntrinsic<[llvm_i64_ty], [], [IntrNoMem, IntrHasSideEffects]>;
  def int_bedrock_write_fflags :
      BedrockIntrinsic<[], [llvm_i64_ty], [IntrNoMem, IntrHasSideEffects]>;
  // The vector length is the same in the whole program.
  def int_bedrock_read_vstatus :
      BedrockIntrinsic<[llvm_i64_ty], [], [IntrNoMem]>;
  foreach Type = [llvm_float_ty, llvm_double_ty] in {
    defvar Suffix = !if(!eq(Type, llvm_float_ty), "f32", "f64");
    def int_bedrock_fclass_#Suffix :
        BedrockIntrinsic<[llvm_i64_ty], [Type], [IntrNoMem]>;
    foreach Name = ["facosa", "fasina", "fatana", "fatanha", "fcosa", "fcosha",
                    "fetoxa", "fetoxm1a", "flog10a", "flog2a", "flogna", "flognp1a",
                    "fsina", "fsinha", "ftana", "ftanha", "ftentoxa", "ftwotoxa"] in
      def int_bedrock_#Name#_#Suffix :
          BedrockIntrinsic<[Type], [Type], [IntrNoMem]>;
    // The sine and the cosine.
    def int_bedrock_fsincosa_#Suffix :
        Intrinsic<[Type, Type], [Type], [IntrNoMem]>;
  }

  def int_bedrock_invalidate_asid :
      BedrockIntrinsic<[], [llvm_i32_ty],
                       [IntrHasSideEffects, ImmArg<ArgIndex<0>>]>;
  foreach Name = ["invalidate_page", "switch_page_table", "write_status"] in
    def int_bedrock_#Name :
        BedrockIntrinsic<[], [llvm_i64_ty], [IntrHasSideEffects]>;
  foreach Name = ["switch_page_table_asid", "timer_arm"] in
    def int_bedrock_#Name :
        BedrockIntrinsic<[], [llvm_i64_ty, llvm_i64_ty], [IntrHasSideEffects]>;
  // The value, and 1 when there is one and 0 when there is none.
  def int_bedrock_virtual_to_physical :
      Intrinsic<[llvm_i64_ty, llvm_i64_ty], [llvm_i64_ty],
                [IntrHasSideEffects]>;
  def int_bedrock_page_table_query :
      Intrinsic<[llvm_i64_ty, llvm_i64_ty], [llvm_i32_ty, llvm_i64_ty],
                [IntrHasSideEffects, ImmArg<ArgIndex<0>>]>;

  def int_bedrock_read_control_register :
      BedrockIntrinsic<[llvm_i64_ty], [llvm_i32_ty],
                       [IntrNoMem, IntrHasSideEffects, ImmArg<ArgIndex<0>>]>;
  def int_bedrock_write_control_register :
      BedrockIntrinsic<[], [llvm_i32_ty, llvm_i64_ty],
                       [IntrHasSideEffects, ImmArg<ArgIndex<0>>]>;
  def int_bedrock_read_segment_register :
      BedrockIntrinsic<[llvm_i64_ty], [llvm_i32_ty],
                       [IntrNoMem, IntrHasSideEffects, ImmArg<ArgIndex<0>>]>;
  def int_bedrock_write_segment_register :
      BedrockIntrinsic<[], [llvm_i32_ty, llvm_i64_ty],
                       [IntrHasSideEffects, ImmArg<ArgIndex<0>>]>;

  // PLOOP: the elements that remain, the offset and the predicate, after and
  // before it. It changes none of them when no element remains.
  def int_bedrock_ploop :
      Intrinsic<[llvm_i64_ty, llvm_i64_ty, llvm_anyvector_ty],
                [llvm_i64_ty, llvm_i64_ty, LLVMMatchType<0>], [IntrNoMem]>;

  // VGATHER and VSCATTER until no element is pending. The address of element I is
  // the base and I strides, or the base and index I, which is unsigned and
  // counts elements when it is scaled, and signed bytes when it is not.
  def int_bedrock_gather_stride :
      Intrinsic<[llvm_anyvector_ty],
                [llvm_ptr_ty, llvm_i64_ty,
                 LLVMScalarOrSameVectorWidth<0, llvm_i1_ty>, LLVMMatchType<0>],
                [IntrReadMem, IntrNoCallback, IntrWillReturn]>;
  def int_bedrock_gather_index :
      Intrinsic<[llvm_anyvector_ty],
                [llvm_ptr_ty, LLVMVectorOfBitcastsToInt<0>, llvm_i1_ty,
                 LLVMScalarOrSameVectorWidth<0, llvm_i1_ty>, LLVMMatchType<0>],
                [IntrReadMem, IntrNoCallback, IntrWillReturn,
                 ImmArg<ArgIndex<2>>]>;
  def int_bedrock_scatter_stride :
      Intrinsic<[],
                [llvm_anyvector_ty, llvm_ptr_ty, llvm_i64_ty,
                 LLVMScalarOrSameVectorWidth<0, llvm_i1_ty>],
                [IntrWriteMem, IntrNoCallback, IntrWillReturn]>;
  def int_bedrock_scatter_index :
      Intrinsic<[],
                [llvm_anyvector_ty, llvm_ptr_ty, LLVMVectorOfBitcastsToInt<0>,
                 llvm_i1_ty, LLVMScalarOrSameVectorWidth<0, llvm_i1_ty>],
                [IntrWriteMem, IntrNoCallback, IntrWillReturn,
                 ImmArg<ArgIndex<3>>]>;

  // VMOVUZIP and VMOVZIP. Structure I has element I of each vector, in order,
  // and element I of the mask selects it. A load gives 0 for the others.
  foreach Count = [2, 3, 4] in {
    def int_bedrock_load_structures#Count :
        Intrinsic<!listconcat([llvm_anyvector_ty],
                              !listsplat(LLVMMatchType<0>, !sub(Count, 1))),
                  [llvm_ptr_ty, LLVMScalarOrSameVectorWidth<0, llvm_i1_ty>],
                  [IntrReadMem, IntrArgMemOnly, IntrNoCallback,
                   IntrWillReturn]>;
    def int_bedrock_store_structures#Count :
        Intrinsic<[],
                  !listconcat([llvm_anyvector_ty],
                              !listsplat(LLVMMatchType<0>, !sub(Count, 1)),
                              [llvm_ptr_ty,
                               LLVMScalarOrSameVectorWidth<0, llvm_i1_ty>]),
                  [IntrWriteMem, IntrArgMemOnly, IntrNoCallback,
                   IntrWillReturn]>;
  }

  // VGATHER and VSCATTER of elements whose addresses are the unsigned indices.
  def int_bedrock_gather_address :
      Intrinsic<[llvm_anyvector_ty],
                [LLVMVectorOfBitcastsToInt<0>,
                 LLVMScalarOrSameVectorWidth<0, llvm_i1_ty>, LLVMMatchType<0>],
                [IntrReadMem, IntrNoCallback, IntrWillReturn]>;
  def int_bedrock_scatter_address :
      Intrinsic<[],
                [llvm_anyvector_ty, LLVMVectorOfBitcastsToInt<0>,
                 LLVMScalarOrSameVectorWidth<0, llvm_i1_ty>],
                [IntrWriteMem, IntrNoCallback, IntrWillReturn]>;

  // The functions of <bedrockvectorintrin.h>. Each is its instruction with all the
  // bits of a predicate, so a predicate has the type for bytes here. The operands
  // are those of the function: the predicate, the old value of the destination and
  // the others. An integer element is in the low bits of an i64, and a half is in
  // the low bits of a float.
  defvar Predicate = llvm_nxv16i1_ty;
  class BedrockVectorOp<list<LLVMType> results, list<LLVMType> operands,
                        list<IntrinsicProperty> properties = []>
      : DefaultAttrsIntrinsic<results, operands,
                              !listconcat([IntrNoMem, IntrSpeculatable],
                                          properties)>;

  // The bits of a predicate at the type for elements of another size.
  def int_bedrock_predicate_from_bytes :
      BedrockVectorOp<[llvm_anyvector_ty], [Predicate]>;
  def int_bedrock_predicate_to_bytes :
      BedrockVectorOp<[Predicate], [llvm_anyvector_ty]>;

  foreach Name = ["vadd", "vsub", "vmul", "vmulhs", "vmulhu", "vmulhsu", "vmaxs",
                  "vmins", "vmaxu", "vminu", "vand", "vor", "vxor", "vshl", "vshr",
                  "vsar", "vrol", "vror", "vabs", "vneg", "vnot", "vrevbyte",
                  "vcls", "vclz", "vcts", "vctz", "vpopcnt", "vfadd", "vfsub",
                  "vfmul", "vfdiv", "vfmax", "vfmin", "vfcopysign", "vfabs",
                  "vfneg", "vfsqrt", "vfint", "vfround", "vffloor", "vfceil",
                  "vftrunc", "vmov", "vziplo", "vziphi", "vuziplo", "vuziphi",
                  "vtrnlo", "vtrnhi"] in
    def int_bedrock_#Name :
        BedrockVectorOp<[llvm_anyvector_ty],
                        [Predicate, LLVMMatchType<0>, LLVMMatchType<0>]>;
  foreach Name = ["vfmadd", "vfmsub", "vfnmadd", "vfnmsub"] in
    def int_bedrock_#Name :
        BedrockVectorOp<[llvm_anyvector_ty],
                        [Predicate, LLVMMatchType<0>, LLVMMatchType<0>,
                         LLVMMatchType<0>]>;
  foreach Name = ["vextsw", "vextzw", "vextsl", "vextzl", "vextsq", "vextzq",
                  "vtruncb", "vtruncw", "vtruncl", "vfcvtl", "vfcvtul", "vfcvtq",
                  "vfcvtuq", "vfcvth", "vfcvtuh", "vfcvts", "vfcvtus", "vfcvtd",
                  "vfcvtud", "vfclass"] in
    def int_bedrock_#Name :
        BedrockVectorOp<[llvm_anyvector_ty],
                        [Predicate, LLVMMatchType<0>, llvm_anyvector_ty]>;
  // The last operand is the number of the condition.
  foreach Name = ["vcmp", "vfcmp"] in
    def int_bedrock_#Name :
        BedrockVectorOp<[Predicate],
                        [Predicate, llvm_anyvector_ty, LLVMMatchType<0>,
                         llvm_i32_ty], [ImmArg<ArgIndex<3>>]>;
  foreach Name = ["vtestz", "vtestnz"] in
    def int_bedrock_#Name :
        BedrockVectorOp<[Predicate],
                        [Predicate, llvm_anyvector_ty, LLVMMatchType<0>]>;
  foreach Name = ["vredadd", "vredand", "vredor", "vredxor", "vredmaxs",
                  "vredmins", "vredmaxu", "vredminu"] in
    def int_bedrock_#Name :
        BedrockVectorOp<[llvm_i64_ty], [Predicate, llvm_anyvector_ty]>;
  foreach Name = ["vfredmax", "vfredmin"] in
    def int_bedrock_#Name :
        BedrockVectorOp<[llvm_anyfloat_ty], [Predicate, llvm_anyvector_ty]>;
  def int_bedrock_vfredadd :
      BedrockVectorOp<[llvm_anyfloat_ty],
                      [Predicate, LLVMMatchType<0>, llvm_anyvector_ty]>;
  def int_bedrock_vperm :
      BedrockVectorOp<[llvm_anyvector_ty],
                      [Predicate, LLVMMatchType<0>,
                       LLVMVectorOfBitcastsToInt<0>]>;
  def int_bedrock_vslice :
      BedrockVectorOp<[llvm_anyvector_ty],
                      [Predicate, LLVMMatchType<0>, LLVMMatchType<0>,
                       llvm_i64_ty], [ImmArg<ArgIndex<3>>]>;
  foreach Name = ["vslideup", "vslidedn"] in
    def int_bedrock_#Name :
        BedrockVectorOp<[llvm_anyvector_ty],
                        [Predicate, LLVMMatchType<0>, llvm_i64_ty],
                        [ImmArg<ArgIndex<2>>]>;
  def int_bedrock_vinsert :
      BedrockVectorOp<[llvm_anyvector_ty],
                      [LLVMMatchType<0>, llvm_i64_ty, llvm_i64_ty]>;
  def int_bedrock_vextract :
      BedrockVectorOp<[llvm_i64_ty], [llvm_anyvector_ty, llvm_i64_ty]>;
  def int_bedrock_vfinsert :
      BedrockVectorOp<[llvm_anyvector_ty],
                      [LLVMMatchType<0>, llvm_anyfloat_ty, llvm_i64_ty]>;
  def int_bedrock_vfextract :
      BedrockVectorOp<[llvm_anyfloat_ty], [llvm_anyvector_ty, llvm_i64_ty]>;
  def int_bedrock_vfdup_half : BedrockVectorOp<[llvm_nxv8f16_ty], [llvm_float_ty]>;

  // A predicate has no element size, so the name gives it.
  foreach Size = ["_b8", "_b16", "_b32", "_b64"] in {
    def int_bedrock_ptrue#Size : BedrockVectorOp<[Predicate], []>;
    foreach Name = ["phead", "ptail"] in
      def int_bedrock_#Name#Size : BedrockVectorOp<[Predicate], [llvm_i64_ty]>;
    foreach Name = ["pcount", "pfirst", "plast"] in
      def int_bedrock_#Name#Size : BedrockVectorOp<[llvm_i64_ty], [Predicate]>;
    def int_bedrock_pperm#Size :
        BedrockVectorOp<[Predicate], [Predicate, llvm_anyvector_ty]>;
    def int_bedrock_pslice#Size :
        BedrockVectorOp<[Predicate], [Predicate, Predicate, llvm_i64_ty],
                        [ImmArg<ArgIndex<2>>]>;
    foreach Name = ["pslideup", "pslidedn"] in
      def int_bedrock_#Name#Size :
          BedrockVectorOp<[Predicate], [Predicate, llvm_i64_ty],
                          [ImmArg<ArgIndex<1>>]>;
    foreach Name = ["pziplo", "pziphi", "puziplo", "puziphi", "ptrnlo",
                    "ptrnhi"] in
      def int_bedrock_#Name#Size :
          BedrockVectorOp<[Predicate], [Predicate, Predicate]>;
  }
  foreach Size = ["_b16", "_b32", "_b64"] in
    foreach Name = ["ppacklo", "ppackhi"] in
      def int_bedrock_#Name#Size : BedrockVectorOp<[Predicate], [Predicate]>;
  foreach Size = ["_b8", "_b16", "_b32"] in
    foreach Name = ["punpklo", "punpkhi"] in
      def int_bedrock_#Name#Size : BedrockVectorOp<[Predicate], [Predicate]>;
}
