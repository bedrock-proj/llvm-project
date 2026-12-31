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

  foreach Name = ["read_fstatus", "read_fflags"] in
    def int_bedrock_#Name :
        BedrockIntrinsic<[llvm_i64_ty], [],
                         [IntrNoMem, IntrHasSideEffects]>;
  foreach Name = ["write_fstatus", "write_fflags"] in
    def int_bedrock_#Name :
        BedrockIntrinsic<[], [llvm_i64_ty],
                         [IntrNoMem, IntrHasSideEffects]>;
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
}
