//===-- BedrockInstrVector.td - Bedrock vector patterns ----*- tablegen -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// An instruction for a vector of N elements uses the predicate bit of the first
// byte of each. The other bits of a predicate have any value.
//
//===----------------------------------------------------------------------===//

//===----------------------------------------------------------------------===//
// Nodes.
//===----------------------------------------------------------------------===//

// The low or high halves of two vectors, one element of each in turn, and the
// even or odd elements of two vectors. The elements of the first come first.
foreach Name = ["ZIPLO", "ZIPHI", "UZIPLO", "UZIPHI"] in
  def Bedrock#Name : SDNode<"BedrockISD::"#Name, SDTypeProfile<1, 2, [SDTCisVec<0>, SDTCisSameAs<0, 1>,
                                    SDTCisSameAs<0, 2>]>>;

// The elements from a number on of two vectors that follow each other, and a
// vector whose elements have moved up by a number, with zeros below them.
def BedrockSLICE : SDNode<"BedrockISD::SLICE",
                          SDTypeProfile<1, 3, [SDTCisVec<0>, SDTCisSameAs<0, 1>,
                                               SDTCisSameAs<0, 2>, SDTCisVT<3, i64>]>>;
def BedrockSLIDEUP : SDNode<"BedrockISD::SLIDEUP",
                            SDTypeProfile<1, 2, [SDTCisVec<0>, SDTCisSameAs<0, 1>,
                                                 SDTCisVT<2, i64>]>>;

// Element I is the element of the first whose number is element I of the second.
def BedrockPERM : SDNode<"BedrockISD::PERM",
                         SDTypeProfile<1, 2, [SDTCisVec<0>, SDTCisSameAs<0, 1>,
                                              SDTCisSameAs<0, 2>]>>;

// The bits of a register at another type. A bitcast is that of memory, where the
// elements have no space between them.
def BedrockREINTERPRET : SDNode<"BedrockISD::REINTERPRET",
                                SDTypeProfile<1, 1, [SDTCisVec<0>,
                                                     SDTCisVec<1>]>>;

// The chain, the base with the stride or the indices, the predicate and what the
// other elements get. An index that is scaled is unsigned.
defvar GatherFlags = [SDNPHasChain, SDNPMayLoad, SDNPMemOperand];
def BedrockGATHER_STRIDE : SDNode<"BedrockISD::GATHER_STRIDE",
                                  SDTypeProfile<1, 4, [SDTCisVec<0>, SDTCisVT<1, i64>,
                                                       SDTCisVT<2, i64>, SDTCisVec<3>,
                                                       SDTCisSameAs<0, 4>]>,
                                  GatherFlags>;
// The addresses of GATHER_ADDRESS are unsigned, and its base is 0.
foreach Name = ["GATHER_SCALED", "GATHER_INDEX", "GATHER_ADDRESS"] in
  def Bedrock#Name : SDNode<"BedrockISD::"#Name,
                            SDTypeProfile<1, 4, [SDTCisVec<0>, SDTCisVT<1, i64>,
                                                 SDTCisSameAs<0, 2>, SDTCisVec<3>,
                                                 SDTCisSameAs<0, 4>]>,
                            GatherFlags>;
// The value, the base, the stride or the indices, and the predicate.
def BedrockSCATTER_STRIDE : SDNode<"BedrockISD::SCATTER_STRIDE",
                                   SDTypeProfile<0, 4, [SDTCisVec<0>, SDTCisVT<1, i64>,
                                                        SDTCisVT<2, i64>, SDTCisVec<3>]>,
                                   [SDNPHasChain, SDNPMayStore, SDNPMemOperand]>;
foreach Name = ["SCATTER_SCALED", "SCATTER_INDEX", "SCATTER_ADDRESS"] in
  def Bedrock#Name : SDNode<"BedrockISD::"#Name,
                            SDTypeProfile<0, 4, [SDTCisVec<0>, SDTCisVT<1, i64>,
                                                 SDTCisSameAs<0, 2>, SDTCisVec<3>]>,
                            [SDNPHasChain, SDNPMayStore, SDNPMemOperand]>;

// The address and the predicate, and the vectors of a store.
foreach Count = [2, 3, 4] in {
  def BedrockLOAD_STRUCTURES#Count
      : SDNode<"BedrockISD::LOAD_STRUCTURES"#Count,
               SDTypeProfile<Count, 2,
                             !listconcat([SDTCisVec<0>, SDTCisVT<Count, i64>,
                                          SDTCisVec<!add(Count, 1)>],
                                         !foreach(I, !range(1, Count),
                                                  SDTCisSameAs<0, I>))>,
               GatherFlags>;
  def BedrockSTORE_STRUCTURES#Count
      : SDNode<"BedrockISD::STORE_STRUCTURES"#Count,
               SDTypeProfile<0, !add(Count, 2),
                             !listconcat([SDTCisVT<0, i64>, SDTCisVec<1>,
                                          SDTCisVec<2>],
                                         !foreach(I, !range(3, !add(Count, 2)),
                                                  SDTCisSameAs<2, I>))>,
               [SDNPHasChain, SDNPMayStore, SDNPMemOperand]>;
}

def BedrockPPERM : SDNode<"BedrockISD::PPERM",
                          SDTypeProfile<1, 2, [SDTCisVec<0>, SDTCisSameAs<0, 1>,
                                               SDTCisVec<2>]>>;

// The number of the elements that are 1.
def BedrockPCOUNT : SDNode<"BedrockISD::PCOUNT",
                           SDTypeProfile<1, 1, [SDTCisVT<0, i64>,
                                                SDTCisVec<1>]>>;

// The flags of a test of the bits that the first predicate selects in the second.
def BedrockPTEST : SDNode<"BedrockISD::PTEST",
                          SDTypeProfile<0, 2, [SDTCisVec<0>,
                                               SDTCisSameAs<0, 1>]>,
                          [SDNPOutGlue]>;

// The number of the first element that is 1, or -1.
def BedrockPFIRST : SDNode<"BedrockISD::PFIRST",
                           SDTypeProfile<1, 1, [SDTCisVT<0, i64>,
                                                SDTCisVec<1>]>>;

//===----------------------------------------------------------------------===//
// Types.
//===----------------------------------------------------------------------===//

class VectorType<ValueType vt, ValueType element, ValueType predicate,
                 string letter, int width> {
  ValueType VT = vt;
  // The type of a register that holds one element.
  ValueType Element = element;
  ValueType Predicate = predicate;
  string Letter = letter;
  int Width = width;
}
def TypeVB : VectorType<nxv16i8, i32, nxv16i1, "B", 8>;
def TypeVW : VectorType<nxv8i16, i32, nxv8i1, "W", 16>;
def TypeVL : VectorType<nxv4i32, i32, nxv4i1, "L", 32>;
def TypeVQ : VectorType<nxv2i64, i64, nxv2i1, "Q", 64>;
def TypeVS : VectorType<nxv4f32, f32, nxv4i1, "S", 32>;
def TypeVD : VectorType<nxv2f64, f64, nxv2i1, "D", 64>;
// A float in the low half of each 64-bit container, for loops that have both
// sizes. The other half has any value.
def TypeVSQ : VectorType<nxv2f32, f32, nxv2i1, "S", 32>;
// The instructions of a half take it in the low bits of a register. Only the
// functions of <bedrockvectorintrin.h> use it.
def TypeVH : VectorType<nxv8f16, f32, nxv8i1, "H", 16>;
defvar IntVectors = [TypeVB, TypeVW, TypeVL, TypeVQ];
defvar FloatVectors = [TypeVS, TypeVD];
defvar AllVectors = !listconcat(IntVectors, FloatVectors);
// The vectors that an operation on each element can have.
defvar FloatElements = !listconcat(FloatVectors, [TypeVSQ]);
defvar PredicateTypes = [nxv16i1, nxv8i1, nxv4i1, nxv2i1];

// The size letter of the integer instruction for an element.
class IntLetter<VectorType t> {
  string Value = !cond(!eq(t.Letter, "H"): "W", !eq(t.Letter, "S"): "L",
                       !eq(t.Letter, "D"): "Q",
                       true: t.Letter);
}

// It makes every element of any size active, so all of them can share it.
defvar AllActive = (PTRUE_reg_B);

foreach From = [TypeVH] # AllVectors in
  foreach To = [TypeVH] # AllVectors in
    if !ne(From.VT, To.VT) then
      def : Pat<(To.VT (bitconvert From.VT:$src)), (To.VT VR:$src)>;
foreach T = [TypeVQ, TypeVS] in {
  def : Pat<(T.VT (BedrockREINTERPRET nxv2f32:$src)),
            (T.VT (COPY_TO_REGCLASS VR:$src, VR))>;
  def : Pat<(nxv2f32 (BedrockREINTERPRET T.VT:$src)),
            (nxv2f32 (COPY_TO_REGCLASS VR:$src, VR))>;
}

//===----------------------------------------------------------------------===//
// Predicates.
//===----------------------------------------------------------------------===//

foreach VT = PredicateTypes in {
  def : Pat<(VT immAllOnesV), (PTRUE_reg_B)>;
  def : Pat<(VT immAllZerosV), (PFALSE_reg)>;
  def : Pat<(VT (and VT:$lhs, VT:$rhs)), (PAND_reg_reg PR:$rhs, PR:$lhs)>;
  def : Pat<(VT (or VT:$lhs, VT:$rhs)), (POR_reg_reg PR:$rhs, PR:$lhs)>;
  def : Pat<(VT (xor VT:$lhs, VT:$rhs)), (PXOR_reg_reg PR:$rhs, PR:$lhs)>;
  let AddedComplexity = 10 in
  def : Pat<(VT (xor VT:$src, immAllOnesV)), (PNOT_reg PR:$src)>;
  def : Pat<(VT (vselect VT:$control, VT:$true, VT:$false)),
            (PSEL_regs PR:$control, PR:$true, PR:$false)>;
  def : Pat<(BedrockPTEST VT:$govern, VT:$src),
            (PTEST_regs PR:$govern, PR:$src)>;
}

foreach T = IntVectors in
  foreach Name = ["ZIPLO", "ZIPHI", "UZIPLO", "UZIPHI"] in
    def : Pat<(T.Predicate (!cast<SDNode>("Bedrock"#Name)
                                T.Predicate:$first, T.Predicate:$second)),
              (!cast<Instruction>("P"#Name#"_regs_"#T.Letter)
                  PR:$first, PR:$second)>;

foreach T = IntVectors in
  foreach Name = ["PCOUNT", "PFIRST"] in
    def : Pat<(i64 (!cast<SDNode>("Bedrock"#Name) T.Predicate:$src)),
              (!cast<Instruction>(Name#"_reg_reg_"#T.Letter) PR:$src)>;

// A step between element sizes keeps the numbers of the elements.
foreach Step = [["B", "W"], ["W", "L"], ["L", "Q"]] in {
  defvar Narrow = !cast<VectorType>("TypeV"#Step[0]).Predicate;
  defvar Wide = !cast<VectorType>("TypeV"#Step[1]).Predicate;
  defvar Count = !cast<VectorType>("TypeV"#Step[1]).VT.nElem;
  def : Pat<(Wide (extract_subvector Narrow:$src, (i64 0))),
            (!cast<Instruction>("PUNPKLO_reg_reg_"#Step[0]) PR:$src)>;
  def : Pat<(Wide (extract_subvector Narrow:$src, (i64 Count))),
            (!cast<Instruction>("PUNPKHI_reg_reg_"#Step[0]) PR:$src)>;
  let AddedComplexity = 10 in
  def : Pat<(Narrow (concat_vectors Wide:$low, (Wide immAllZerosV))),
            (!cast<Instruction>("PPACKLO_reg_reg_"#Step[1]) PR:$low)>;
  def : Pat<(Narrow (concat_vectors Wide:$low, Wide:$high)),
            (POR_reg_reg
                (!cast<Instruction>("PPACKHI_reg_reg_"#Step[1]) PR:$high),
                (!cast<Instruction>("PPACKLO_reg_reg_"#Step[1]) PR:$low))>;
}

//===----------------------------------------------------------------------===//
// Memory.
//===----------------------------------------------------------------------===//

def addr_vector : ComplexPattern<i64, 5, "selectVectorEA<BedrockII::VBYTES>",
                                 [], [], 9>;
def addr_predicate : ComplexPattern<i64, 5, "selectVectorEA<BedrockII::PBYTES>",
                                    [], [], 9>;

def : Pat<(nxv16i1 (load addr_predicate:$ea)), (PMOV_ea_reg addr_predicate:$ea)>;
def : Pat<(store nxv16i1:$src, addr_predicate:$ea),
          (PMOV_reg_ea PR:$src, addr_predicate:$ea)>;

// A load of memory at the type of the register, and a store.
def masked_load_of_vector
    : PatFrag<(ops node:$ptr, node:$mask, node:$rest),
              (masked_ld node:$ptr, undef, node:$mask, node:$rest), [{
  auto *Load = cast<MaskedLoadSDNode>(N);
  return Load->getExtensionType() == ISD::NON_EXTLOAD && !Load->isExpandingLoad();
}]>;
def masked_store_of_vector
    : PatFrag<(ops node:$value, node:$ptr, node:$mask),
              (masked_st node:$value, node:$ptr, undef, node:$mask), [{
  auto *Store = cast<MaskedStoreSDNode>(N);
  return !Store->isTruncatingStore() && !Store->isCompressingStore();
}]>;

foreach T = AllVectors in {
  defvar L = IntLetter<T>.Value;
  defvar Load = !cast<Instruction>("VMOVZ_ea_reg_"#L);
  defvar Merge = !cast<Instruction>("VMOV_ea_reg_"#L);
  defvar Store = !cast<Instruction>("VMOV_reg_ea_"#L);
  def : Pat<(T.VT (load addr_vector:$ea)), (Load AllActive, addr_vector:$ea)>;
  def : Pat<(store T.VT:$src, addr_vector:$ea),
            (Store AllActive, VR:$src, addr_vector:$ea)>;
  foreach Rest = [(T.VT undef), (T.VT immAllZerosV)] in
    let AddedComplexity = 10 in
    def : Pat<(T.VT (masked_load_of_vector addr_vector:$ea, T.Predicate:$mask,
                                           Rest)),
              (Load PR:$mask, addr_vector:$ea)>;
  def : Pat<(T.VT (masked_load_of_vector addr_vector:$ea, T.Predicate:$mask,
                                         T.VT:$rest)),
            (Merge PR:$mask, addr_vector:$ea, VR:$rest)>;
  def : Pat<(masked_store_of_vector T.VT:$src, addr_vector:$ea,
                                    T.Predicate:$mask),
            (Store PR:$mask, VR:$src, addr_vector:$ea)>;
}

//===----------------------------------------------------------------------===//
// Elements.
//===----------------------------------------------------------------------===//

// The step has the type of an element, which need not be that of a register.
def step_bits : SDNodeXForm<timm, [{
  return CurDAG->getSignedTargetConstant(
      cast<ConstantSDNode>(N)->getSExtValue(), SDLoc(N), MVT::i64);
}]>;
def step_shift : SDNodeXForm<timm, [{
  return CurDAG->getTargetConstant(
      cast<ConstantSDNode>(N)->getAPIntValue().logBase2(), SDLoc(N), MVT::i64);
}]>;
foreach Width = [8, 16, 32, 64] in {
  defvar Step = !cast<ValueType>("i"#Width);
  def step_power_#Width : TImmLeaf<Step, [{ return isPowerOf2_64(Imm); }]>;
  def step_one_#Width : TImmLeaf<Step, [{ return Imm == 1; }]>;
  def step_minus_one_#Width : TImmLeaf<Step, [{ return Imm == -1; }]>;
}
foreach T = IntVectors in {
  defvar Step = !cast<ValueType>("i"#T.Width);
  defvar Index = (!cast<Instruction>("VINDEX_reg_"#T.Letter));
  def : Pat<(T.VT (step_vector (Step timm:$step))),
            (!cast<Instruction>("VMUL_reg_reg_"#T.Letter)
                AllActive,
                (!cast<Instruction>("VDUP_imm_reg_I"#T.Width)
                    (step_bits $step)), Index)>;
  def : Pat<(T.VT (step_vector !cast<TImmLeaf>("step_power_"#T.Width):$step)),
            (!cast<Instruction>("VSHL_imm_reg_"#T.Letter)
                AllActive, (step_shift $step), Index)> {
    let AddedComplexity = 2;
  }
  let AddedComplexity = 5 in {
    def : Pat<(T.VT (step_vector !cast<TImmLeaf>("step_one_"#T.Width))),
              Index>;
    def : Pat<(T.VT (step_vector !cast<TImmLeaf>("step_minus_one_"#T.Width))),
              (!cast<Instruction>("VNEG_reg_"#T.Letter) AllActive, Index)>;
  }
  let AddedComplexity = 20 in
  def : Pat<(T.VT (add T.VT:$src, (T.VT (step_vector
                                       !cast<TImmLeaf>("step_minus_one_"#T.Width))))),
            (!cast<Instruction>("VSUB_reg_reg_"#T.Letter)
                AllActive, Index, VR:$src)>;
}

// A 64-bit constant that a register gets from a shorter payload comes from there.
def splat_imm_64 : ImmLeaf<i64, [{
  return !isInt<32>(Imm) && !isUInt<32>(Imm);
}]>;
foreach T = IntVectors in {
  let AddedComplexity = 10 in
  def : Pat<(T.VT immAllZerosV), (VCLR_reg)>;
  def : Pat<(T.VT (splat_vector T.Element:$src)),
            (!cast<Instruction>("VDUP_reg_reg_"#T.Letter) GPR64:$src)>;
  def : Pat<(T.VT (splat_vector (T.Element !if(!eq(T.Width, 64), splat_imm_64,
                                               imm):$src))),
            (!cast<Instruction>("VDUP_imm_reg_I"#T.Width)
                (!cast<SDNodeXForm>("payload"#!if(!eq(T.Width, 64), "",
                                                  "_"#T.Width)) $src))>;
  def : Pat<(T.Element (vector_extract T.VT:$src, i64:$index)),
            (!cast<Instruction>("VEXTRACT_regs_"#T.Letter)
                VR:$src, GPR64:$index)>;
  def : Pat<(T.VT (vector_insert T.VT:$dst, T.Element:$src, i64:$index)),
            (!cast<Instruction>("VINSERT_regs_"#T.Letter)
                GPR64:$src, GPR64:$index, VR:$dst)>;
}
def float_bits : SDNodeXForm<fpimm, [{
  APInt Bits = N->getValueAPF().bitcastToAPInt();
  return CurDAG->getSignedTargetConstant(Bits.getSExtValue(), SDLoc(N),
                                         MVT::i64);
}]>;
def splat_fpimm_64 : PatLeaf<(f64 fpimm), [{
  bool Loses;
  APFloat Value = N->getValueAPF();
  Value.convert(APFloat::IEEEsingle(), APFloat::rmNearestTiesToEven, &Loses);
  return Loses;
}]>;
foreach T = FloatElements in {
  let AddedComplexity = 10 in
  def : Pat<(T.VT (splat_vector (T.Element fpimm_pos_zero))), (VCLR_reg)>;
  def : Pat<(T.VT (splat_vector T.Element:$src)),
            (!cast<Instruction>("VFDUP_reg_reg_"#T.Letter) FPR64:$src)>;
  def : Pat<(T.VT (splat_vector (T.Element !if(!eq(T.Width, 64), splat_fpimm_64,
                                               fpimm):$src))),
            (!cast<Instruction>("VDUP_imm_reg_I"#T.Width) (float_bits $src))>;
}
foreach T = FloatVectors in {
  def : Pat<(T.Element (vector_extract T.VT:$src, i64:$index)),
            (!cast<Instruction>("VFEXTRACT_regs_"#T.Letter)
                VR:$src, GPR64:$index)>;
  def : Pat<(T.VT (vector_insert T.VT:$dst, T.Element:$src, i64:$index)),
            (!cast<Instruction>("VFINSERT_regs_"#T.Letter)
                FPR64:$src, GPR64:$index, VR:$dst)>;
}

foreach T = AllVectors in {
  defvar L = IntLetter<T>.Value;
  foreach Name = ["ZIPLO", "ZIPHI", "UZIPLO", "UZIPHI"] in
    def : Pat<(T.VT (!cast<SDNode>("Bedrock"#Name) T.VT:$first, T.VT:$second)),
              (!cast<Instruction>("V"#Name#"_reg_reg_"#L)
                  AllActive, VR:$second, VR:$first)>;
  def : Pat<(T.VT (vselect T.Predicate:$control, T.VT:$true, T.VT:$false)),
            (!cast<Instruction>("VMOV_governed_reg_reg_"#L)
                PR:$control, VR:$true, VR:$false)>;
}
def : Pat<(nxv2f32 (vselect nxv2i1:$control, nxv2f32:$true, nxv2f32:$false)),
          (VMOV_governed_reg_reg_Q PR:$control, VR:$true, VR:$false)>;

foreach T = IntVectors in {
  def : Pat<(T.VT (BedrockSLICE T.VT:$first, T.VT:$second, timm:$count)),
            (!cast<Instruction>("VSLICE_reg_imm_reg_"#T.Letter)
                AllActive, VR:$second, timm:$count, VR:$first)>;
  def : Pat<(T.VT (BedrockSLIDEUP T.VT:$src, timm:$count)),
            (!cast<Instruction>("VSLIDEUP_imm_reg_"#T.Letter)
                AllActive, timm:$count, VR:$src)>;
  def : Pat<(T.VT (BedrockPERM T.VT:$src, T.VT:$index)),
            (!cast<Instruction>("VPERM_reg_reg_"#T.Letter)
                AllActive, VR:$index, VR:$src)>;
  def : Pat<(T.Predicate (BedrockPPERM T.Predicate:$src, T.VT:$index)),
            (!cast<Instruction>("PPERM_reg_reg_"#T.Letter)
                VR:$index, PR:$src)>;
}

//===----------------------------------------------------------------------===//
// Operations.
//===----------------------------------------------------------------------===//

// dst = dst op src in the active elements. The others keep the value of dst.
multiclass VectorBinaryPats<SDPatternOperator op, string name,
                            list<VectorType> types> {
  foreach T = types in {
    defvar Inst = !cast<Instruction>(name#"_reg_reg_"#T.Letter);
    defvar InstLoad = !cast<Instruction>(name#"_ea_reg_"#T.Letter);
    def : Pat<(T.VT (op T.VT:$lhs, T.VT:$rhs)),
              (Inst AllActive, VR:$rhs, VR:$lhs)>;
    def : Pat<(T.VT (op T.VT:$lhs, (T.VT (load addr_vector:$rhs)))),
              (InstLoad AllActive, addr_vector:$rhs, VR:$lhs)>;
    def : Pat<(T.VT (vselect T.Predicate:$mask,
                             (T.VT (op T.VT:$lhs, T.VT:$rhs)), T.VT:$lhs)),
              (Inst PR:$mask, VR:$rhs, VR:$lhs)>;
    // The result can have any value where the load has any.
    let AddedComplexity = 20 in {
      def : Pat<(T.VT (op T.VT:$lhs,
                          (T.VT (masked_load_of_vector addr_vector:$rhs,
                                     T.Predicate:$mask, (T.VT undef))))),
                (InstLoad PR:$mask, addr_vector:$rhs, VR:$lhs)>;
      def : Pat<(T.VT (vselect T.Predicate:$mask,
                               (T.VT (op T.VT:$lhs,
                                         (T.VT (masked_load_of_vector
                                                    addr_vector:$rhs,
                                                    T.Predicate:$mask,
                                                    (T.VT undef))))),
                               T.VT:$lhs)),
                (InstLoad PR:$mask, addr_vector:$rhs, VR:$lhs)>;
    }
  }
}
// The operations that leave a value alone when the other is 0.
foreach Name = ["ADD", "SUB", "OR", "XOR"] in
  foreach T = IntVectors in {
    let AddedComplexity = 20 in
    def : Pat<(T.VT (!cast<SDNode>(!tolower(Name))
                        T.VT:$lhs, (T.VT (masked_load_of_vector
                                              addr_vector:$rhs,
                                              T.Predicate:$mask,
                                              (T.VT immAllZerosV))))),
              (!cast<Instruction>("V"#Name#"_ea_reg_"#T.Letter)
                  PR:$mask, addr_vector:$rhs, VR:$lhs)>;
    let AddedComplexity = 10 in
    def : Pat<(T.VT (!cast<SDNode>(!tolower(Name))
                        T.VT:$lhs, (T.VT (vselect T.Predicate:$mask, T.VT:$rhs,
                                                  (T.VT immAllZerosV))))),
              (!cast<Instruction>("V"#Name#"_reg_reg_"#T.Letter)
                  PR:$mask, VR:$rhs, VR:$lhs)>;
  }
multiclass VectorUnaryPats<SDPatternOperator op, string name,
                           list<VectorType> types> {
  foreach T = types in {
    defvar Inst = !cast<Instruction>(name#"_reg_"#T.Letter);
    def : Pat<(T.VT (op T.VT:$src)), (Inst AllActive, VR:$src)>;
    def : Pat<(T.VT (vselect T.Predicate:$mask, (T.VT (op T.VT:$src)),
                             T.VT:$src)),
              (Inst PR:$mask, VR:$src)>;
  }
}

defm : VectorBinaryPats<add, "VADD", IntVectors>;
defm : VectorBinaryPats<sub, "VSUB", IntVectors>;
defm : VectorBinaryPats<mul, "VMUL", IntVectors>;
defm : VectorBinaryPats<mulhs, "VMULHS", IntVectors>;
defm : VectorBinaryPats<mulhu, "VMULHU", IntVectors>;
defm : VectorBinaryPats<and, "VAND", IntVectors>;
defm : VectorBinaryPats<or, "VOR", IntVectors>;
defm : VectorBinaryPats<xor, "VXOR", IntVectors>;
defm : VectorBinaryPats<smin, "VMINS", IntVectors>;
defm : VectorBinaryPats<umin, "VMINU", IntVectors>;
defm : VectorBinaryPats<smax, "VMAXS", IntVectors>;
defm : VectorBinaryPats<umax, "VMAXU", IntVectors>;
defm : VectorBinaryPats<shl, "VSHL", IntVectors>;
defm : VectorBinaryPats<srl, "VSHR", IntVectors>;
defm : VectorBinaryPats<sra, "VSAR", IntVectors>;
defm : VectorBinaryPats<rotl, "VROL", IntVectors>;
defm : VectorBinaryPats<rotr, "VROR", IntVectors>;
defm : VectorBinaryPats<fadd, "VFADD", FloatElements>;
defm : VectorBinaryPats<fsub, "VFSUB", FloatElements>;
defm : VectorBinaryPats<fmul, "VFMUL", FloatElements>;
defm : VectorBinaryPats<fdiv, "VFDIV", FloatElements>;
defm : VectorBinaryPats<fminnum, "VFMIN", FloatElements>;
defm : VectorBinaryPats<fmaxnum, "VFMAX", FloatElements>;
defm : VectorBinaryPats<fminimumnum, "VFMIN", FloatElements>;
defm : VectorBinaryPats<fmaximumnum, "VFMAX", FloatElements>;
defm : VectorBinaryPats<fcopysign, "VFCOPYSIGN", FloatElements>;

def vector_neg : PatFrag<(ops node:$src), (sub immAllZerosV, node:$src)>;
defm : VectorUnaryPats<abs, "VABS", IntVectors>;
defm : VectorUnaryPats<vector_neg, "VNEG", IntVectors>;
defm : VectorUnaryPats<ctpop, "VPOPCNT", IntVectors>;
defm : VectorUnaryPats<ctlz, "VCLZ", IntVectors>;
defm : VectorUnaryPats<cttz, "VCTZ", IntVectors>;
defm : VectorUnaryPats<fneg, "VFNEG", FloatElements>;
defm : VectorUnaryPats<fabs, "VFABS", FloatElements>;
defm : VectorUnaryPats<fsqrt, "VFSQRT", FloatElements>;
defm : VectorUnaryPats<ffloor, "VFFLOOR", FloatElements>;
defm : VectorUnaryPats<fceil, "VFCEIL", FloatElements>;
defm : VectorUnaryPats<ftrunc, "VFTRUNC", FloatElements>;
defm : VectorUnaryPats<froundeven, "VFROUND", FloatElements>;
defm : VectorUnaryPats<frint, "VFINT", FloatElements>;
defm : VectorUnaryPats<bswap, "VREVBYTE", [TypeVW, TypeVL, TypeVQ]>;
let AddedComplexity = 5 in
defm : VectorUnaryPats<vnot, "VNOT", IntVectors>;

// A shift of all elements by the same constant.
def shift_count : SDNodeXForm<imm, [{
  return CurDAG->getTargetConstant(N->getZExtValue(), SDLoc(N), MVT::i64);
}]>;
multiclass VectorShiftImmPats<SDPatternOperator op, string name> {
  foreach T = IntVectors in
    let AddedComplexity = 10 in
    def : Pat<(T.VT (op T.VT:$src, (T.VT (splat_vector (T.Element imm:$count))))),
              (!cast<Instruction>(name#"_imm_reg_"#T.Letter)
                  AllActive, (shift_count $count), VR:$src)>;
}
defm : VectorShiftImmPats<shl, "VSHL">;
defm : VectorShiftImmPats<srl, "VSHR">;
defm : VectorShiftImmPats<sra, "VSAR">;
defm : VectorShiftImmPats<rotl, "VROL">;
defm : VectorShiftImmPats<rotr, "VROR">;

// Extensions inside an element.
foreach Ext = [["", "W", "nxv8i8"], ["_B", "L", "nxv4i8"],
               ["_W", "L", "nxv4i16"], ["_b", "Q", "nxv2i8"],
               ["_w", "Q", "nxv2i16"], ["_l", "Q", "nxv2i32"]] in {
  defvar T = !cast<VectorType>("TypeV"#Ext[1]);
  def : Pat<(T.VT (sext_inreg T.VT:$src, !cast<ValueType>(Ext[2]))),
            (!cast<Instruction>("VEXTS"#Ext[1]#"_reg_reg"#Ext[0])
                AllActive, VR:$src, VR:$src)>;
}

// The same for a value that is not negative.
foreach Ext = [["", "W", "B"], ["_B", "L", "B"], ["_W", "L", "W"],
               ["_b", "Q", "B"], ["_w", "Q", "W"],
               ["_l", "Q", "L"]] in {
  defvar T = !cast<VectorType>("TypeV"#Ext[1]);
  defvar Mask = !cond(!eq(Ext[2], "B"): 0xff, !eq(Ext[2], "W"): 0xffff,
                      true: 0xffffffff);
  let AddedComplexity = 10 in
  def : Pat<(T.VT (and T.VT:$src, (T.VT (splat_vector
                                             (T.Element Mask))))),
            (!cast<Instruction>("VEXTZ"#Ext[1]#"_reg_reg"#Ext[0])
                AllActive, VR:$src, VR:$src)>;
}

//===----------------------------------------------------------------------===//
// Comparisons.
//===----------------------------------------------------------------------===//

// The comparison of the elements that a mask selects gives 0 for the others.
def setcc_oneuse : PatFrag<(ops node:$lhs, node:$rhs, node:$cc),
                           (setcc node:$lhs, node:$rhs, node:$cc), [{
  return N->hasOneUse();
}]>;
multiclass VectorComparePats<CondCode cc, int cond, string name,
                             list<VectorType> types> {
  foreach T = types in {
    defvar Inst = !cast<Instruction>(name#"_regs_"#T.Letter);
    def : Pat<(T.Predicate (setcc T.VT:$lhs, T.VT:$rhs, cc)),
              (Inst cond, AllActive, VR:$lhs, VR:$rhs)>;
    def : Pat<(T.Predicate (and T.Predicate:$mask,
                                (T.Predicate (setcc_oneuse T.VT:$lhs, T.VT:$rhs,
                                                           cc)))),
              (Inst cond, PR:$mask, VR:$lhs, VR:$rhs)>;
  }
}
defm : VectorComparePats<SETEQ, 2, "VCMPcc", IntVectors>;
defm : VectorComparePats<SETNE, 3, "VCMPcc", IntVectors>;
defm : VectorComparePats<SETULT, 4, "VCMPcc", IntVectors>;
defm : VectorComparePats<SETUGE, 5, "VCMPcc", IntVectors>;
defm : VectorComparePats<SETULE, 10, "VCMPcc", IntVectors>;
defm : VectorComparePats<SETUGT, 11, "VCMPcc", IntVectors>;
defm : VectorComparePats<SETLT, 12, "VCMPcc", IntVectors>;
defm : VectorComparePats<SETGE, 13, "VCMPcc", IntVectors>;
defm : VectorComparePats<SETLE, 14, "VCMPcc", IntVectors>;
defm : VectorComparePats<SETGT, 15, "VCMPcc", IntVectors>;

// The bits of a floating-point condition are greater, equal, less and
// unordered.
defm : VectorComparePats<SETOGT, 1, "VFCMPcc", FloatElements>;
defm : VectorComparePats<SETOEQ, 2, "VFCMPcc", FloatElements>;
defm : VectorComparePats<SETOGE, 3, "VFCMPcc", FloatElements>;
defm : VectorComparePats<SETOLT, 4, "VFCMPcc", FloatElements>;
defm : VectorComparePats<SETONE, 5, "VFCMPcc", FloatElements>;
defm : VectorComparePats<SETOLE, 6, "VFCMPcc", FloatElements>;
defm : VectorComparePats<SETO, 7, "VFCMPcc", FloatElements>;
defm : VectorComparePats<SETUO, 8, "VFCMPcc", FloatElements>;
defm : VectorComparePats<SETUGT, 9, "VFCMPcc", FloatElements>;
defm : VectorComparePats<SETUEQ, 10, "VFCMPcc", FloatElements>;
defm : VectorComparePats<SETUGE, 11, "VFCMPcc", FloatElements>;
defm : VectorComparePats<SETULT, 12, "VFCMPcc", FloatElements>;
defm : VectorComparePats<SETUNE, 13, "VFCMPcc", FloatElements>;
defm : VectorComparePats<SETULE, 14, "VFCMPcc", FloatElements>;
// A NaN gives any result.
defm : VectorComparePats<SETGT, 1, "VFCMPcc", FloatElements>;
defm : VectorComparePats<SETEQ, 2, "VFCMPcc", FloatElements>;
defm : VectorComparePats<SETGE, 3, "VFCMPcc", FloatElements>;
defm : VectorComparePats<SETLT, 4, "VFCMPcc", FloatElements>;
defm : VectorComparePats<SETNE, 13, "VFCMPcc", FloatElements>;
defm : VectorComparePats<SETLE, 6, "VFCMPcc", FloatElements>;

//===----------------------------------------------------------------------===//
// Operations with three operands, conversions and reductions.
//===----------------------------------------------------------------------===//

foreach T = FloatElements in {
  foreach Fused = ["FMADD", "FMSUB", "FNMADD", "FNMSUB"] in {
    defvar Inst = !cast<Instruction>("V"#Fused#"_regs_"#T.Letter);
    defvar Op = !cast<PatFrag>(!tolower(Fused));
    def : Pat<(T.VT (Op T.VT:$lhs, T.VT:$rhs, T.VT:$sum)),
              (Inst AllActive, VR:$lhs, VR:$rhs, VR:$sum)>;
    def : Pat<(T.VT (vselect T.Predicate:$mask,
                             (T.VT (Op T.VT:$lhs, T.VT:$rhs, T.VT:$sum)),
                             T.VT:$sum)),
              (Inst PR:$mask, VR:$lhs, VR:$rhs, VR:$sum)>;
  }
}

foreach Pair = [["L", "S"], ["Q", "D"]] in {
  defvar I = !cast<VectorType>("TypeV"#Pair[0]);
  defvar F = !cast<VectorType>("TypeV"#Pair[1]);
  foreach Convert = [["VFCVT", "fp_to_sint", "sint_to_fp", "_int"],
                     ["VFCVTU", "fp_to_uint", "uint_to_fp", ""]] in {
    defvar ToInt = !cast<Instruction>(Convert[0]#I.Letter#"_reg_reg_"#F.Letter);
    def : Pat<(I.VT (!cast<SDNode>(Convert[1]) F.VT:$src)),
              (ToInt AllActive, VR:$src, VR:$src)>;
    def : Pat<(I.VT (!cast<SDNode>(Convert[1]#"_sat") F.VT:$src,
                                                      I.Element)),
              (ToInt AllActive, VR:$src, VR:$src)>;
    def : Pat<(F.VT (!cast<SDNode>(Convert[2]) I.VT:$src)),
              (!cast<Instruction>(Convert[0]#F.Letter#Convert[3]#"_reg_reg_"
                                  #I.Letter)
                  AllActive, VR:$src, VR:$src)>;
  }
}

// A conversion to another size uses a container of the larger size.
def : Pat<(nxv2f64 (fpextend nxv2f32:$src)),
          (VFCVTD_reg_reg_S AllActive, VR:$src, VR:$src)>;
def : Pat<(nxv2f32 (fpround nxv2f64:$src)),
          (VFCVTS_reg_reg_d AllActive, VR:$src, VR:$src)>;
def : Pat<(nxv2i64 (fp_to_sint nxv2f32:$src)),
          (VFCVTQ_reg_reg_S AllActive, VR:$src, VR:$src)>;
def : Pat<(nxv2i64 (fp_to_uint nxv2f32:$src)),
          (VFCVTUQ_reg_reg_S AllActive, VR:$src, VR:$src)>;
def : Pat<(nxv2f32 (sint_to_fp nxv2i64:$src)),
          (VFCVTS_int_reg_reg_Q AllActive, VR:$src, VR:$src)>;
def : Pat<(nxv2f32 (uint_to_fp nxv2i64:$src)),
          (VFCVTUS_reg_reg_Q AllActive, VR:$src, VR:$src)>;
// These read the low half of the container.
let AddedComplexity = 10 in {
  def : Pat<(nxv2f64 (sint_to_fp (sext_inreg nxv2i64:$src, nxv2i32))),
            (VFCVTD_int_reg_reg_L AllActive, VR:$src, VR:$src)>;
  def : Pat<(nxv2f64 (uint_to_fp (and nxv2i64:$src,
                                      (nxv2i64 (splat_vector
                                                    (i64 0xffffffff)))))),
            (VFCVTUD_reg_reg_L AllActive, VR:$src, VR:$src)>;
}

foreach Name = ["and", "or", "xor"] in
  def vecreduce_#Name : SDNode<"ISD::VECREDUCE_"#!toupper(Name), SDTVecReduce>;
multiclass VectorReducePats<SDPatternOperator op, string name,
                            list<VectorType> types> {
  foreach T = types in {
    defvar Inst = !cast<Instruction>(name#"_reg_reg_"#T.Letter);
    def : Pat<(T.Element (op T.VT:$src)), (Inst AllActive, VR:$src)>;
  }
}
defm : VectorReducePats<vecreduce_add, "VREDADD", IntVectors>;
defm : VectorReducePats<vecreduce_and, "VREDAND", IntVectors>;
defm : VectorReducePats<vecreduce_or, "VREDOR", IntVectors>;
defm : VectorReducePats<vecreduce_xor, "VREDXOR", IntVectors>;
defm : VectorReducePats<vecreduce_smin, "VREDMINS", IntVectors>;
defm : VectorReducePats<vecreduce_smax, "VREDMAXS", IntVectors>;
defm : VectorReducePats<vecreduce_umin, "VREDMINU", IntVectors>;
defm : VectorReducePats<vecreduce_umax, "VREDMAXU", IntVectors>;
defm : VectorReducePats<vecreduce_fmin, "VFREDMIN", FloatVectors>;
defm : VectorReducePats<vecreduce_fmax, "VFREDMAX", FloatVectors>;
// The other halves of the containers are not elements.
foreach Op = [["vecreduce_fmin", "VFREDMIN"],
              ["vecreduce_fmax", "VFREDMAX"]] in
  def : Pat<(f32 (!cast<SDNode>(Op[0]) nxv2f32:$src)),
            (!cast<Instruction>(Op[1]#"_reg_reg_S") (PTRUE_reg_Q), VR:$src)>;

// VFREDADD adds the active elements to its destination in order. An element that
// is negative zero adds nothing.
def vecreduce_seq_fadd
    : SDNode<"ISD::VECREDUCE_SEQ_FADD",
             SDTypeProfile<1, 2, [SDTCisFP<0>, SDTCisSameAs<0, 1>,
                                  SDTCisEltOfVec<0, 2>]>>;
def fpimm_neg_zero : PatLeaf<(fpimm), [{
  return N->getValueAPF().isNegZero();
}]>;
def fadd_in_any_order : PatFrag<(ops node:$lhs, node:$rhs),
                                (fadd node:$lhs, node:$rhs), [{
  return N->getFlags().hasAllowReassociation();
}]>;
foreach T = FloatElements in {
  defvar Inst = !cast<Instruction>("VFREDADD_reg_reg_"#T.Letter);
  defvar None = (T.VT (splat_vector (T.Element fpimm_neg_zero)));
  // The other halves of the containers are not elements.
  defvar All = !if(!eq(T.VT, nxv2f32), (PTRUE_reg_Q), AllActive);
  def : Pat<(T.Element (vecreduce_seq_fadd T.Element:$start, T.VT:$src)),
            (Inst All, VR:$src, FPR64:$start)>;
  def : Pat<(T.Element (vecreduce_seq_fadd
                            T.Element:$start,
                            (T.VT (vselect T.Predicate:$mask, T.VT:$src, None)))),
            (Inst PR:$mask, VR:$src, FPR64:$start)>;
  // A sum of the elements alone starts from negative zero. When a later addition
  // may change its order, the sum goes on from the other value.
  defvar Zero = !if(!eq(T.Width, 64), (FMOV_d_imm_reg_I16 (i64 -32768)),
                                      (FMOV_s_imm_reg_I16 (i64 -32768)));
  def : Pat<(T.Element (vecreduce_fadd T.VT:$src)), (Inst All, VR:$src, Zero)>;
  def : Pat<(T.Element (vecreduce_fadd
                            (T.VT (vselect T.Predicate:$mask, T.VT:$src, None)))),
            (Inst PR:$mask, VR:$src, Zero)>;
  let AddedComplexity = 10 in {
    def : Pat<(T.Element (fadd_in_any_order T.Element:$start,
                              (T.Element (vecreduce_fadd T.VT:$src)))),
              (Inst All, VR:$src, FPR64:$start)>;
    def : Pat<(T.Element (fadd_in_any_order
                              T.Element:$start,
                              (T.Element (vecreduce_fadd
                                              (T.VT (vselect T.Predicate:$mask,
                                                             T.VT:$src,
                                                             None)))))),
              (Inst PR:$mask, VR:$src, FPR64:$start)>;
  }
}
foreach T = FloatVectors in {
  defvar Inst = !cast<Instruction>("VFREDADD_ea_reg_"#T.Letter);
  defvar None = (T.VT (splat_vector (T.Element fpimm_neg_zero)));
  def : Pat<(T.Element (vecreduce_seq_fadd T.Element:$start,
                                           (T.VT (load addr_vector:$src)))),
            (Inst AllActive, addr_vector:$src, FPR64:$start)>;
  // The result can have any value where the load has any.
  let AddedComplexity = 20 in
  def : Pat<(T.Element (vecreduce_seq_fadd
                            T.Element:$start,
                            (T.VT (vselect T.Predicate:$mask,
                                           (T.VT (masked_load_of_vector
                                                      addr_vector:$src,
                                                      T.Predicate:$mask,
                                                      (T.VT undef))),
                                           None)))),
            (Inst PR:$mask, addr_vector:$src, FPR64:$start)>;
}

//===----------------------------------------------------------------------===//
// Loops
//===----------------------------------------------------------------------===//

// PLOOP without its jump. FLAGS is that of a test of remaining before it. The
// last pass joins it with the jump. A copy of it before the loop would be longer
// than a jump to it.
let Defs = [FLAGS], isNotDuplicable = 1,
    Constraints = "$remaining = $remaining_in, $offset = $offset_in, "
                  "$predicate = $predicate_in" in
def PLOOP_NEXT
    : BedrockPseudo<(outs GPR64:$remaining, GPR64:$offset, PR:$predicate),
                    (ins GPR64:$remaining_in, GPR64:$offset_in,
                         PR:$predicate_in, i32imm:$size)>;

//===----------------------------------------------------------------------===//
// The functions of <bedrockvectorintrin.h>
//===----------------------------------------------------------------------===//

// The predicates here have all their bits, at the type for bytes.
foreach VT = PredicateTypes in {
  def : Pat<(VT (int_bedrock_predicate_from_bytes nxv16i1:$src)),
            (VT (COPY_TO_REGCLASS PR:$src, PR))>;
  def : Pat<(nxv16i1 (int_bedrock_predicate_to_bytes VT:$src)),
            (nxv16i1 (COPY_TO_REGCLASS PR:$src, PR))>;
}

// The bits of a half that are in the low bits of a float, whatever the others.
def half_in_float : ComplexPattern<f32, 1, "selectHalf">;
class ElementOperand<VectorType t> {
  dag In = !if(!eq(t.Letter, "H"), (half_in_float f32:$element),
                                   (t.Element FPR64:$element));
}

class VectorIntrinsic<string name> {
  Intrinsic Value = !cast<Intrinsic>("int_bedrock_"#name);
}

defvar HalfVectors = [TypeVH] # FloatVectors;
defvar EveryVector = [TypeVH] # AllVectors;

multiclass FunctionOfTwo<string name, list<VectorType> types,
                         string form = "_reg_reg_"> {
  foreach T = types in {
    defvar Letter = !if(!eq(!substr(name, 0, 2), "vf"), T.Letter,
                        IntLetter<T>.Value);
    def : Pat<(T.VT (VectorIntrinsic<name>.Value nxv16i1:$govern, T.VT:$dst,
                                                 T.VT:$src)),
              (T.VT (!cast<Instruction>(!toupper(name)#form#Letter)
                         PR:$govern, VR:$src, VR:$dst))>;
  }
}
foreach Name = ["vadd", "vsub", "vmul", "vmulhs", "vmulhu", "vmulhsu", "vmaxs",
                "vmins", "vmaxu", "vminu", "vand", "vor", "vxor", "vshl", "vshr",
                "vsar", "vrol", "vror"] in
  defm : FunctionOfTwo<Name, IntVectors>;
foreach Name = ["vfadd", "vfsub", "vfmul", "vfdiv", "vfmax", "vfmin",
                "vfcopysign"] in
  defm : FunctionOfTwo<Name, HalfVectors>;
foreach Name = ["vziplo", "vziphi", "vuziplo", "vuziphi", "vtrnlo", "vtrnhi"] in
  defm : FunctionOfTwo<Name, EveryVector>;
defm : FunctionOfTwo<"vmov", EveryVector, "_governed_reg_reg_">;

// The instruction changes one register, so another source needs VMOV.
multiclass FunctionOfOne<string name, VectorType to, VectorType from> {
  defvar Inst = !cast<Instruction>(!toupper(name)#"_reg_"#from.Letter);
  defvar Move = !cast<Instruction>("VMOV_governed_reg_reg_"
                                   #IntLetter<to>.Value);
  def : Pat<(to.VT (VectorIntrinsic<name>.Value nxv16i1:$govern, to.VT:$dst,
                                                from.VT:$src)),
            (to.VT (Move PR:$govern, (Inst PR:$govern, VR:$src), VR:$dst))>;
  let AddedComplexity = 10 in {
    if !eq(to.VT, from.VT) then
      def : Pat<(to.VT (VectorIntrinsic<name>.Value nxv16i1:$govern, to.VT:$src,
                                                    to.VT:$src)),
                (to.VT (Inst PR:$govern, VR:$src))>;
    else
      def : Pat<(to.VT (VectorIntrinsic<name>.Value
                            nxv16i1:$govern, (to.VT (bitconvert from.VT:$src)),
                            from.VT:$src)),
                (to.VT (Inst PR:$govern, VR:$src))>;
    def : Pat<(to.VT (VectorIntrinsic<name>.Value nxv16i1:$govern,
                                                  (to.VT undef), from.VT:$src)),
              (to.VT (Inst PR:$govern, VR:$src))>;
  }
}
foreach Name = ["vabs", "vneg", "vnot", "vcls", "vclz", "vcts", "vctz",
                "vpopcnt"] in
  foreach T = IntVectors in
    defm : FunctionOfOne<Name, T, T>;
foreach T = [TypeVW, TypeVL, TypeVQ] in
  defm : FunctionOfOne<"vrevbyte", T, T>;
foreach Name = ["vfabs", "vfneg", "vfsqrt", "vfint", "vfround", "vffloor",
                "vfceil", "vftrunc"] in
  foreach T = HalfVectors in
    defm : FunctionOfOne<Name, T, T>;
foreach T = HalfVectors in
  defm : FunctionOfOne<"vfclass", !cast<VectorType>("TypeV"#IntLetter<T>.Value),
                       T>;

foreach Name = ["vfmadd", "vfmsub", "vfnmadd", "vfnmsub"] in
  foreach T = HalfVectors in
    def : Pat<(T.VT (VectorIntrinsic<Name>.Value
                         nxv16i1:$govern, T.VT:$dst, T.VT:$lhs, T.VT:$rhs)),
              (T.VT (!cast<Instruction>(!toupper(Name)#"_regs_"#T.Letter)
                         PR:$govern, VR:$lhs, VR:$rhs, VR:$dst))>;

// The name, the letters of the two types, and what follows the name of the
// instruction.
class ChangeForm<string name, string to, string from, string form> {
  string Name = name;
  VectorType To = !cast<VectorType>("TypeV"#to);
  VectorType From = !cast<VectorType>("TypeV"#from);
  Instruction Inst = !cast<Instruction>(!toupper(name)#form);
}
foreach C = [ChangeForm<"vextsw", "W", "B", "_reg_reg">,
             ChangeForm<"vextzw", "W", "B", "_reg_reg">,
             ChangeForm<"vextsl", "L", "B", "_reg_reg_B">,
             ChangeForm<"vextsl", "L", "W", "_reg_reg_W">,
             ChangeForm<"vextzl", "L", "B", "_reg_reg_B">,
             ChangeForm<"vextzl", "L", "W", "_reg_reg_W">,
             ChangeForm<"vextsq", "Q", "B", "_reg_reg_b">,
             ChangeForm<"vextsq", "Q", "W", "_reg_reg_w">,
             ChangeForm<"vextsq", "Q", "L", "_reg_reg_l">,
             ChangeForm<"vextzq", "Q", "B", "_reg_reg_b">,
             ChangeForm<"vextzq", "Q", "W", "_reg_reg_w">,
             ChangeForm<"vextzq", "Q", "L", "_reg_reg_l">,
             ChangeForm<"vtruncb", "B", "W", "_reg_reg_W">,
             ChangeForm<"vtruncb", "B", "L", "_reg_reg_L">,
             ChangeForm<"vtruncb", "B", "Q", "_reg_reg_Q">,
             ChangeForm<"vtruncw", "W", "L", "_reg_reg_L">,
             ChangeForm<"vtruncw", "W", "Q", "_reg_reg_Q">,
             ChangeForm<"vtruncl", "L", "Q", "_reg_reg">,
             ChangeForm<"vfcvth", "H", "S", "_reg_reg_S">,
             ChangeForm<"vfcvth", "H", "D", "_reg_reg_D">,
             ChangeForm<"vfcvts", "S", "H", "_reg_reg_h">,
             ChangeForm<"vfcvts", "S", "D", "_reg_reg_d">,
             ChangeForm<"vfcvtd", "D", "H", "_reg_reg_H">,
             ChangeForm<"vfcvtd", "D", "S", "_reg_reg_S">]
            # !foreach(Pair, [["vfcvtl", "L", "H"], ["vfcvtl", "L", "S"],
                              ["vfcvtl", "L", "D"], ["vfcvtul", "L", "H"],
                              ["vfcvtul", "L", "S"], ["vfcvtul", "L", "D"],
                              ["vfcvtq", "Q", "H"], ["vfcvtq", "Q", "S"],
                              ["vfcvtq", "Q", "D"], ["vfcvtuq", "Q", "H"],
                              ["vfcvtuq", "Q", "S"], ["vfcvtuq", "Q", "D"],
                              ["vfcvtuh", "H", "L"], ["vfcvtuh", "H", "Q"],
                              ["vfcvtus", "S", "L"], ["vfcvtus", "S", "Q"],
                              ["vfcvtud", "D", "L"], ["vfcvtud", "D", "Q"]],
                       ChangeForm<Pair[0], Pair[1], Pair[2],
                                  "_reg_reg_"#Pair[2]>)
            # !foreach(Pair, [["vfcvth", "H", "L"], ["vfcvth", "H", "Q"],
                              ["vfcvts", "S", "L"], ["vfcvts", "S", "Q"],
                              ["vfcvtd", "D", "L"], ["vfcvtd", "D", "Q"]],
                       ChangeForm<Pair[0], Pair[1], Pair[2],
                                  "_int_reg_reg_"#Pair[2]>) in
  def : Pat<(C.To.VT (VectorIntrinsic<C.Name>.Value
                          nxv16i1:$govern, C.To.VT:$dst, C.From.VT:$src)),
            (C.To.VT (C.Inst PR:$govern, VR:$src, VR:$dst))>;

foreach T = IntVectors in {
  def : Pat<(nxv16i1 (int_bedrock_vcmp nxv16i1:$govern, T.VT:$lhs, T.VT:$rhs,
                                       timm:$cc)),
            (!cast<Instruction>("VCMPcc_regs_"#T.Letter)
                 timm:$cc, PR:$govern, VR:$lhs, VR:$rhs)>;
  foreach Name = ["vtestz", "vtestnz"] in
    def : Pat<(nxv16i1 (VectorIntrinsic<Name>.Value nxv16i1:$govern, T.VT:$lhs,
                                                    T.VT:$rhs)),
              (!cast<Instruction>(!toupper(Name)#"_regs_"#T.Letter)
                   PR:$govern, VR:$lhs, VR:$rhs)>;
  foreach Name = ["vredadd", "vredand", "vredor", "vredxor", "vredmaxs",
                  "vredmins", "vredmaxu", "vredminu"] in
    def : Pat<(i64 (VectorIntrinsic<Name>.Value nxv16i1:$govern, T.VT:$src)),
              (!cast<Instruction>(!toupper(Name)#"_reg_reg_"#T.Letter)
                   PR:$govern, VR:$src)>;
  def : Pat<(T.VT (int_bedrock_vinsert T.VT:$dst, i64:$element, i64:$index)),
            (!cast<Instruction>("VINSERT_regs_"#T.Letter)
                 GPR64:$element, GPR64:$index, VR:$dst)>;
  def : Pat<(i64 (int_bedrock_vextract T.VT:$src, i64:$index)),
            (!cast<Instruction>("VEXTRACT_regs_"#T.Letter)
                 VR:$src, GPR64:$index)>;
}
foreach T = HalfVectors in {
  defvar Element = ElementOperand<T>.In;
  def : Pat<(nxv16i1 (int_bedrock_vfcmp nxv16i1:$govern, T.VT:$lhs, T.VT:$rhs,
                                        timm:$cc)),
            (!cast<Instruction>("VFCMPcc_regs_"#T.Letter)
                 timm:$cc, PR:$govern, VR:$lhs, VR:$rhs)>;
  foreach Name = ["vfredmax", "vfredmin"] in
    def : Pat<(T.Element (VectorIntrinsic<Name>.Value nxv16i1:$govern,
                                                      T.VT:$src)),
              (!cast<Instruction>(!toupper(Name)#"_reg_reg_"#T.Letter)
                   PR:$govern, VR:$src)>;
  def : Pat<(T.Element (int_bedrock_vfredadd nxv16i1:$govern, Element,
                                             T.VT:$src)),
            (!cast<Instruction>("VFREDADD_reg_reg_"#T.Letter)
                 PR:$govern, VR:$src, FPR64:$element)>;
  def : Pat<(T.VT (int_bedrock_vfinsert T.VT:$dst, Element, i64:$index)),
            (!cast<Instruction>("VFINSERT_regs_"#T.Letter)
                 FPR64:$element, GPR64:$index, VR:$dst)>;
  def : Pat<(T.Element (int_bedrock_vfextract T.VT:$src, i64:$index)),
            (!cast<Instruction>("VFEXTRACT_regs_"#T.Letter)
                 VR:$src, GPR64:$index)>;
}
def : Pat<(nxv8f16 (int_bedrock_vfdup_half (half_in_float f32:$src))),
          (VFDUP_reg_reg_H FPR64:$src)>;

foreach T = EveryVector in {
  defvar Letter = IntLetter<T>.Value;
  defvar Index = !cast<VectorType>("TypeV"#Letter);
  def : Pat<(T.VT (int_bedrock_vperm nxv16i1:$govern, T.VT:$dst,
                                     Index.VT:$src)),
            (T.VT (!cast<Instruction>("VPERM_reg_reg_"#Letter)
                       PR:$govern, VR:$src, VR:$dst))>;
  def : Pat<(T.VT (int_bedrock_vslice nxv16i1:$govern, T.VT:$dst, T.VT:$src,
                                      timm:$count)),
            (T.VT (!cast<Instruction>("VSLICE_reg_imm_reg_"#Letter)
                       PR:$govern, VR:$src, timm:$count, VR:$dst))>;
  foreach Name = ["vslideup", "vslidedn"] in
    def : Pat<(T.VT (VectorIntrinsic<Name>.Value nxv16i1:$govern, T.VT:$dst,
                                                 timm:$count)),
              (T.VT (!cast<Instruction>(!toupper(Name)#"_imm_reg_"#Letter)
                         PR:$govern, timm:$count, VR:$dst))>;
}

foreach T = IntVectors in {
  defvar Size = "_b"#T.Width;
  def : Pat<(nxv16i1 (VectorIntrinsic<"ptrue"#Size>.Value)),
            (!cast<Instruction>("PTRUE_reg_"#T.Letter))>;
  foreach Name = ["phead", "ptail"] in
    def : Pat<(nxv16i1 (VectorIntrinsic<Name#Size>.Value i64:$count)),
              (!cast<Instruction>(!toupper(Name)#"_reg_reg_"#T.Letter)
                   GPR64:$count)>;
  foreach Name = ["pcount", "pfirst", "plast"] in
    def : Pat<(i64 (VectorIntrinsic<Name#Size>.Value nxv16i1:$src)),
              (!cast<Instruction>(!toupper(Name)#"_reg_reg_"#T.Letter)
                   PR:$src)>;
  if !ne(T.Width, 8) then
    foreach Name = ["ppacklo", "ppackhi"] in
      def : Pat<(nxv16i1 (VectorIntrinsic<Name#Size>.Value nxv16i1:$src)),
                (!cast<Instruction>(!toupper(Name)#"_reg_reg_"#T.Letter)
                     PR:$src)>;
  if !ne(T.Width, 64) then
    foreach Name = ["punpklo", "punpkhi"] in
      def : Pat<(nxv16i1 (VectorIntrinsic<Name#Size>.Value nxv16i1:$src)),
                (!cast<Instruction>(!toupper(Name)#"_reg_reg_"#T.Letter)
                     PR:$src)>;
  def : Pat<(nxv16i1 (VectorIntrinsic<"pperm"#Size>.Value nxv16i1:$dst,
                                                          T.VT:$index)),
            (!cast<Instruction>("PPERM_reg_reg_"#T.Letter)
                 VR:$index, PR:$dst)>;
  def : Pat<(nxv16i1 (VectorIntrinsic<"pslice"#Size>.Value
                          nxv16i1:$dst, nxv16i1:$src, timm:$count)),
            (!cast<Instruction>("PSLICE_imm_reg_"#T.Letter)
                 PR:$src, timm:$count, PR:$dst)>;
  foreach Name = ["pslideup", "pslidedn"] in
    def : Pat<(nxv16i1 (VectorIntrinsic<Name#Size>.Value nxv16i1:$dst,
                                                         timm:$count)),
              (!cast<Instruction>(!toupper(Name)#"_imm_reg_"#T.Letter)
                   timm:$count, PR:$dst)>;
  foreach Name = ["pziplo", "pziphi", "puziplo", "puziphi", "ptrnlo",
                  "ptrnhi"] in
    def : Pat<(nxv16i1 (VectorIntrinsic<Name#Size>.Value nxv16i1:$lhs,
                                                         nxv16i1:$rhs)),
              (!cast<Instruction>(!toupper(Name)#"_regs_"#T.Letter)
                   PR:$lhs, PR:$rhs)>;
}
