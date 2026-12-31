//===- IntrinsicsBedrock.td - Bedrock intrinsics -------------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

let TargetPrefix = "bedrock" in {
  def int_bedrock_read_status :
      Intrinsic<[llvm_i64_ty], [], [IntrNoMem, IntrHasSideEffects]>;

  def int_bedrock_clmul_u8 :
      Intrinsic<[llvm_i64_ty], [llvm_i64_ty, llvm_i64_ty], [IntrNoMem]>;
  def int_bedrock_clmul_u16 :
      Intrinsic<[llvm_i64_ty], [llvm_i64_ty, llvm_i64_ty], [IntrNoMem]>;
  def int_bedrock_clmul_u32 :
      Intrinsic<[llvm_i64_ty], [llvm_i64_ty, llvm_i64_ty], [IntrNoMem]>;
  def int_bedrock_clmul_u64 :
      Intrinsic<[llvm_i64_ty], [llvm_i64_ty, llvm_i64_ty], [IntrNoMem]>;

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

  def int_bedrock_write_status :
      Intrinsic<[], [llvm_i64_ty], [IntrNoMem, IntrHasSideEffects]>;
  def int_bedrock_read_control_register :
      Intrinsic<[llvm_i64_ty], [llvm_i32_ty],
                [IntrNoMem, IntrHasSideEffects, ImmArg<ArgIndex<0>>]>;
  def int_bedrock_write_control_register :
      Intrinsic<[], [llvm_i32_ty, llvm_i64_ty],
                [IntrHasSideEffects, ImmArg<ArgIndex<0>>]>;
  def int_bedrock_read_segment_register :
      Intrinsic<[llvm_i64_ty], [llvm_i32_ty],
                [IntrNoMem, IntrHasSideEffects, ImmArg<ArgIndex<0>>]>;
  def int_bedrock_read_code_segment :
      Intrinsic<[llvm_i64_ty], [], [IntrNoMem, IntrHasSideEffects]>;
  def int_bedrock_write_segment_register :
      Intrinsic<[], [llvm_i32_ty, llvm_i64_ty],
                [IntrHasSideEffects, ImmArg<ArgIndex<0>>]>;
}
