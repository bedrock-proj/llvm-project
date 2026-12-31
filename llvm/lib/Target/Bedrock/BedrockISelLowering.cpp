//===-- BedrockISelLowering.cpp - How Bedrock lowers operations -----------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "BedrockISelLowering.h"
#include "BedrockFrameLowering.h"
#include "Bedrock.h"
#include "BedrockCallingConv.h"
#include "BedrockMachineFunctionInfo.h"
#include "BedrockSubtarget.h"
#include "llvm/BinaryFormat/ELF.h"
#include "llvm/CodeGen/MachineFrameInfo.h"
#include "llvm/CodeGen/MachineJumpTableInfo.h"
#include "llvm/CodeGen/MachineRegisterInfo.h"
#include "llvm/CodeGen/SelectionDAG.h"
#include "llvm/IR/IRBuilder.h"
#include "llvm/IR/Instructions.h"
#include "llvm/IR/IntrinsicInst.h"
#include "llvm/IR/IntrinsicsBedrock.h"
#include "llvm/Support/KnownBits.h"
#include "llvm/Target/TargetMachine.h"

using namespace llvm;

#define DEBUG_TYPE "bedrock-lower"

#include "BedrockGenCallingConv.inc"

static constexpr MVT AllVectorTypes[] = {MVT::nxv16i8, MVT::nxv8i16,
                                         MVT::nxv4i32, MVT::nxv2i64,
                                         MVT::nxv4f32, MVT::nxv2f64,
                                         MVT::nxv2f32};

BedrockTargetLowering::BedrockTargetLowering(const TargetMachine &TM,
                                             const BedrockSubtarget &STI)
    : TargetLowering(TM, STI), Subtarget(STI) {
  addRegisterClass(MVT::i32, &Bedrock::GPR64RegClass);
  addRegisterClass(MVT::i64, &Bedrock::GPR64RegClass);
  addRegisterClass(MVT::f32, &Bedrock::FPR64RegClass);
  addRegisterClass(MVT::f64, &Bedrock::FPR64RegClass);
  if (STI.hasVECTOR()) {
    for (MVT VT : {MVT::nxv16i8, MVT::nxv8i16, MVT::nxv4i32, MVT::nxv2i64})
      addRegisterClass(VT, &Bedrock::VRRegClass);
    for (MVT VT : {MVT::nxv16i1, MVT::nxv8i1, MVT::nxv4i1, MVT::nxv2i1})
      addRegisterClass(VT, &Bedrock::PRRegClass);
  }
  // Without VECTORFP these only move.
  if (STI.hasVECTOR())
    for (MVT VT : {MVT::nxv8f16, MVT::nxv4f32, MVT::nxv2f64})
      addRegisterClass(VT, &Bedrock::VRRegClass);
  if (STI.hasVECTORFP())
    addRegisterClass(MVT::nxv2f32, &Bedrock::VRRegClass);
  computeRegisterProperties(STI.getRegisterInfo());
  setStackPointerRegisterToSaveRestore(Bedrock::SP);
  setBooleanContents(ZeroOrOneBooleanContent);
  setMinStackArgumentAlignment(Align(BedrockCABI::ArgumentSlot));

  for (MVT VT : {MVT::i32, MVT::i64}) {
    // A comparison and what uses its flags.
    setOperationAction({ISD::SETCC, ISD::SELECT_CC, ISD::BR_CC}, VT, Custom);
    setOperationAction(ISD::SELECT, VT, Expand);

    setOperationAction({ISD::CTPOP, ISD::CTLZ, ISD::CTTZ, ISD::PARITY,
                        ISD::BSWAP, ISD::BITREVERSE, ISD::ABS, ISD::ROTL,
                        ISD::ROTR, ISD::SMIN, ISD::SMAX, ISD::UMIN, ISD::UMAX,
                        ISD::CLMUL, ISD::SDIVREM, ISD::UDIVREM},
                       VT, Legal);
    setOperationAction({ISD::FSHL, ISD::FSHR}, VT, Custom);
    setOperationAction({ISD::SMUL_LOHI, ISD::UMUL_LOHI, ISD::SHL_PARTS,
                        ISD::SRA_PARTS, ISD::SRL_PARTS},
                       VT, Expand);
    setOperationAction(ISD::SIGN_EXTEND_INREG, VT, Legal);
    for (auto Ext : {ISD::EXTLOAD, ISD::SEXTLOAD, ISD::ZEXTLOAD})
      setLoadExtAction(Ext, VT, MVT::i1, Promote);
  }
  setOperationAction(ISD::SIGN_EXTEND_INREG, MVT::i1, Expand);
  setOperationAction({ISD::MULHS, ISD::MULHU}, MVT::i32, Expand);
  setOperationAction(ISD::CLMULH, MVT::i64, Legal);

  for (MVT VT : {MVT::f32, MVT::f64}) {
    setOperationAction({ISD::SETCC, ISD::SELECT_CC, ISD::BR_CC}, VT, Custom);
    setOperationAction(ISD::SELECT, VT, Expand);
    // No condition is less or greater, or equal or unordered.
    setCondCodeAction({ISD::SETONE, ISD::SETUEQ}, VT, Expand);
    setOperationAction({ISD::FMA, ISD::FREM, ISD::FCOPYSIGN, ISD::FSQRT,
                        ISD::FFLOOR, ISD::FCEIL, ISD::FTRUNC, ISD::FROUNDEVEN,
                        ISD::FRINT, ISD::FMINNUM, ISD::FMAXNUM,
                        ISD::FMINIMUMNUM, ISD::FMAXIMUMNUM},
                       VT, Legal);
    setOperationAction({ISD::FSIN, ISD::FCOS, ISD::FSINCOS, ISD::FPOW}, VT,
                       Expand);
    for (MVT Narrow : {MVT::f16, MVT::bf16, MVT::f32}) {
      setLoadExtAction(ISD::EXTLOAD, VT, Narrow, Expand);
      setTruncStoreAction(VT, Narrow, Expand);
    }
    setOperationAction({ISD::FP16_TO_FP, ISD::FP_TO_FP16, ISD::BF16_TO_FP,
                        ISD::FP_TO_BF16},
                       VT, Expand);
  }
  // An operation that reads the rounding mode or that sets a flag keeps its
  // place among the others in code that has access to them.
  IsStrictFPEnabled = true;
  setOperationAction({ISD::STRICT_FADD, ISD::STRICT_FSUB, ISD::STRICT_FMUL,
                      ISD::STRICT_FDIV, ISD::STRICT_FREM, ISD::STRICT_FMA,
                      ISD::STRICT_FSQRT, ISD::STRICT_FFLOOR, ISD::STRICT_FCEIL,
                      ISD::STRICT_FTRUNC, ISD::STRICT_FROUNDEVEN,
                      ISD::STRICT_FRINT, ISD::STRICT_FMINNUM,
                      ISD::STRICT_FMAXNUM},
                     {MVT::f32, MVT::f64}, Legal);
  setOperationAction({ISD::STRICT_FSETCC, ISD::STRICT_FSETCCS},
                     {MVT::f32, MVT::f64}, Custom);
  setOperationAction({ISD::STRICT_FP_TO_SINT, ISD::STRICT_FP_TO_UINT,
                      ISD::STRICT_SINT_TO_FP, ISD::STRICT_UINT_TO_FP},
                     {MVT::i32, MVT::i64}, Legal);
  setOperationAction(ISD::STRICT_FP_ROUND, MVT::f32, Legal);
  setOperationAction(ISD::STRICT_FP_EXTEND, MVT::f64, Legal);

  setOperationAction({ISD::FP_TO_SINT_SAT, ISD::FP_TO_UINT_SAT},
                     {MVT::i32, MVT::i64}, Custom);

  // The halves of an __int128.
  setOperationAction({ISD::ADDC, ISD::ADDE, ISD::SUBC, ISD::SUBE}, MVT::i64,
                     Custom);

  setOperationAction({ISD::BRCOND, ISD::BR_JT}, MVT::Other, Expand);
  setOperationAction(ISD::INTRINSIC_W_CHAIN, MVT::Other, Custom);

  setOperationAction({ISD::GlobalAddress, ISD::ExternalSymbol,
                      ISD::BlockAddress, ISD::ConstantPool, ISD::JumpTable,
                      ISD::GlobalTLSAddress},
                     MVT::i64, Custom);
  setOperationAction(ISD::DYNAMIC_STACKALLOC, MVT::i64, Custom);
  setOperationAction(ISD::GET_ROUNDING, MVT::i32, Custom);
  setOperationAction({ISD::STACKSAVE, ISD::STACKRESTORE}, MVT::Other, Expand);
  setOperationAction(ISD::VASTART, MVT::Other, Custom);
  setOperationAction({ISD::VAARG, ISD::VACOPY, ISD::VAEND}, MVT::Other, Expand);
  setOperationAction(ISD::ATOMIC_FENCE, MVT::Other, Custom);
  setOperationAction({ISD::READCYCLECOUNTER, ISD::READSTEADYCOUNTER}, MVT::i64,
                     Legal);
  setOperationAction({ISD::TRAP, ISD::DEBUGTRAP}, MVT::Other, Legal);

  setMaxAtomicSizeInBitsSupported(64);
  if (STI.hasVECTOR())
    setVectorActions();
}

void BedrockTargetLowering::setVectorActions() {
  setOperationAction(ISD::VSCALE, MVT::i64, Legal);
  setOperationAction(ISD::VSCALE, MVT::i32, Custom);
  setOperationAction(ISD::INTRINSIC_WO_CHAIN, MVT::Other, Custom);

  static constexpr MVT Integers[] = {MVT::nxv16i8, MVT::nxv8i16, MVT::nxv4i32,
                                     MVT::nxv2i64};
  static constexpr MVT Floats[] = {MVT::nxv4f32, MVT::nxv2f64, MVT::nxv2f32};
  static constexpr MVT Predicates[] = {MVT::nxv16i1, MVT::nxv8i1, MVT::nxv4i1,
                                       MVT::nxv2i1};
  // Nothing that is not here has an instruction.
  auto Start = [&](MVT VT) {
    for (unsigned Op = 0; Op != ISD::BUILTIN_OP_END; ++Op)
      if (Op != ISD::BITCAST && Op != ISD::UNDEF && Op != ISD::POISON &&
          Op != ISD::FREEZE && Op != ISD::CopyFromReg && Op != ISD::CopyToReg)
        setOperationAction(Op, VT, Expand);
    setOperationAction({ISD::LOAD, ISD::STORE, ISD::VSELECT, ISD::SETCC}, VT,
                       Legal);
    setOperationAction({ISD::SELECT, ISD::SPLAT_VECTOR, ISD::CONCAT_VECTORS,
                        ISD::EXTRACT_SUBVECTOR, ISD::EXTRACT_VECTOR_ELT},
                       VT, Custom);
  };

  for (MVT VT : Predicates) {
    Start(VT);
    // The memory of a shorter predicate has fewer bits than the register.
    if (VT != MVT::nxv16i1)
      setOperationAction({ISD::LOAD, ISD::STORE}, VT, Expand);
    setOperationAction({ISD::AND, ISD::OR, ISD::XOR}, VT, Legal);
    setOperationAction({ISD::SETCC, ISD::TRUNCATE, ISD::GET_ACTIVE_LANE_MASK,
                        ISD::VECTOR_REVERSE, ISD::VECTOR_INTERLEAVE,
                        ISD::VECTOR_DEINTERLEAVE,
                        ISD::VECREDUCE_ADD, ISD::VECREDUCE_AND,
                        ISD::VECREDUCE_OR, ISD::VECREDUCE_XOR,
                        ISD::VECREDUCE_SMIN, ISD::VECREDUCE_SMAX,
                        ISD::VECREDUCE_UMIN, ISD::VECREDUCE_UMAX},
                       VT, Custom);
    setOperationAction({ISD::SINT_TO_FP, ISD::UINT_TO_FP, ISD::FP_TO_SINT,
                        ISD::FP_TO_UINT},
                       VT, Custom);
  }

  for (MVT VT : Integers) {
    Start(VT);
    setOperationAction({ISD::ADD, ISD::SUB, ISD::MUL, ISD::MULHS, ISD::MULHU,
                        ISD::AND, ISD::OR, ISD::XOR, ISD::SMIN, ISD::UMIN,
                        ISD::SMAX, ISD::UMAX, ISD::SHL, ISD::SRL, ISD::SRA,
                        ISD::ROTL, ISD::ROTR, ISD::ABS, ISD::CTPOP, ISD::CTLZ,
                        ISD::CTTZ, ISD::INSERT_VECTOR_ELT,
                        ISD::EXTRACT_VECTOR_ELT},
                       VT, Legal);
    setOperationAction({ISD::VECREDUCE_ADD, ISD::VECREDUCE_AND,
                        ISD::VECREDUCE_OR, ISD::VECREDUCE_XOR,
                        ISD::VECREDUCE_SMIN, ISD::VECREDUCE_SMAX,
                        ISD::VECREDUCE_UMIN, ISD::VECREDUCE_UMAX},
                       VT, Legal);
    if (VT != MVT::nxv16i8)
      setOperationAction(ISD::BSWAP, VT, Legal);
    setOperationAction(ISD::STEP_VECTOR, VT, Legal);
    setOperationAction({ISD::SIGN_EXTEND, ISD::ZERO_EXTEND, ISD::ANY_EXTEND},
                       VT, Custom);
  }
  setTargetDAGCombine({ISD::AND, ISD::INTRINSIC_W_CHAIN, ISD::INTRINSIC_VOID,
                       ISD::SPLAT_VECTOR});
  // The type is that of the elements that the extension starts from.
  setOperationAction(ISD::SIGN_EXTEND_INREG,
                     {MVT::nxv8i8, MVT::nxv4i8, MVT::nxv4i16, MVT::nxv2i8,
                      MVT::nxv2i16, MVT::nxv2i32},
                     Legal);
  // A half of a vector, whose elements the type legalizer makes wider.
  setOperationAction({ISD::EXTRACT_SUBVECTOR, ISD::CONCAT_VECTORS},
                     {MVT::nxv8i8, MVT::nxv4i16, MVT::nxv2i32}, Custom);

  // A vector of a type that only moves is a vector of integers.
  auto OnlyMoves = [&](MVT VT) {
    for (unsigned Op = 0; Op != ISD::BUILTIN_OP_END; ++Op)
      setOperationAction(Op, VT, Expand);
    setOperationAction({ISD::BITCAST, ISD::UNDEF, ISD::POISON, ISD::FREEZE}, VT,
                       Legal);
    for (unsigned Op : {ISD::LOAD, ISD::STORE, ISD::SELECT, ISD::VSELECT})
      setOperationPromotedToType(Op, VT, VT.changeVectorElementTypeToInteger());
  };
  OnlyMoves(MVT::nxv8f16);
  if (!Subtarget.hasVECTORFP()) {
    OnlyMoves(MVT::nxv4f32);
    OnlyMoves(MVT::nxv2f64);
  }

  if (Subtarget.hasVECTORFP()) {
    for (MVT VT : Floats) {
      Start(VT);
      setOperationAction({ISD::FADD, ISD::FSUB, ISD::FMUL, ISD::FDIV, ISD::FMA,
                          ISD::FNEG, ISD::FABS, ISD::FSQRT, ISD::FFLOOR,
                          ISD::FCEIL, ISD::FTRUNC, ISD::FROUNDEVEN, ISD::FRINT,
                          ISD::FMINNUM, ISD::FMAXNUM, ISD::FMINIMUMNUM,
                          ISD::FMAXIMUMNUM, ISD::FCOPYSIGN,
                          ISD::INSERT_VECTOR_ELT, ISD::EXTRACT_VECTOR_ELT,
                          ISD::VECREDUCE_FADD, ISD::VECREDUCE_SEQ_FADD,
                          ISD::VECREDUCE_FMIN, ISD::VECREDUCE_FMAX},
                         VT, Legal);
    }
    for (MVT VT : {MVT::nxv4i32, MVT::nxv2i64}) {
      setOperationAction({ISD::FP_TO_SINT, ISD::FP_TO_UINT}, VT, Legal);
      setOperationAction({ISD::FP_TO_SINT_SAT, ISD::FP_TO_UINT_SAT}, VT,
                         Custom);
      setOperationAction({ISD::SINT_TO_FP, ISD::UINT_TO_FP}, VT, Legal);
    }
    setOperationAction({ISD::SINT_TO_FP, ISD::UINT_TO_FP}, Floats, Legal);
    setOperationAction(ISD::FP_EXTEND, MVT::nxv2f64, Legal);
    setOperationAction(ISD::FP_ROUND, MVT::nxv2f32, Legal);
    // Each float is in a 64-bit container, and not in memory.
    setOperationAction({ISD::LOAD, ISD::STORE, ISD::BITCAST,
                        ISD::EXTRACT_VECTOR_ELT, ISD::INSERT_VECTOR_ELT},
                       MVT::nxv2f32, Custom);
    setOperationAction(ISD::BITCAST, MVT::nxv2i32, Custom);
  }

  for (MVT VT : AllVectorTypes) {
    setOperationAction({ISD::MLOAD, ISD::MSTORE}, VT, Custom);
    setOperationAction({ISD::VECTOR_REVERSE, ISD::VECTOR_INTERLEAVE,
                        ISD::VECTOR_DEINTERLEAVE, ISD::VECTOR_SPLICE_LEFT,
                        ISD::VECTOR_SPLICE_RIGHT},
                       VT, Custom);
    for (MVT Memory : MVT::scalable_vector_valuetypes()) {
      if (Memory.getVectorElementCount() != VT.getVectorElementCount() ||
          Memory.getScalarSizeInBits() >= VT.getScalarSizeInBits())
        continue;
      LegalizeAction Action =
          (VT.isInteger() && Memory.isInteger() &&
           Memory.getVectorElementType() != MVT::i1) ||
                  (VT == MVT::nxv2f64 && Memory == MVT::nxv2f32)
              ? Custom
              : Expand;
      setLoadExtAction({ISD::EXTLOAD, ISD::SEXTLOAD, ISD::ZEXTLOAD}, VT, Memory,
                       Action);
      setTruncStoreAction(VT, Memory, Action);
    }
  }
}

//===----------------------------------------------------------------------===//
// Types, costs and addresses.
//===----------------------------------------------------------------------===//

EVT BedrockTargetLowering::getSetCCResultType(const DataLayout &DL,
                                              LLVMContext &Context,
                                              EVT VT) const {
  if (!VT.isVector())
    return MVT::i32;
  return VT.isScalableVector() ? VT.changeElementType(Context, MVT::i1)
                               : VT.changeVectorElementTypeToInteger();
}

bool BedrockTargetLowering::isTruncateFree(Type *From, Type *To) const {
  return From->isIntegerTy() && To->isIntegerTy() &&
         From->getPrimitiveSizeInBits() > To->getPrimitiveSizeInBits();
}

bool BedrockTargetLowering::isTruncateFree(EVT From, EVT To) const {
  return From.isScalarInteger() && To.isScalarInteger() &&
         From.getFixedSizeInBits() > To.getFixedSizeInBits();
}

bool BedrockTargetLowering::isLegalAddressingMode(const DataLayout &DL,
                                                  const AddrMode &AM, Type *Ty,
                                                  unsigned AddrSpace,
                                                  Instruction *I) const {
  if (AM.BaseGV || AM.ScalableOffset || !isInt<32>(AM.BaseOffs))
    return false;
  if (AM.Scale == 0 || (AM.Scale == 1 && !AM.HasBaseReg))
    return true;
  // An index counts accesses.
  return Ty->isSized() && !DL.getTypeAllocSize(Ty).isScalable() &&
         isPowerOf2_64(DL.getTypeAllocSize(Ty)) &&
         DL.getTypeAllocSize(Ty) <= 8 &&
         AM.Scale == int64_t(DL.getTypeAllocSize(Ty).getFixedValue());
}

bool BedrockTargetLowering::allowsMisalignedMemoryAccesses(
    EVT VT, unsigned AddrSpace, Align Alignment, MachineMemOperand::Flags Flags,
    unsigned *Fast) const {
  // Only MMIO and atomic accesses need alignment.
  if (Fast)
    *Fast = 1;
  return VT.isScalarInteger() || VT == MVT::f32 || VT == MVT::f64 ||
         VT.isScalableVector();
}

bool BedrockTargetLowering::isFPImmLegal(const APFloat &Imm, EVT VT,
                                         bool ForCodeSize) const {
  return VT == MVT::f32 || VT == MVT::f64;
}

bool BedrockTargetLowering::isFMAFasterThanFMulAndFAdd(
    const MachineFunction &MF, EVT VT) const {
  return VT.getScalarType() == MVT::f32 || VT.getScalarType() == MVT::f64;
}

unsigned BedrockTargetLowering::getJumpTableEncoding() const {
  return MachineJumpTableInfo::EK_LabelDifference32;
}

void BedrockTargetLowering::computeKnownBitsForTargetNode(
    const SDValue Op, KnownBits &Known, const APInt &DemandedElts,
    const SelectionDAG &DAG, unsigned Depth) const {
  Known.resetAll();
  if (Op.getOpcode() == BedrockISD::SETCC)
    Known.Zero.setBitsFrom(1);
}

bool BedrockTargetLowering::canCreateUndefOrPoisonForTargetNode(
    SDValue Op, const APInt &DemandedElts, const SelectionDAG &DAG,
    bool PoisonOnly, bool ConsiderFlags, unsigned Depth) const {
  switch (Op.getOpcode()) {
  // Each predicate has a number, so a freeze does not hide it from its test.
  case BedrockISD::PCOUNT:
  case BedrockISD::PFIRST:
    return false;
  }
  return TargetLowering::canCreateUndefOrPoisonForTargetNode(
      Op, DemandedElts, DAG, PoisonOnly, ConsiderFlags, Depth);
}

namespace {
/// How code gets the address of a symbol.
struct SymbolAccess {
  enum { Absolute, PCRelative, GOT } Way;
  /// If the field has 64 bits.
  bool IsWide;
};
} // namespace

/// GV is null for code, and for data that is next to code.
static SymbolAccess getSymbolAccess(const TargetMachine &TM,
                                    const GlobalValue *GV) {
  CodeModel::Model CM = TM.getCodeModel();
  bool IsLarge = CM == CodeModel::Large;
  bool IsFarData =
      CM == CodeModel::Medium && GV && !GV->getValueType()->isFunctionTy();
  if (TM.isPositionIndependent()) {
    if (GV && (!GV->isDSOLocal() || IsFarData))
      return {SymbolAccess::GOT, IsLarge};
    return {SymbolAccess::PCRelative, IsLarge};
  }
  if (CM == CodeModel::Tiny)
    return {SymbolAccess::Absolute, false};
  // In the kernel model, only what this file defines is known to be near.
  if (IsLarge || IsFarData ||
      (CM == CodeModel::Kernel && GV && GV->isDeclarationForLinker()))
    return {SymbolAccess::Absolute, true};
  return {SymbolAccess::PCRelative, false};
}

bool BedrockTargetLowering::isOffsetFoldingLegal(
    const GlobalAddressSDNode *GA) const {
  return !GA->getGlobal()->isThreadLocal() &&
         getSymbolAccess(getTargetMachine(), GA->getGlobal()).Way !=
             SymbolAccess::GOT;
}

/// The target node for the symbol of Op, with a target flag.
static SDValue getTargetSymbol(SDValue Op, SelectionDAG &DAG, unsigned Flag) {
  SDLoc DL(Op);
  EVT VT = Op.getValueType();
  if (auto *N = dyn_cast<GlobalAddressSDNode>(Op))
    return DAG.getTargetGlobalAddress(N->getGlobal(), DL, VT, N->getOffset(),
                                      Flag);
  if (auto *N = dyn_cast<ExternalSymbolSDNode>(Op))
    return DAG.getTargetExternalSymbol(N->getSymbol(), VT, Flag);
  if (auto *N = dyn_cast<BlockAddressSDNode>(Op))
    return DAG.getTargetBlockAddress(N->getBlockAddress(), VT, N->getOffset(),
                                     Flag);
  if (auto *N = dyn_cast<ConstantPoolSDNode>(Op))
    return DAG.getTargetConstantPool(N->getConstVal(), VT, N->getAlign(),
                                     N->getOffset(), Flag);
  return DAG.getTargetJumpTable(cast<JumpTableSDNode>(Op)->getIndex(), VT,
                                Flag);
}

SDValue BedrockTargetLowering::lowerSymbol(SDValue Op,
                                           SelectionDAG &DAG) const {
  SDLoc DL(Op);
  const TargetMachine &TM = getTargetMachine();
  auto *GA = dyn_cast<GlobalAddressSDNode>(Op);
  SymbolAccess Access = getSymbolAccess(TM, GA ? GA->getGlobal() : nullptr);
  // The offset of an access that never runs can be of any size. One that may
  // not fit beside the symbol is added after it.
  if (GA && !Access.IsWide && !isInt<25>(GA->getOffset()))
    return DAG.getNode(
        ISD::ADD, DL, MVT::i64,
        lowerSymbol(DAG.getGlobalAddress(GA->getGlobal(), DL, MVT::i64), DAG),
        DAG.getConstant(GA->getOffset(), DL, MVT::i64));
  // Nothing says where a function of the runtime library is.
  if (isa<ExternalSymbolSDNode>(Op)) {
    if (TM.isPositionIndependent())
      Access.Way = SymbolAccess::GOT;
    else if (TM.getCodeModel() == CodeModel::Kernel)
      Access = {SymbolAccess::Absolute, true};
  }

  switch (Access.Way) {
  case SymbolAccess::Absolute:
    return Access.IsWide
               ? DAG.getNode(BedrockISD::ABS64, DL, MVT::i64,
                             getTargetSymbol(Op, DAG, ELF::R_BEDROCK_IMM64))
               : DAG.getNode(BedrockISD::ABS32, DL, MVT::i64,
                             getTargetSymbol(Op, DAG, ELF::R_BEDROCK_NONE));
  case SymbolAccess::PCRelative:
    return DAG.getNode(
        BedrockISD::PCREL, DL, MVT::i64,
        getTargetSymbol(Op, DAG,
                        Access.IsWide ? ELF::R_BEDROCK_PCREL64
                                      : ELF::R_BEDROCK_NONE));
  case SymbolAccess::GOT:
    assert((!GA || GA->getOffset() == 0) && "an offset in a GOT access");
    SDValue Entry = DAG.getNode(
        BedrockISD::PCREL, DL, MVT::i64,
        getTargetSymbol(Op, DAG,
                        Access.IsWide ? ELF::R_BEDROCK_GOTPCREL64
                                      : ELF::R_BEDROCK_GOTPCREL32S));
    return DAG.getLoad(MVT::i64, DL, DAG.getEntryNode(), Entry,
                       MachinePointerInfo::getGOT(DAG.getMachineFunction()),
                       Align(8),
                       MachineMemOperand::MODereferenceable |
                           MachineMemOperand::MOInvariant);
  }
  llvm_unreachable("unknown access");
}

SDValue BedrockTargetLowering::lowerThreadLocal(SDValue Op,
                                                SelectionDAG &DAG) const {
  auto *GA = cast<GlobalAddressSDNode>(Op);
  SDLoc DL(Op);
  bool IsWide = getTargetMachine().getCodeModel() == CodeModel::Large;
  assert(GA->getOffset() == 0 && "an offset in a thread-local access");

  if (getTargetMachine().getTLSModel(GA->getGlobal()) == TLSModel::LocalExec)
    return DAG.getNode(
        BedrockISD::TLS_OFFSET, DL, MVT::i64,
        getTargetSymbol(Op, DAG,
                        IsWide ? ELF::R_BEDROCK_TLS_OFFSET64
                               : ELF::R_BEDROCK_TLS_OFFSET32S));

  // The linker decides how to get the offset, and changes the descriptor and
  // the call together.
  DAG.getMachineFunction().getFrameInfo().setHasCalls(true);
  uint64_t CallBytes = BedrockCABI::ReturnAddress;
  SDValue Chain =
      DAG.getCALLSEQ_START(DAG.getEntryNode(), CallBytes, 0, DL);
  SDValue Symbol = getTargetSymbol(
      Op, DAG, IsWide ? ELF::R_BEDROCK_TLSDESC_GOTPCREL64
                      : ELF::R_BEDROCK_TLSDESC_GOTPCREL32S);
  Chain = DAG.getNode(BedrockISD::TLSDESC_CALL, DL,
                      DAG.getVTList(MVT::Other, MVT::Glue), Chain, Symbol,
                      Chain.getValue(1));
  Chain = DAG.getCALLSEQ_END(Chain, CallBytes, 0, Chain.getValue(1), DL);
  SDValue Offset = DAG.getCopyFromReg(Chain, DL, Bedrock::R0, MVT::i64,
                                      Chain.getValue(1));
  return DAG.getNode(BedrockISD::TLS_ADDRESS, DL, MVT::i64, Offset);
}

//===----------------------------------------------------------------------===//
// Atomic operations.
//===----------------------------------------------------------------------===//

bool BedrockTargetLowering::shouldInsertFencesForAtomic(
    const Instruction *I) const {
  // CMPXCHG and the FETCH instructions have an order. MOV has none.
  return isa<LoadInst, StoreInst>(I);
}

namespace {
enum class AtomicAccess { LOAD, STORE, THREAD_FENCE };
enum class AtomicStep { ACCESS, INSTRUCTION };
enum class AtomicStrategy {
  ALIGNED_ACCESS,
  INSTRUCTION,
  COMPARE_EXCHANGE_LOOP,
};
} // namespace

/// If the C ABI puts a fence before (or after) an access with this order.
static bool hasFence(AtomicOrdering Ordering, AtomicAccess Access,
                     bool IsBefore) {
  auto IsOrder = [&](StringRef Name) {
    return Name == StringSwitch<StringRef>(toIRString(Ordering))
                       .Case("acquire", "ACQUIRE")
                       .Case("release", "RELEASE")
                       .Case("acq_rel", "ACQ_REL")
                       .Case("seq_cst", "SEQ_CST")
                       .Default("RELAXED");
  };
  bool SeenAccess = false;
#define BEDROCK_C_MEMORY_ORDER_STEP(ORDER, ACCESS_NAME, INDEX, STEP, NAME)     \
  if (IsOrder(#ORDER) && Access == AtomicAccess::ACCESS_NAME) {                \
    if (AtomicStep::STEP == AtomicStep::ACCESS)                                \
      SeenAccess = true;                                                       \
    else if (SeenAccess != IsBefore)                                           \
      return true;                                                             \
  }
#include "llvm/TargetParser/BedrockGenCABI.inc"
#undef BEDROCK_C_MEMORY_ORDER_STEP
  return false;
}

static AtomicAccess getAtomicAccess(const Instruction *I) {
  return isa<LoadInst>(I) ? AtomicAccess::LOAD : AtomicAccess::STORE;
}

Instruction *BedrockTargetLowering::emitLeadingFence(IRBuilderBase &Builder,
                                                     Instruction *Inst,
                                                     AtomicOrdering Ord) const {
  if (!hasFence(Ord, getAtomicAccess(Inst), /*IsBefore=*/true))
    return nullptr;
  return Builder.CreateFence(AtomicOrdering::SequentiallyConsistent);
}

Instruction *
BedrockTargetLowering::emitTrailingFence(IRBuilderBase &Builder,
                                         Instruction *Inst,
                                         AtomicOrdering Ord) const {
  if (!hasFence(Ord, getAtomicAccess(Inst), /*IsBefore=*/false))
    return nullptr;
  return Builder.CreateFence(AtomicOrdering::SequentiallyConsistent);
}

TargetLowering::AtomicExpansionKind
BedrockTargetLowering::shouldExpandAtomicRMWInIR(AtomicRMWInst *RMW) const {
  StringRef Name;
  switch (RMW->getOperation()) {
  case AtomicRMWInst::Xchg:
    Name = "EXCHANGE";
    break;
  case AtomicRMWInst::Add:
    Name = "FETCH_ADD";
    break;
  case AtomicRMWInst::Sub:
    Name = "FETCH_SUB";
    break;
  case AtomicRMWInst::And:
    Name = "FETCH_AND";
    break;
  case AtomicRMWInst::Or:
    Name = "FETCH_OR";
    break;
  case AtomicRMWInst::Xor:
    Name = "FETCH_XOR";
    break;
  default:
    break;
  }
#define BEDROCK_C_ATOMIC_LOWERING(OPERATION, STRATEGY)                         \
  if (Name == #OPERATION)                                                      \
    return AtomicStrategy::STRATEGY == AtomicStrategy::INSTRUCTION             \
               ? AtomicExpansionKind::None                                     \
               : AtomicExpansionKind::CmpXChg;
#include "llvm/TargetParser/BedrockGenCABI.inc"
#undef BEDROCK_C_ATOMIC_LOWERING
  // The C ABI has no other operation.
  return AtomicExpansionKind::CmpXChg;
}

//===----------------------------------------------------------------------===//
// Inline assembly.
//===----------------------------------------------------------------------===//

BedrockTargetLowering::ConstraintType
BedrockTargetLowering::getConstraintType(StringRef Constraint) const {
  if (Constraint == "f")
    return C_RegisterClass;
  return TargetLowering::getConstraintType(Constraint);
}

std::pair<unsigned, const TargetRegisterClass *>
BedrockTargetLowering::getRegForInlineAsmConstraint(
    const TargetRegisterInfo *TRI, StringRef Constraint, MVT VT) const {
  if (Constraint == "r" && (VT == MVT::Other || VT.getSizeInBits() <= 64))
    return {0U, &Bedrock::GPR64RegClass};
  if (Constraint == "f" && VT == MVT::f32)
    return {0U, &Bedrock::FPR32RegClass};
  if (Constraint == "f" && (VT == MVT::Other || VT == MVT::f64))
    return {0U, &Bedrock::FPR64RegClass};
  return TargetLowering::getRegForInlineAsmConstraint(TRI, Constraint, VT);
}

//===----------------------------------------------------------------------===//
// Operations.
//===----------------------------------------------------------------------===//

static BedrockMC::CondCode getCondCode(ISD::CondCode CC) {
  switch (CC) {
  case ISD::SETEQ:
    return BedrockMC::COND_EQ;
  case ISD::SETNE:
    return BedrockMC::COND_NE;
  case ISD::SETLT:
    return BedrockMC::COND_LT;
  case ISD::SETLE:
    return BedrockMC::COND_LE;
  case ISD::SETGT:
    return BedrockMC::COND_GT;
  case ISD::SETGE:
    return BedrockMC::COND_GE;
  case ISD::SETULT:
    return BedrockMC::COND_ULT;
  case ISD::SETULE:
    return BedrockMC::COND_ULE;
  case ISD::SETUGT:
    return BedrockMC::COND_UGT;
  case ISD::SETUGE:
    return BedrockMC::COND_UGE;
  default:
    llvm_unreachable("not an integer condition");
  }
}

/// The condition after FCMP or FQCMP. An unordered result sets V alone, less sets C and
/// N, and equal sets Z.
static BedrockMC::CondCode getFloatCondCode(ISD::CondCode CC) {
  switch (CC) {
  case ISD::SETOEQ:
  case ISD::SETEQ:
    return BedrockMC::COND_EQ;
  case ISD::SETUNE:
  case ISD::SETNE:
    return BedrockMC::COND_NE;
  case ISD::SETOLT:
  case ISD::SETLT:
    return BedrockMC::COND_ULT;
  case ISD::SETOLE:
  case ISD::SETLE:
    return BedrockMC::COND_ULE;
  case ISD::SETOGT:
  case ISD::SETGT:
    return BedrockMC::COND_GT;
  case ISD::SETOGE:
  case ISD::SETGE:
    return BedrockMC::COND_GE;
  case ISD::SETULT:
    return BedrockMC::COND_LT;
  case ISD::SETULE:
    return BedrockMC::COND_LE;
  case ISD::SETUGT:
    return BedrockMC::COND_UGT;
  case ISD::SETUGE:
    return BedrockMC::COND_UGE;
  case ISD::SETUO:
    return BedrockMC::COND_VS;
  case ISD::SETO:
    return BedrockMC::COND_VC;
  default:
    llvm_unreachable("not a floating-point condition");
  }
}

/// The operands of FCMP or FQCMP in the order that it takes them, and the condition.
static BedrockMC::CondCode orderFloatOperands(SDValue &LHS, SDValue &RHS,
                                              ISD::CondCode CC) {
  // An immediate or memory can only be on the right.
  auto IsOperand = [](SDValue V) {
    return isa<ConstantFPSDNode>(V) ||
           (ISD::isNormalLoad(V.getNode()) && V.hasOneUse());
  };
  if (IsOperand(LHS) && !IsOperand(RHS)) {
    std::swap(LHS, RHS);
    CC = ISD::getSetCCSwappedOperands(CC);
  }
  return getFloatCondCode(CC);
}

/// Whether each bit of a predicate that is not at an element of its type is 0.
static bool hasOnlyElementBits(SDValue V) {
  // Each bit is an element.
  if (V.getValueType() == MVT::nxv16i1)
    return true;
  switch (V.getOpcode()) {
  case ISD::SETCC: {
    // Each element of this type is the low half of a container, and a
    // comparison can also write the bit of the other half.
    EVT VT = V.getOperand(0).getValueType();
    return VT.getScalarType() != MVT::i1 && VT != MVT::nxv2f32;
  }
  case ISD::AND:
    return hasOnlyElementBits(V.getOperand(0)) ||
           hasOnlyElementBits(V.getOperand(1));
  case ISD::OR:
    return hasOnlyElementBits(V.getOperand(0)) &&
           hasOnlyElementBits(V.getOperand(1));
  default:
    return false;
  }
}

/// PTEST for a test that no element of a predicate is 1.
static std::pair<SDValue, SDValue> getPredicateTest(SDValue Value, bool IsNone,
                                                    const SDLoc &DL,
                                                    SelectionDAG &DAG) {
  EVT VT = Value.getValueType();
  auto Test = [&](SDValue Govern, SDValue Src, BedrockMC::CondCode None,
                  BedrockMC::CondCode Some) -> std::pair<SDValue, SDValue> {
    return {DAG.getNode(BedrockISD::PTEST, DL, MVT::Glue, Govern, Src),
            DAG.getTargetConstant(IsNone ? None : Some, DL, MVT::i32)};
  };
  auto GetElements = [&] {
    static const unsigned Opcodes[] = {
        Bedrock::PTRUE_reg_Q, Bedrock::PTRUE_reg_L, Bedrock::PTRUE_reg_W,
        Bedrock::PTRUE_reg_B};
    unsigned Index = Log2_32(VT.getVectorMinNumElements()) - 1;
    return SDValue(DAG.getMachineNode(Opcodes[Index], DL, VT), 0);
  };
  // None of the elements that are not in Src is in Govern, so all are in Src.
  auto GetInverted = [](SDValue V) {
    return V.getOpcode() == ISD::XOR &&
                   ISD::isConstantSplatVectorAllOnes(V.getOperand(1).getNode())
               ? V.getOperand(0)
               : SDValue();
  };
  if (SDValue Src = GetInverted(Value)) {
    // An element that one side does not select can have any value in the other.
    if (Src.getOpcode() == ISD::OR)
      for (unsigned I : {0, 1}) {
        SDValue Unselected = Src.getOperand(I), Govern;
        if (Unselected.getOpcode() == ISD::SETCC &&
            hasOnlyElementBits(Unselected)) {
          EVT From = Unselected.getOperand(0).getValueType();
          ISD::CondCode CC =
              cast<CondCodeSDNode>(Unselected.getOperand(2))->get();
          Govern = DAG.getSetCC(DL, VT, Unselected.getOperand(0),
                                Unselected.getOperand(1),
                                ISD::getSetCCInverse(CC, From));
        } else if (SDValue Mask = GetInverted(Unselected);
                   Mask && hasOnlyElementBits(Mask)) {
          Govern = Mask;
        }
        if (Govern)
          return Test(Govern, Src.getOperand(1 - I), BedrockMC::COND_ULT,
                      BedrockMC::COND_UGE);
      }
    return Test(GetElements(), Src, BedrockMC::COND_ULT, BedrockMC::COND_UGE);
  }
  if (Value.getOpcode() == ISD::AND)
    for (unsigned I : {0, 1}) {
      SDValue Govern = Value.getOperand(I), Src = Value.getOperand(1 - I);
      if (!hasOnlyElementBits(Govern))
        continue;
      if (SDValue Inverted = GetInverted(Src))
        return Test(Govern, Inverted, BedrockMC::COND_ULT,
                    BedrockMC::COND_UGE);
      return Test(Govern, Src, BedrockMC::COND_EQ, BedrockMC::COND_NE);
    }
  return Test(hasOnlyElementBits(Value) ? Value : GetElements(), Value,
              BedrockMC::COND_EQ, BedrockMC::COND_NE);
}

/// A comparison, which gives glue, and the condition to test after it.
static std::pair<SDValue, SDValue> getCompare(SDValue LHS, SDValue RHS,
                                              SDValue Cond, const SDLoc &DL,
                                              SelectionDAG &DAG) {
  ISD::CondCode CC = cast<CondCodeSDNode>(Cond)->get();
  if (LHS.getValueType().isFloatingPoint()) {
    BedrockMC::CondCode Condition = orderFloatOperands(LHS, RHS, CC);
    return {DAG.getNode(BedrockISD::FQCMP, DL, MVT::Glue, LHS, RHS),
            DAG.getTargetConstant(Condition, DL, MVT::i32)};
  }
  // An immediate can only be on the right.
  if (isa<ConstantSDNode>(LHS) && !isa<ConstantSDNode>(RHS)) {
    std::swap(LHS, RHS);
    CC = ISD::getSetCCSwappedOperands(CC);
  }
  if (LHS.getOpcode() == BedrockISD::PCOUNT && isNullConstant(RHS) &&
      (CC == ISD::SETEQ || CC == ISD::SETNE))
    return getPredicateTest(LHS.getOperand(0), CC == ISD::SETEQ, DL, DAG);
  return {DAG.getNode(BedrockISD::CMP, DL, MVT::Glue, LHS, RHS),
          DAG.getTargetConstant(getCondCode(CC), DL, MVT::i32)};
}

SDValue BedrockTargetLowering::lowerFunnelShift(SDValue Op,
                                                SelectionDAG &DAG) const {
  auto *Amount = dyn_cast<ConstantSDNode>(Op.getOperand(2));
  if (!Amount)
    return SDValue();
  SDLoc DL(Op);
  unsigned Width = Op.getValueSizeInBits();
  unsigned Count = Amount->getAPIntValue().urem(Width);
  bool IsLeft = Op.getOpcode() == ISD::FSHL;
  if (Count == 0)
    return Op.getOperand(IsLeft ? 0 : 1);
  return DAG.getNode(BedrockISD::EXTRACT, DL, Op.getValueType(),
                     Op.getOperand(0), Op.getOperand(1),
                     DAG.getTargetConstant(IsLeft ? Width - Count : Count, DL,
                                           MVT::i64));
}

SDValue BedrockTargetLowering::lowerDynamicAlloca(SDValue Op,
                                                  SelectionDAG &DAG) const {
  SDLoc DL(Op);
  uint64_t Alignment = std::max<uint64_t>(BedrockCABI::EntryAlignment,
                                          Op.getConstantOperandVal(2));
  SDValue SP =
      DAG.getCopyFromReg(Op.getOperand(0), DL, Bedrock::SP, MVT::i64);
  SDValue Result =
      DAG.getNode(ISD::SUB, DL, MVT::i64, SP, Op.getOperand(1));
  Result = DAG.getNode(ISD::AND, DL, MVT::i64, Result,
                       DAG.getSignedConstant(-Alignment, DL, MVT::i64));
  SDValue Chain = DAG.getCopyToReg(SP.getValue(1), DL, Bedrock::SP, Result);
  return DAG.getMergeValues({Result, Chain}, DL);
}

SDValue BedrockTargetLowering::lowerVAStart(SDValue Op,
                                            SelectionDAG &DAG) const {
  auto FI = DAG.getMachineFunction()
                .getInfo<BedrockMachineFunctionInfo>()
                ->VarArgsFrameIndex;
  if (!FI)
    report_fatal_error("va_start in a function without unnamed arguments");
  return DAG.getStore(
      Op.getOperand(0), SDLoc(Op), DAG.getFrameIndex(*FI, MVT::i64),
      Op.getOperand(1),
      MachinePointerInfo(cast<SrcValueSDNode>(Op.getOperand(2))->getValue()));
}

//===----------------------------------------------------------------------===//
// Vectors.
//===----------------------------------------------------------------------===//

/// The type of the elements of VT in a predicate.
static EVT getPredicateType(EVT VT, SelectionDAG &DAG) {
  return VT.changeElementType(*DAG.getContext(), MVT::i1);
}

/// The type of a vector register with elements of so many bytes.
static MVT getIntegerVector(unsigned Bytes) {
  return MVT::getScalableVectorVT(MVT::getIntegerVT(8 * Bytes), 16 / Bytes);
}

/// The integers of the containers that hold the elements of a vector.
static SDValue toContainers(SDValue Value, const SDLoc &DL, SelectionDAG &DAG) {
  EVT VT = Value.getValueType();
  if (VT == MVT::nxv2f32)
    return DAG.getNode(BedrockISD::REINTERPRET, DL, MVT::nxv2i64, Value);
  return DAG.getBitcast(getIntegerVector(16 / VT.getVectorMinNumElements()),
                        Value);
}

static SDValue fromContainers(SDValue Value, EVT VT, const SDLoc &DL,
                              SelectionDAG &DAG) {
  if (VT == MVT::nxv2f32)
    return DAG.getNode(BedrockISD::REINTERPRET, DL, VT, Value);
  return DAG.getBitcast(VT, Value);
}

/// One of ZIPLO, ZIPHI, UZIPLO and UZIPHI on elements of so many bytes.
static SDValue getZip(unsigned Opcode, unsigned Bytes, SDValue First,
                      SDValue Second, const SDLoc &DL, SelectionDAG &DAG) {
  MVT VT = getIntegerVector(Bytes);
  return DAG.getNode(Opcode, DL, VT, DAG.getBitcast(VT, First),
                     DAG.getBitcast(VT, Second));
}

/// The predicate with the elements of Mask first, for elements of so many
/// bytes. The others are 0.
static SDValue packPredicate(SDValue Mask, unsigned Bytes, const SDLoc &DL,
                             SelectionDAG &DAG) {
  EVT VT = Mask.getValueType();
  while (VT.getVectorMinNumElements() != 16 / Bytes) {
    EVT Next = VT.getDoubleNumVectorElementsVT(*DAG.getContext());
    Mask = DAG.getNode(ISD::CONCAT_VECTORS, DL, Next, Mask,
                       DAG.getConstant(0, DL, VT));
    VT = Next;
  }
  return Mask;
}

/// The memory of the elements that an access to N may use.
static MachineMemOperand *getMemoryOfElements(const MemSDNode *N,
                                              SelectionDAG &DAG) {
  const MachineMemOperand *MMO = N->getMemOperand();
  return DAG.getMachineFunction().getMachineMemOperand(
      MMO->getPointerInfo(), MMO->getFlags(),
      LocationSize::beforeOrAfterPointer(), MMO->getBaseAlign(),
      MMO->getAAInfo());
}

/// A load of elements that are narrower in memory gets them at the start of a
/// vector, and spreads them.
SDValue BedrockTargetLowering::lowerVectorLoad(SDValue Op,
                                               SelectionDAG &DAG) const {
  SDLoc DL(Op);
  auto *N = cast<MemSDNode>(Op);
  EVT VT = Op.getValueType();
  EVT PredicateVT = getPredicateType(VT, DAG);
  SDValue Mask = DAG.getConstant(1, DL, PredicateVT), Rest;
  ISD::LoadExtType Extension;
  if (auto *Masked = dyn_cast<MaskedLoadSDNode>(N)) {
    if (Masked->isExpandingLoad())
      report_fatal_error("Bedrock has no expanding load");
    Mask = Masked->getMask();
    Rest = Masked->getPassThru();
    Extension = Masked->getExtensionType();
    if (Rest.isUndef() || ISD::isConstantSplatVectorAllZeros(Rest.getNode()))
      Rest = SDValue();
  } else {
    Extension = cast<LoadSDNode>(N)->getExtensionType();
  }
  if (VT == MVT::nxv2f64 && Extension != ISD::NON_EXTLOAD) {
    SDValue Load = lowerVectorLoad(
        DAG.getMaskedLoad(
            MVT::nxv2f32, DL, N->getChain(), N->getBasePtr(),
            DAG.getUNDEF(MVT::i64), Mask, DAG.getUNDEF(MVT::nxv2f32),
            MVT::nxv2f32, N->getMemOperand(), ISD::UNINDEXED,
            ISD::NON_EXTLOAD),
        DAG);
    SDValue Value = DAG.getNode(ISD::FP_EXTEND, DL, VT, Load);
    if (Rest)
      Value = DAG.getNode(ISD::VSELECT, DL, VT, Mask, Value, Rest);
    return DAG.getMergeValues({Value, Load.getValue(1)}, DL);
  }
  if (VT == MVT::nxv2f32) {
    SDValue Load = lowerVectorLoad(
        DAG.getMaskedLoad(
            MVT::nxv2i64, DL, N->getChain(), N->getBasePtr(),
            DAG.getUNDEF(MVT::i64), Mask, DAG.getUNDEF(MVT::nxv2i64),
            MVT::nxv2i32, N->getMemOperand(), ISD::UNINDEXED, ISD::EXTLOAD),
        DAG);
    SDValue Value = fromContainers(Load, VT, DL, DAG);
    if (Rest)
      Value = DAG.getNode(ISD::VSELECT, DL, VT, Mask, Value, Rest);
    return DAG.getMergeValues({Value, Load.getValue(1)}, DL);
  }
  if (Extension == ISD::NON_EXTLOAD)
    return Op;

  EVT MemoryVT = N->getMemoryVT();
  unsigned Bytes = MemoryVT.getScalarSizeInBits() / 8;
  MVT LoadVT = getIntegerVector(Bytes);
  SDValue Load = DAG.getMaskedLoad(
      LoadVT, DL, N->getChain(), N->getBasePtr(), DAG.getUNDEF(MVT::i64),
      packPredicate(Mask, Bytes, DL, DAG), DAG.getConstant(0, DL, LoadVT),
      LoadVT, getMemoryOfElements(N, DAG), ISD::UNINDEXED, ISD::NON_EXTLOAD);
  SDValue Chain = Load.getValue(1), Value = Load;
  for (unsigned Step = Bytes; Step != VT.getScalarSizeInBits() / 8; Step *= 2)
    Value = getZip(BedrockISD::ZIPLO, Step, Value,
                   DAG.getConstant(0, DL, getIntegerVector(Step)), DL, DAG);
  Value = DAG.getBitcast(VT, Value);
  if (Extension == ISD::SEXTLOAD)
    Value = DAG.getNode(ISD::SIGN_EXTEND_INREG, DL, VT, Value,
                        DAG.getValueType(MemoryVT));
  if (Rest)
    Value = DAG.getNode(ISD::VSELECT, DL, VT, Mask, Value, Rest);
  return DAG.getMergeValues({Value, Chain}, DL);
}

/// A store to narrower elements gathers them at the start of a vector.
SDValue BedrockTargetLowering::lowerVectorStore(SDValue Op,
                                                SelectionDAG &DAG) const {
  SDLoc DL(Op);
  auto *N = cast<MemSDNode>(Op);
  SDValue Value, Mask;
  bool IsTruncating;
  if (auto *Masked = dyn_cast<MaskedStoreSDNode>(N)) {
    if (Masked->isCompressingStore())
      report_fatal_error("Bedrock has no compressing store");
    Value = Masked->getValue();
    Mask = Masked->getMask();
    IsTruncating = Masked->isTruncatingStore();
  } else {
    Value = cast<StoreSDNode>(N)->getValue();
    Mask = DAG.getConstant(1, DL, getPredicateType(Value.getValueType(), DAG));
    IsTruncating = cast<StoreSDNode>(N)->isTruncatingStore();
  }
  if (IsTruncating && Value.getValueType() == MVT::nxv2f64)
    Value = DAG.getNode(ISD::FP_ROUND, DL, MVT::nxv2f32, Value,
                        DAG.getIntPtrConstant(0, DL, /*isTarget=*/true));
  if (Value.getValueType() == MVT::nxv2f32)
    Value = toContainers(Value, DL, DAG);
  else if (!IsTruncating)
    return Op;

  unsigned Bytes = N->getMemoryVT().getScalarSizeInBits() / 8;
  for (unsigned Step = Value.getScalarValueSizeInBits() / 16; Step >= Bytes;
       Step /= 2)
    Value = getZip(BedrockISD::UZIPLO, Step, Value, Value, DL, DAG);
  return DAG.getMaskedStore(
      N->getChain(), DL, Value, N->getBasePtr(), DAG.getUNDEF(MVT::i64),
      packPredicate(Mask, Bytes, DL, DAG), Value.getValueType(),
      getMemoryOfElements(N, DAG), ISD::UNINDEXED);
}

/// One of ZIPLO, ZIPHI, UZIPLO and UZIPHI on vectors or predicates of any type.
static SDValue getZipOfElements(unsigned Opcode, SDValue First, SDValue Second,
                                const SDLoc &DL, SelectionDAG &DAG) {
  EVT VT = First.getValueType();
  if (VT.getVectorElementType() == MVT::i1)
    return DAG.getNode(Opcode, DL, VT, First, Second);
  return fromContainers(getZip(Opcode, 16 / VT.getVectorMinNumElements(),
                               toContainers(First, DL, DAG),
                               toContainers(Second, DL, DAG), DL, DAG),
                        VT, DL, DAG);
}

/// The first elements of all vectors, then the second ones, and so on. The
/// vectors with even numbers and those with odd ones go together first.
static SmallVector<SDValue> interleaveParts(ArrayRef<SDValue> Parts, const SDLoc &DL,
                                       SelectionDAG &DAG) {
  if (Parts.size() == 1)
    return {Parts[0]};
  SmallVector<SDValue> Even, Odd, Result;
  for (unsigned I = 0; I != Parts.size(); I += 2) {
    Even.push_back(Parts[I]);
    Odd.push_back(Parts[I + 1]);
  }
  Even = interleaveParts(Even, DL, DAG);
  Odd = interleaveParts(Odd, DL, DAG);
  for (auto [First, Second] : zip(Even, Odd))
    for (unsigned Opcode : {BedrockISD::ZIPLO, BedrockISD::ZIPHI})
      Result.push_back(getZipOfElements(Opcode, First, Second, DL, DAG));
  return Result;
}

/// The inverse of interleaveParts.
static SmallVector<SDValue> deinterleaveParts(ArrayRef<SDValue> Parts,
                                         const SDLoc &DL, SelectionDAG &DAG) {
  if (Parts.size() == 1)
    return {Parts[0]};
  SmallVector<SDValue> Even, Odd, Result;
  for (unsigned I = 0; I != Parts.size(); I += 2) {
    Even.push_back(getZipOfElements(BedrockISD::UZIPLO, Parts[I], Parts[I + 1],
                                    DL, DAG));
    Odd.push_back(getZipOfElements(BedrockISD::UZIPHI, Parts[I], Parts[I + 1],
                                   DL, DAG));
  }
  Even = deinterleaveParts(Even, DL, DAG);
  Odd = deinterleaveParts(Odd, DL, DAG);
  for (auto [First, Second] : zip(Even, Odd)) {
    Result.push_back(First);
    Result.push_back(Second);
  }
  return Result;
}

static SDValue lowerInterleaveOfThree(SDValue Op, SelectionDAG &DAG);

SDValue BedrockTargetLowering::lowerVector(SDValue Op,
                                           SelectionDAG &DAG) const {
  SDLoc DL(Op);
  EVT VT = Op.getValueType();
  bool IsPredicate = VT.getScalarType() == MVT::i1;
  switch (Op.getOpcode()) {
  case ISD::LOAD:
  case ISD::MLOAD:
    return lowerVectorLoad(Op, DAG);
  case ISD::STORE:
  case ISD::MSTORE:
    return lowerVectorStore(Op, DAG);

  // The other type has 32-bit integers, and becomes 64-bit integers.
  case ISD::BITCAST: {
    SDValue Value = Op.getOperand(0);
    if (VT != MVT::nxv2f32 || Value.getValueType() != MVT::nxv2i32)
      return SDValue();
    return fromContainers(
        DAG.getNode(ISD::ANY_EXTEND, DL, MVT::nxv2i64, Value), VT, DL, DAG);
  }
  case ISD::SINT_TO_FP:
  case ISD::UINT_TO_FP:
    if (Op.getOperand(0).getValueType().getScalarType() != MVT::i1)
      return Op;
    return DAG.getNode(
        ISD::VSELECT, DL, VT, Op.getOperand(0),
        DAG.getConstantFP(Op.getOpcode() == ISD::SINT_TO_FP ? -1.0 : 1.0, DL,
                          VT),
        DAG.getConstantFP(0.0, DL, VT));
  case ISD::FP_TO_SINT:
  case ISD::FP_TO_UINT:
    if (!IsPredicate)
      return Op;
    return DAG.getNode(
        ISD::TRUNCATE, DL, VT,
        DAG.getNode(Op.getOpcode(), DL,
                    getIntegerVector(16 / VT.getVectorMinNumElements()),
                    Op.getOperand(0)));
  case ISD::INSERT_VECTOR_ELT: {
    if (VT != MVT::nxv2f32)
      return Op;
    SDValue Index = DAG.getNode(ISD::SHL, DL, MVT::i64, Op.getOperand(2),
                                DAG.getConstant(1, DL, MVT::i64));
    SDValue Vector = DAG.getNode(BedrockISD::REINTERPRET, DL, MVT::nxv4f32,
                                 Op.getOperand(0));
    return DAG.getNode(BedrockISD::REINTERPRET, DL, VT,
                       DAG.getNode(ISD::INSERT_VECTOR_ELT, DL, MVT::nxv4f32,
                                   Vector, Op.getOperand(1), Index));
  }

  case ISD::SPLAT_VECTOR: {
    if (!IsPredicate || isa<ConstantSDNode>(Op.getOperand(0)))
      return Op;
    MVT IntVT = getIntegerVector(16 / VT.getVectorMinNumElements());
    MVT Element = IntVT == MVT::nxv2i64 ? MVT::i64 : MVT::i32;
    SDValue Bit = DAG.getNode(
        ISD::AND, DL, Element,
        DAG.getAnyExtOrTrunc(Op.getOperand(0), DL, Element),
        DAG.getConstant(1, DL, Element));
    return DAG.getSetCC(DL, VT, DAG.getNode(ISD::SPLAT_VECTOR, DL, IntVT, Bit),
                        DAG.getConstant(0, DL, IntVT), ISD::SETNE);
  }
  // An i1 becomes all of an element.
  case ISD::SIGN_EXTEND:
  case ISD::ZERO_EXTEND:
  case ISD::ANY_EXTEND:
    if (Op.getOperand(0).getValueType().getScalarType() != MVT::i1)
      return SDValue();
    return DAG.getNode(
        ISD::VSELECT, DL, VT, Op.getOperand(0),
        DAG.getSignedConstant(Op.getOpcode() == ISD::SIGN_EXTEND ? -1 : 1, DL,
                              VT),
        DAG.getConstant(0, DL, VT));
  case ISD::TRUNCATE: {
    SDValue Value = Op.getOperand(0);
    EVT From = Value.getValueType();
    if (!IsPredicate || !isTypeLegal(From))
      return SDValue();
    return DAG.getSetCC(DL, VT,
                        DAG.getNode(ISD::AND, DL, From, Value,
                                    DAG.getConstant(1, DL, From)),
                        DAG.getConstant(0, DL, From), ISD::SETNE);
  }

  case ISD::SETCC: {
    if (Op.getOperand(0).getValueType().getScalarType() != MVT::i1)
      return Op;
    // Only equality is left for predicates.
    SDValue Differ = DAG.getNode(ISD::XOR, DL, VT, Op.getOperand(0),
                                 Op.getOperand(1));
    switch (cast<CondCodeSDNode>(Op.getOperand(2))->get()) {
    case ISD::SETNE:
      return Differ;
    case ISD::SETEQ:
      return DAG.getNOT(DL, Differ, VT);
    default:
      return SDValue();
    }
  }
  // The number of ones in a predicate gives each reduction of it.
  case ISD::VECREDUCE_ADD:
  case ISD::VECREDUCE_XOR:
  case ISD::VECREDUCE_OR:
  case ISD::VECREDUCE_UMAX:
  case ISD::VECREDUCE_SMIN:
  case ISD::VECREDUCE_AND:
  case ISD::VECREDUCE_UMIN:
  case ISD::VECREDUCE_SMAX: {
    SDValue Value = Op.getOperand(0);
    EVT From = Value.getValueType();
    if (From.getScalarType() != MVT::i1)
      return Op;
    unsigned Opcode = Op.getOpcode();
    if (Opcode == ISD::VECREDUCE_ADD || Opcode == ISD::VECREDUCE_XOR)
      return DAG.getAnyExtOrTrunc(
          DAG.getNode(BedrockISD::PCOUNT, DL, MVT::i64, Value), DL, VT);
    bool IsAll = Opcode == ISD::VECREDUCE_AND ||
                 Opcode == ISD::VECREDUCE_UMIN || Opcode == ISD::VECREDUCE_SMAX;
    if (IsAll)
      Value = DAG.getNOT(DL, Value, From);
    return DAG.getAnyExtOrTrunc(
        DAG.getSetCC(DL, MVT::i32,
                     DAG.getNode(BedrockISD::PCOUNT, DL, MVT::i64, Value),
                     DAG.getConstant(0, DL, MVT::i64),
                     IsAll ? ISD::SETEQ : ISD::SETNE),
        DL, VT);
  }

  // PFIRST gives -1 where no element is active, and this the number of them.
  case ISD::INTRINSIC_WO_CHAIN: {
    if (Op.getConstantOperandVal(0) != Intrinsic::experimental_cttz_elts)
      return Op;
    SDValue Mask = Op.getOperand(1);
    SDValue First = DAG.getNode(BedrockISD::PFIRST, DL, MVT::i64, Mask);
    if (Op.getConstantOperandVal(2) == 0)
      First = DAG.getNode(
          ISD::UMIN, DL, MVT::i64, First,
          DAG.getElementCount(DL, MVT::i64,
                              Mask.getValueType().getVectorElementCount()));
    return DAG.getAnyExtOrTrunc(First, DL, VT);
  }

  // Element I is active when I is less than the number of elements that remain.
  case ISD::GET_ACTIVE_LANE_MASK: {
    MVT IntVT = getIntegerVector(16 / VT.getVectorMinNumElements());
    MVT Element = IntVT == MVT::nxv2i64 ? MVT::i64 : MVT::i32;
    SDValue Remain = DAG.getNode(
        ISD::USUBSAT, DL, MVT::i64,
        DAG.getZExtOrTrunc(Op.getOperand(1), DL, MVT::i64),
        DAG.getZExtOrTrunc(Op.getOperand(0), DL, MVT::i64));
    SDValue Count = DAG.getElementCount(DL, MVT::i64,
                                        VT.getVectorElementCount());
    Remain = DAG.getNode(ISD::UMIN, DL, MVT::i64, Remain, Count);
    SDValue Index = DAG.getStepVector(DL, IntVT);
    auto Splat = [&](SDValue Value) {
      return DAG.getNode(ISD::SPLAT_VECTOR, DL, IntVT,
                         DAG.getAnyExtOrTrunc(Value, DL, Element));
    };
    if (IntVT != MVT::nxv16i8)
      return DAG.getSetCC(DL, VT, Index, Splat(Remain), ISD::SETULT);
    // A byte does not hold 256, the most elements that there can be.
    SDValue Some = DAG.getSetCC(DL, MVT::i32, Remain,
                                DAG.getConstant(0, DL, MVT::i64), ISD::SETNE);
    SDValue Last = DAG.getNode(ISD::SUB, DL, MVT::i64, Remain,
                               DAG.getConstant(1, DL, MVT::i64));
    return DAG.getNode(ISD::AND, DL, VT,
                       DAG.getNode(ISD::SPLAT_VECTOR, DL, VT, Some),
                       DAG.getSetCC(DL, VT, Index, Splat(Last), ISD::SETULE));
  }
  case ISD::SELECT: {
    SDValue Control = DAG.getNode(ISD::SPLAT_VECTOR, DL,
                                  getPredicateType(VT, DAG), Op.getOperand(0));
    return DAG.getNode(ISD::VSELECT, DL, VT, Control, Op.getOperand(1),
                       Op.getOperand(2));
  }

  case ISD::EXTRACT_VECTOR_ELT: {
    EVT From = Op.getOperand(0).getValueType();
    if (From == MVT::nxv2f32)
      return DAG.getNode(
          ISD::EXTRACT_VECTOR_ELT, DL, VT,
          DAG.getNode(BedrockISD::REINTERPRET, DL, MVT::nxv4f32,
                      Op.getOperand(0)),
          DAG.getNode(ISD::SHL, DL, MVT::i64, Op.getOperand(1),
                      DAG.getConstant(1, DL, MVT::i64)));
    if (From.getScalarType() != MVT::i1)
      return Op;
    MVT IntVT = getIntegerVector(16 / From.getVectorMinNumElements());
    MVT Element = IntVT == MVT::nxv2i64 ? MVT::i64 : MVT::i32;
    SDValue Wide = DAG.getNode(ISD::ZERO_EXTEND, DL, IntVT, Op.getOperand(0));
    return DAG.getAnyExtOrTrunc(
        DAG.getNode(ISD::EXTRACT_VECTOR_ELT, DL, Element, Wide,
                    Op.getOperand(1)),
        DL, VT);
  }

  case ISD::EXTRACT_SUBVECTOR: {
    EVT From = Op.getOperand(0).getValueType();
    // A pattern has a half of a predicate.
    if (IsPredicate && From.getVectorMinNumElements() ==
                           2 * VT.getVectorMinNumElements())
      return Op;
    if (VT == MVT::nxv2f32 && From == MVT::nxv4f32) {
      SDValue Value = Op.getOperand(0);
      SDValue Zip = getZip(Op.getConstantOperandVal(1) == 0 ? BedrockISD::ZIPLO
                                                            : BedrockISD::ZIPHI,
                           4, Value, Value, DL, DAG);
      return fromContainers(DAG.getBitcast(MVT::nxv2i64, Zip), VT, DL, DAG);
    }
    return SDValue();
  }
  case ISD::CONCAT_VECTORS: {
    // The halves are concatenations too.
    if (unsigned Count = Op.getNumOperands(); Count > 2) {
      EVT Half = VT.getHalfNumVectorElementsVT(*DAG.getContext());
      ArrayRef<SDUse> Parts = Op->ops();
      SDValue Low = DAG.getNode(ISD::CONCAT_VECTORS, DL, Half,
                                Parts.take_front(Count / 2));
      SDValue High = DAG.getNode(ISD::CONCAT_VECTORS, DL, Half,
                                 Parts.drop_front(Count / 2));
      return DAG.getNode(ISD::CONCAT_VECTORS, DL, VT, Low, High);
    }
    if (IsPredicate)
      return Op;
    EVT HalfVT = Op.getOperand(0).getValueType();
    if (HalfVT == MVT::nxv2f32)
      return DAG.getBitcast(
          VT, getZip(BedrockISD::UZIPLO, 4,
                     toContainers(Op.getOperand(0), DL, DAG),
                     toContainers(Op.getOperand(1), DL, DAG), DL, DAG));
    if (!HalfVT.isInteger() || !isTypeLegal(VT))
      return SDValue();
    MVT WideVT = getIntegerVector(VT.getScalarSizeInBits() / 4);
    auto Widen = [&](SDValue Half) {
      return DAG.getNode(ISD::ANY_EXTEND, DL, WideVT, Half);
    };
    return getZip(BedrockISD::UZIPLO, VT.getScalarSizeInBits() / 8,
                  Widen(Op.getOperand(0)), Widen(Op.getOperand(1)), DL, DAG);
  }

  // Element I gets element Count - 1 - I.
  case ISD::VECTOR_REVERSE: {
    MVT IntVT = getIntegerVector(16 / VT.getVectorMinNumElements());
    MVT Element = IntVT == MVT::nxv2i64 ? MVT::i64 : MVT::i32;
    SDValue Last = DAG.getNode(
        ISD::SUB, DL, Element,
        DAG.getZExtOrTrunc(
            DAG.getElementCount(DL, MVT::i64, VT.getVectorElementCount()), DL,
            Element),
        DAG.getConstant(1, DL, Element));
    SDValue Index = DAG.getNode(
        ISD::SUB, DL, IntVT, DAG.getNode(ISD::SPLAT_VECTOR, DL, IntVT, Last),
        DAG.getStepVector(DL, IntVT));
    if (VT.getVectorElementType() == MVT::i1)
      return DAG.getNode(BedrockISD::PPERM, DL, VT, Op.getOperand(0), Index);
    return fromContainers(
        DAG.getNode(BedrockISD::PERM, DL, IntVT,
                    toContainers(Op.getOperand(0), DL, DAG), Index),
        VT, DL, DAG);
  }
  // The first elements come from the end of the first vector, whose length is not
  // a constant, and the others are the second one moved up.
  case ISD::VECTOR_SPLICE_RIGHT: {
    auto *Count = dyn_cast<ConstantSDNode>(Op.getOperand(2));
    if (!Count || Count->getZExtValue() > 63 || IsPredicate)
      return SDValue();
    MVT IntVT = getIntegerVector(16 / VT.getVectorMinNumElements());
    MVT Element = IntVT == MVT::nxv2i64 ? MVT::i64 : MVT::i32;
    SDValue Step = DAG.getStepVector(DL, IntVT);
    SDValue First = DAG.getNode(
        ISD::SUB, DL, MVT::i64,
        DAG.getElementCount(DL, MVT::i64, VT.getVectorElementCount()),
        DAG.getConstant(Count->getZExtValue(), DL, MVT::i64));
    SDValue Index = DAG.getNode(
        ISD::ADD, DL, IntVT, Step,
        DAG.getNode(ISD::SPLAT_VECTOR, DL, IntVT,
                    DAG.getAnyExtOrTrunc(First, DL, Element)));
    SDValue Low = DAG.getNode(BedrockISD::PERM, DL, IntVT,
                              toContainers(Op.getOperand(0), DL, DAG), Index);
    SDValue High = DAG.getNode(
        BedrockISD::SLIDEUP, DL, IntVT, toContainers(Op.getOperand(1), DL, DAG),
        DAG.getTargetConstant(Count->getZExtValue(), DL, MVT::i64));
    SDValue IsLow =
        DAG.getSetCC(DL, getPredicateType(VT, DAG), Step,
                     DAG.getConstant(Count->getZExtValue(), DL, IntVT),
                     ISD::SETULT);
    return fromContainers(
        DAG.getNode(ISD::VSELECT, DL, IntVT, IsLow, Low, High), VT, DL, DAG);
  }
  case ISD::VECTOR_SPLICE_LEFT: {
    auto *Count = dyn_cast<ConstantSDNode>(Op.getOperand(2));
    if (!Count || Count->getZExtValue() > 63 || IsPredicate)
      return SDValue();
    MVT IntVT = getIntegerVector(16 / VT.getVectorMinNumElements());
    return fromContainers(
        DAG.getNode(BedrockISD::SLICE, DL, IntVT,
                    toContainers(Op.getOperand(0), DL, DAG),
                    toContainers(Op.getOperand(1), DL, DAG),
                    DAG.getTargetConstant(Count->getZExtValue(), DL, MVT::i64)),
        VT, DL, DAG);
  }

  case ISD::VECTOR_INTERLEAVE:
  case ISD::VECTOR_DEINTERLEAVE: {
    SmallVector<SDValue> Parts(Op->op_values());
    if (Parts.size() == 3)
      return lowerInterleaveOfThree(Op, DAG);
    if (!isPowerOf2_32(Parts.size()))
      return SDValue();
    if (Op.getOpcode() == ISD::VECTOR_INTERLEAVE)
      Parts = interleaveParts(Parts, DL, DAG);
    else
      Parts = deinterleaveParts(Parts, DL, DAG);
    return DAG.getMergeValues(Parts, DL);
  }
  default:
    return SDValue();
  }
}

/// The addresses of the elements of a gather or scatter.
struct ElementAddresses {
  unsigned Opcode;
  SDValue Base;
  SDValue Offset; // The stride, or the vector of the indices.

  ElementAddresses getUpperHalf(EVT HalfVT, const SDLoc &DL, SelectionDAG &DAG) {
    ElementAddresses Upper = *this;
    if (Offset.getValueType().isVector()) {
      std::tie(Offset, Upper.Offset) = DAG.SplitVector(Offset, DL);
      return Upper;
    }
    SDValue Count = DAG.getElementCount(DL, MVT::i64,
                                        HalfVT.getVectorElementCount());
    Upper.Base =
        DAG.getNode(ISD::ADD, DL, MVT::i64, Base,
                    DAG.getNode(ISD::MUL, DL, MVT::i64, Offset, Count));
    return Upper;
  }
};

/// The integers of a vector, with no space between them.
static SDValue packElements(SDValue Value, const SDLoc &DL, SelectionDAG &DAG) {
  EVT VT = Value.getValueType();
  unsigned Bytes = VT.getScalarSizeInBits() / 8;
  unsigned Container = 16 / VT.getVectorMinNumElements();
  if (VT.isInteger() && Container != Bytes)
    Value = DAG.getNode(ISD::ANY_EXTEND, DL, getIntegerVector(Container), Value);
  Value = toContainers(Value, DL, DAG);
  for (unsigned Step = Container / 2; Step >= Bytes; Step /= 2)
    Value = getZip(BedrockISD::UZIPLO, Step, Value, Value, DL, DAG);
  return DAG.getBitcast(getIntegerVector(Bytes), Value);
}

/// The inverse of packElements.
static SDValue unpackElements(SDValue Value, EVT VT, const SDLoc &DL,
                              SelectionDAG &DAG) {
  unsigned Container = 16 / VT.getVectorMinNumElements();
  for (unsigned Step = VT.getScalarSizeInBits() / 8; Step != Container;
       Step *= 2)
    Value = getZip(BedrockISD::ZIPLO, Step, Value,
                   DAG.getConstant(0, DL, getIntegerVector(Step)), DL, DAG);
  Value = DAG.getBitcast(getIntegerVector(Container), Value);
  if (VT.isInteger())
    return DAG.getNode(ISD::TRUNCATE, DL, VT, Value);
  return fromContainers(Value, VT, DL, DAG);
}

/// The address of the structures of the upper half of the vectors, when each of
/// the Count vectors of a structure has the type HalfVT in the lower half.
static SDValue getUpperStructures(SDValue Address, EVT HalfVT, unsigned Count,
                                  const SDLoc &DL, SelectionDAG &DAG) {
  uint64_t Bytes = HalfVT.getStoreSize().getKnownMinValue() * Count;
  return DAG.getNode(ISD::ADD, DL, MVT::i64, Address,
                     DAG.getVScale(DL, MVT::i64, APInt(64, Bytes)));
}

/// Loads Count vectors of any type, with 0 in the elements that Mask does not
/// have. Returns them with the chain after them.
static SmallVector<SDValue> loadStructures(EVT VT, unsigned Count,
                                           SDValue Address, SDValue Mask,
                                           SDValue Chain,
                                           MachineMemOperand *MMO,
                                           const SDLoc &DL, SelectionDAG &DAG) {
  unsigned Bytes = VT.getScalarSizeInBits() / 8;
  if (VT.getVectorMinNumElements() * Bytes > 16) {
    EVT HalfVT = VT.getHalfNumVectorElementsVT(*DAG.getContext());
    auto [LowMask, HighMask] = DAG.SplitVector(Mask, DL);
    SmallVector<SDValue> Low =
        loadStructures(HalfVT, Count, Address, LowMask, Chain, MMO, DL, DAG);
    SmallVector<SDValue> High = loadStructures(
        HalfVT, Count, getUpperStructures(Address, HalfVT, Count, DL, DAG),
        HighMask, Chain, MMO, DL, DAG);
    SmallVector<SDValue> Result;
    for (unsigned I = 0; I != Count; ++I)
      Result.push_back(
          DAG.getNode(ISD::CONCAT_VECTORS, DL, VT, Low[I], High[I]));
    Result.push_back(DAG.getNode(ISD::TokenFactor, DL, MVT::Other, Low[Count],
                                 High[Count]));
    return Result;
  }
  static constexpr unsigned Opcodes[] = {BedrockISD::LOAD_STRUCTURES2,
                                         BedrockISD::LOAD_STRUCTURES3,
                                         BedrockISD::LOAD_STRUCTURES4};
  MVT PackedVT = getIntegerVector(Bytes);
  SmallVector<EVT> Types(Count, PackedVT);
  Types.push_back(MVT::Other);
  SDValue Load = DAG.getMemIntrinsicNode(
      Opcodes[Count - 2], DL, DAG.getVTList(Types),
      {Chain, Address, packPredicate(Mask, Bytes, DL, DAG)}, PackedVT, MMO);
  SmallVector<SDValue> Result;
  for (unsigned I = 0; I != Count; ++I)
    Result.push_back(unpackElements(Load.getValue(I), VT, DL, DAG));
  Result.push_back(Load.getValue(Count));
  return Result;
}

/// Stores the elements of the vectors that Mask has. Returns the chain.
static SDValue storeStructures(ArrayRef<SDValue> Vectors, SDValue Address,
                               SDValue Mask, SDValue Chain,
                               MachineMemOperand *MMO, const SDLoc &DL,
                               SelectionDAG &DAG) {
  EVT VT = Vectors[0].getValueType();
  unsigned Count = Vectors.size(), Bytes = VT.getScalarSizeInBits() / 8;
  if (VT.getVectorMinNumElements() * Bytes > 16) {
    EVT HalfVT = VT.getHalfNumVectorElementsVT(*DAG.getContext());
    auto [LowMask, HighMask] = DAG.SplitVector(Mask, DL);
    SmallVector<SDValue> Low, High;
    for (SDValue Vector : Vectors) {
      auto [First, Second] = DAG.SplitVector(Vector, DL);
      Low.push_back(First);
      High.push_back(Second);
    }
    SDValue LowChain =
        storeStructures(Low, Address, LowMask, Chain, MMO, DL, DAG);
    SDValue HighChain = storeStructures(
        High, getUpperStructures(Address, HalfVT, Count, DL, DAG), HighMask,
        Chain, MMO, DL, DAG);
    return DAG.getNode(ISD::TokenFactor, DL, MVT::Other, LowChain, HighChain);
  }
  static constexpr unsigned Opcodes[] = {BedrockISD::STORE_STRUCTURES2,
                                         BedrockISD::STORE_STRUCTURES3,
                                         BedrockISD::STORE_STRUCTURES4};
  SmallVector<SDValue> Ops = {Chain, Address,
                              packPredicate(Mask, Bytes, DL, DAG)};
  for (SDValue Vector : Vectors)
    Ops.push_back(packElements(Vector, DL, DAG));
  return DAG.getMemIntrinsicNode(Opcodes[Count - 2], DL,
                                 DAG.getVTList(MVT::Other), Ops,
                                 getIntegerVector(Bytes), MMO);
}

/// An interleave or a deinterleave of three vectors goes through the stack, and
/// one of predicates through integers.
static SDValue lowerInterleaveOfThree(SDValue Op, SelectionDAG &DAG) {
  SDLoc DL(Op);
  EVT VT = Op.getValueType();
  MVT WideVT = getIntegerVector(16 / VT.getVectorMinNumElements());
  bool IsPredicate = VT.getVectorElementType() == MVT::i1;
  SmallVector<SDValue> Parts, Result;
  for (SDValue Part : Op->op_values())
    Parts.push_back(IsPredicate
                        ? DAG.getNode(ISD::SIGN_EXTEND, DL, WideVT, Part)
                        : toContainers(Part, DL, DAG));

  MachineFunction &MF = DAG.getMachineFunction();
  SDValue Slot = DAG.CreateStackTemporary(TypeSize::getScalable(48), Align(16));
  auto Pointer = MachinePointerInfo::getFixedStack(
      MF, cast<FrameIndexSDNode>(Slot)->getIndex());
  auto GetPart = [&](unsigned I) {
    return I ? DAG.getNode(ISD::ADD, DL, MVT::i64, Slot,
                           DAG.getVScale(DL, MVT::i64, APInt(64, 16 * I)))
             : Slot;
  };
  MachinePointerInfo Stack(Pointer.getAddrSpace());
  auto GetMemory = [&](MachineMemOperand::Flags Flags) {
    return MF.getMachineMemOperand(
        Pointer, Flags, LocationSize::beforeOrAfterPointer(), Align(16));
  };
  SDValue All = DAG.getConstant(1, DL, WideVT.changeVectorElementType(MVT::i1));
  SDValue Chain = DAG.getEntryNode();
  if (Op.getOpcode() == ISD::VECTOR_INTERLEAVE) {
    Chain = storeStructures(Parts, Slot, All, Chain,
                            GetMemory(MachineMemOperand::MOStore), DL, DAG);
    for (unsigned I = 0; I != 3; ++I)
      Result.push_back(
          DAG.getLoad(WideVT, DL, Chain, GetPart(I), Stack, Align(16)));
  } else {
    SmallVector<SDValue> Chains;
    for (unsigned I = 0; I != 3; ++I)
      Chains.push_back(
          DAG.getStore(Chain, DL, Parts[I], GetPart(I), Stack, Align(16)));
    Chain = DAG.getNode(ISD::TokenFactor, DL, MVT::Other, Chains);
    Result = loadStructures(WideVT, 3, Slot, All, Chain,
                            GetMemory(MachineMemOperand::MOLoad), DL, DAG);
    Result.pop_back();
  }
  for (SDValue &Part : Result)
    Part = IsPredicate
               ? DAG.getSetCC(DL, VT, Part, DAG.getConstant(0, DL, WideVT),
                              ISD::SETNE)
               : fromContainers(Part, VT, DL, DAG);
  return DAG.getMergeValues(Result, DL);
}

/// Gathers a vector of any type. Returns it with the chain.
static std::pair<SDValue, SDValue>
gatherElements(EVT VT, ElementAddresses Addresses, SDValue Mask, SDValue Rest,
               SDValue Chain, const MemSDNode *N, const SDLoc &DL,
               SelectionDAG &DAG) {
  unsigned Bytes = VT.getScalarSizeInBits() / 8;
  if (VT.getVectorMinNumElements() * Bytes > 16) {
    EVT HalfVT = VT.getHalfNumVectorElementsVT(*DAG.getContext());
    ElementAddresses Upper = Addresses.getUpperHalf(HalfVT, DL, DAG);
    auto [LowMask, HighMask] = DAG.SplitVector(Mask, DL);
    auto [LowRest, HighRest] = DAG.SplitVector(Rest, DL);
    auto [Low, LowChain] = gatherElements(HalfVT, Addresses, LowMask, LowRest,
                                          Chain, N, DL, DAG);
    auto [High, HighChain] =
        gatherElements(HalfVT, Upper, HighMask, HighRest, Chain, N, DL, DAG);
    return {DAG.getNode(ISD::CONCAT_VECTORS, DL, VT, Low, High),
            DAG.getNode(ISD::TokenFactor, DL, MVT::Other, LowChain, HighChain)};
  }

  // The predicate, the indices and the result of VGATHER are three registers.
  if (ISD::isConstantSplatVectorAllZeros(Mask.getNode()))
    return {Rest, Chain};
  MVT PackedVT = getIntegerVector(Bytes);
  unsigned Container = 16 / VT.getVectorMinNumElements();
  bool IsIndexed = Addresses.Offset.getValueType().isVector();
  SDValue Offset = Addresses.Offset;
  if (IsIndexed)
    Offset = packElements(Offset, DL, DAG);
  bool KeepsRest = Container == Bytes && !Rest.isUndef() && !IsIndexed;
  SDValue Other = KeepsRest ? DAG.getBitcast(PackedVT, Rest)
                            : DAG.getConstant(0, DL, PackedVT);
  SDValue Ops[] = {Chain, Addresses.Base, Offset,
                   packPredicate(Mask, Bytes, DL, DAG), Other};
  SDValue Value = DAG.getMemIntrinsicNode(
      Addresses.Opcode, DL, DAG.getVTList(PackedVT, MVT::Other), Ops, PackedVT,
      getMemoryOfElements(N, DAG));
  Chain = Value.getValue(1);
  Value = unpackElements(Value, VT, DL, DAG);
  if (!KeepsRest && !Rest.isUndef())
    Value = DAG.getNode(ISD::VSELECT, DL, VT, Mask, Value, Rest);
  return {Value, Chain};
}

static SDValue scatterElements(SDValue Value, ElementAddresses Addresses,
                               SDValue Mask, SDValue Chain, const MemSDNode *N,
                               const SDLoc &DL, SelectionDAG &DAG) {
  EVT VT = Value.getValueType();
  unsigned Bytes = VT.getScalarSizeInBits() / 8;
  if (VT.getVectorMinNumElements() * Bytes > 16) {
    EVT HalfVT = VT.getHalfNumVectorElementsVT(*DAG.getContext());
    ElementAddresses Upper = Addresses.getUpperHalf(HalfVT, DL, DAG);
    auto [LowMask, HighMask] = DAG.SplitVector(Mask, DL);
    auto [Low, High] = DAG.SplitVector(Value, DL);
    // An element of the upper half can overlap one of the lower.
    Chain = scatterElements(Low, Addresses, LowMask, Chain, N, DL, DAG);
    return scatterElements(High, Upper, HighMask, Chain, N, DL, DAG);
  }
  if (ISD::isConstantSplatVectorAllZeros(Mask.getNode()))
    return Chain;
  SDValue Offset = Addresses.Offset;
  if (Offset.getValueType().isVector())
    Offset = packElements(Offset, DL, DAG);
  SDValue Ops[] = {Chain, packElements(Value, DL, DAG), Addresses.Base, Offset,
                   packPredicate(Mask, Bytes, DL, DAG)};
  return DAG.getMemIntrinsicNode(
      Addresses.Opcode, DL, DAG.getVTList(MVT::Other), Ops,
      getIntegerVector(Bytes), getMemoryOfElements(N, DAG));
}

/// The vectors that one of the intrinsics loads or stores, or 0.
static unsigned getStructureCount(unsigned Intrinsic) {
  switch (Intrinsic) {
  case Intrinsic::bedrock_load_structures2:
  case Intrinsic::bedrock_store_structures2:
    return 2;
  case Intrinsic::bedrock_load_structures3:
  case Intrinsic::bedrock_store_structures3:
    return 3;
  case Intrinsic::bedrock_load_structures4:
  case Intrinsic::bedrock_store_structures4:
    return 4;
  default:
    return 0;
  }
}

/// An access of any type to elements or structures becomes ones of a register
/// or a tuple each, before the types change.
static SDValue combineIntrinsic(SDNode *N, SelectionDAG &DAG) {
  SDLoc DL(N);
  if (unsigned Count = getStructureCount(N->getConstantOperandVal(1))) {
    auto *MMO = cast<MemSDNode>(N)->getMemOperand();
    if (N->getOpcode() == ISD::INTRINSIC_W_CHAIN)
      return DAG.getMergeValues(
          loadStructures(N->getValueType(0), Count, N->getOperand(2),
                         N->getOperand(3), N->getOperand(0), MMO, DL, DAG),
          DL);
    SmallVector<SDValue> Vectors(drop_begin(N->op_values(), 2));
    Vectors.truncate(Count);
    return storeStructures(Vectors, N->getOperand(2 + Count),
                           N->getOperand(3 + Count), N->getOperand(0), MMO, DL,
                           DAG);
  }
  switch (N->getConstantOperandVal(1)) {
  case Intrinsic::bedrock_gather_stride:
  case Intrinsic::bedrock_gather_index: {
    bool IsIndexed =
        N->getConstantOperandVal(1) == Intrinsic::bedrock_gather_index;
    unsigned Opcode = !IsIndexed ? BedrockISD::GATHER_STRIDE
                      : N->getConstantOperandVal(4) ? BedrockISD::GATHER_SCALED
                                                    : BedrockISD::GATHER_INDEX;
    unsigned Mask = IsIndexed ? 5 : 4;
    auto [Value, Chain] = gatherElements(
        N->getValueType(0), {Opcode, N->getOperand(2), N->getOperand(3)},
        N->getOperand(Mask), N->getOperand(Mask + 1), N->getOperand(0),
        cast<MemSDNode>(N), DL, DAG);
    return DAG.getMergeValues({Value, Chain}, DL);
  }
  case Intrinsic::bedrock_gather_address: {
    auto [Value, Chain] = gatherElements(
        N->getValueType(0),
        {BedrockISD::GATHER_ADDRESS, DAG.getConstant(0, DL, MVT::i64),
         N->getOperand(2)},
        N->getOperand(3), N->getOperand(4), N->getOperand(0),
        cast<MemSDNode>(N), DL, DAG);
    return DAG.getMergeValues({Value, Chain}, DL);
  }
  case Intrinsic::bedrock_scatter_address:
    return scatterElements(N->getOperand(2),
                           {BedrockISD::SCATTER_ADDRESS,
                            DAG.getConstant(0, DL, MVT::i64), N->getOperand(3)},
                           N->getOperand(4), N->getOperand(0),
                           cast<MemSDNode>(N), DL, DAG);
  case Intrinsic::bedrock_scatter_stride:
    return scatterElements(
        N->getOperand(2),
        {BedrockISD::SCATTER_STRIDE, N->getOperand(3), N->getOperand(4)},
        N->getOperand(5), N->getOperand(0), cast<MemSDNode>(N), DL, DAG);
  case Intrinsic::bedrock_scatter_index:
    return scatterElements(
        N->getOperand(2),
        {N->getConstantOperandVal(5) ? BedrockISD::SCATTER_SCALED
                                     : BedrockISD::SCATTER_INDEX,
         N->getOperand(3), N->getOperand(4)},
        N->getOperand(6), N->getOperand(0), cast<MemSDNode>(N), DL, DAG);
  default:
    return SDValue();
  }
}

bool BedrockTargetLowering::getTgtMemIntrinsic(IntrinsicInfo &Info,
                                               const CallBase &I,
                                               MachineFunction &MF,
                                               unsigned Intrinsic) const {
  if (unsigned Count = getStructureCount(Intrinsic)) {
    bool IsStore = I.getType()->isVoidTy();
    Info.opc = IsStore ? ISD::INTRINSIC_VOID : ISD::INTRINSIC_W_CHAIN;
    Info.memVT = getValueType(I.getDataLayout(),
                              IsStore ? I.getArgOperand(0)->getType()
                                      : I.getType()->getStructElementType(0));
    Info.ptrVal = I.getArgOperand(IsStore ? Count : 0);
    Info.size = MemoryLocation::UnknownSize;
    Info.align = Align(1);
    Info.flags =
        IsStore ? MachineMemOperand::MOStore : MachineMemOperand::MOLoad;
    return true;
  }
  bool IsScatter = Intrinsic == Intrinsic::bedrock_scatter_stride ||
                   Intrinsic == Intrinsic::bedrock_scatter_index ||
                   Intrinsic == Intrinsic::bedrock_scatter_address;
  if (!IsScatter && Intrinsic != Intrinsic::bedrock_gather_stride &&
      Intrinsic != Intrinsic::bedrock_gather_index &&
      Intrinsic != Intrinsic::bedrock_gather_address)
    return false;
  Type *Ty = IsScatter ? I.getArgOperand(0)->getType() : I.getType();
  Info.opc = IsScatter ? ISD::INTRINSIC_VOID : ISD::INTRINSIC_W_CHAIN;
  Info.memVT = getValueType(I.getDataLayout(), Ty);
  Info.size = MemoryLocation::UnknownSize;
  Info.align = Align(1);
  Info.flags =
      IsScatter ? MachineMemOperand::MOStore : MachineMemOperand::MOLoad;
  return true;
}

/// If Count vectors of the type can be in one of the intrinsics.
static bool hasStructures(Type *Ty, unsigned Count, const DataLayout &DL) {
  auto *VT = dyn_cast<ScalableVectorType>(Ty);
  if (!VT || Count < 2 || Count > 4)
    return false;
  unsigned Elements = VT->getMinNumElements();
  Type *Element = VT->getElementType();
  return Elements >= 2 && isPowerOf2_32(Elements) &&
         (Element->isPointerTy() || Element->isIntegerTy(8) ||
          Element->isIntegerTy(16) || Element->isIntegerTy(32) ||
          Element->isIntegerTy(64) || Element->isFloatTy() ||
          Element->isDoubleTy()) &&
         Elements * DL.getTypeSizeInBits(Element) >= 16;
}

static Value *getMaskOrAll(Value *Mask, Type *Ty) {
  return Mask ? Mask
              : ConstantInt::getTrue(CmpInst::makeCmpResultType(Ty));
}

bool BedrockTargetLowering::lowerDeinterleaveIntrinsicToLoad(
    Instruction *Load, Value *Mask, IntrinsicInst *DI) const {
  static constexpr Intrinsic::ID Loads[] = {
      Intrinsic::bedrock_load_structures2, Intrinsic::bedrock_load_structures3,
      Intrinsic::bedrock_load_structures4};
  unsigned Count = DI->getType()->getStructNumElements();
  Type *Ty = DI->getType()->getStructElementType(0);
  if (!hasStructures(Ty, Count, Load->getDataLayout()))
    return false;
  // A load has its address in the first operand, masked or not.
  IRBuilder<> Builder(Load);
  DI->replaceAllUsesWith(
      Builder.CreateIntrinsic(Loads[Count - 2], {Ty},
                              {Load->getOperand(0), getMaskOrAll(Mask, Ty)}));
  return true;
}

bool BedrockTargetLowering::lowerInterleaveIntrinsicToStore(
    Instruction *Store, Value *Mask, ArrayRef<Value *> InterleaveValues) const {
  static constexpr Intrinsic::ID Stores[] = {
      Intrinsic::bedrock_store_structures2,
      Intrinsic::bedrock_store_structures3,
      Intrinsic::bedrock_store_structures4};
  unsigned Count = InterleaveValues.size();
  Type *Ty = InterleaveValues[0]->getType();
  if (!hasStructures(Ty, Count, Store->getDataLayout()))
    return false;
  // A store has its address in the second operand, masked or not.
  IRBuilder<> Builder(Store);
  SmallVector<Value *> Args(InterleaveValues);
  Args.append({Store->getOperand(1), getMaskOrAll(Mask, Ty)});
  Builder.CreateIntrinsic(Stores[Count - 2], {Ty}, Args);
  return true;
}

/// The low bit of the complement of a condition is the inverse condition. The
/// numbers of the two differ in the low bit.
static SDValue combineInvertedCondition(SDNode *N, SelectionDAG &DAG) {
  SDValue Not = N->getOperand(0);
  if (Not.getOpcode() == ISD::ANY_EXTEND)
    Not = Not.getOperand(0);
  if (!isOneConstant(N->getOperand(1)) || Not.getOpcode() != ISD::XOR ||
      !isa<ConstantSDNode>(Not.getOperand(1)) ||
      !(Not.getConstantOperandAPInt(1)[0]))
    return SDValue();
  SDValue Condition = Not.getOperand(0);
  if (Condition.getOpcode() != BedrockISD::SETCC || !Condition.hasOneUse())
    return SDValue();
  SDLoc DL(N);
  SDValue Inverse = DAG.getNode(
      BedrockISD::SETCC, DL, Condition.getValueType(),
      DAG.getTargetConstant(Condition.getConstantOperandVal(0) ^ 1, DL,
                            MVT::i32),
      Condition.getOperand(1));
  return DAG.getZExtOrTrunc(Inverse, DL, N->getValueType(0));
}

/// The elements of a zip with zeros already have zeros in their upper halves.
static SDValue combineVectorAnd(SDNode *N) {
  SDValue Value = N->getOperand(0);
  APInt Mask;
  if (!N->getValueType(0).isScalableVector() ||
      !ISD::isConstantSplatVector(N->getOperand(1).getNode(), Mask))
    return SDValue();
  SDValue Zip = peekThroughBitcasts(Value);
  if (Zip.getOpcode() != BedrockISD::ZIPLO &&
      Zip.getOpcode() != BedrockISD::ZIPHI)
    return SDValue();
  unsigned Half = Zip.getScalarValueSizeInBits();
  if (Value.getScalarValueSizeInBits() == 2 * Half &&
      Mask.countr_one() >= Half &&
      ISD::isConstantSplatVectorAllZeros(Zip.getOperand(1).getNode()))
    return Value;
  return SDValue();
}

SDValue BedrockTargetLowering::PerformDAGCombine(SDNode *N,
                                                 DAGCombinerInfo &DCI) const {
  switch (N->getOpcode()) {
  case ISD::AND:
    if (SDValue Inverse = combineInvertedCondition(N, DCI.DAG))
      return Inverse;
    return combineVectorAnd(N);
  case ISD::INTRINSIC_W_CHAIN:
  case ISD::INTRINSIC_VOID:
    return combineIntrinsic(N, DCI.DAG);
  // The zero of a type that only moves is that of the integers.
  case ISD::SPLAT_VECTOR: {
    MVT VT = N->getSimpleValueType(0);
    auto *Zero = dyn_cast<ConstantFPSDNode>(N->getOperand(0));
    if (!Zero || !Zero->getValueAPF().isPosZero() ||
        (VT != MVT::nxv8f16 && Subtarget.hasVECTORFP()) || !isTypeLegal(VT))
      return SDValue();
    return DCI.DAG.getBitcast(
        VT, DCI.DAG.getConstant(0, SDLoc(N),
                                VT.changeVectorElementTypeToInteger()));
  }
  default:
    return SDValue();
  }
}

void BedrockTargetLowering::ReplaceNodeResults(
    SDNode *N, SmallVectorImpl<SDValue> &Results, SelectionDAG &DAG) const {
  if (N->getOpcode() == ISD::BITCAST) {
    if (N->getValueType(0) == MVT::nxv2i32 &&
        N->getOperand(0).getValueType() == MVT::nxv2f32)
      Results.push_back(
          DAG.getNode(ISD::TRUNCATE, SDLoc(N), MVT::nxv2i32,
                      toContainers(N->getOperand(0), SDLoc(N), DAG)));
    return;
  }
  if (N->getOpcode() != ISD::EXTRACT_SUBVECTOR)
    return;
  // The elements of a half, each with the bits of its neighbor above it.
  SDLoc DL(N);
  SDValue From = N->getOperand(0);
  EVT FromVT = From.getValueType(), VT = N->getValueType(0);
  unsigned Count = VT.getVectorMinNumElements();
  if (!FromVT.isScalableVector() || !isTypeLegal(FromVT) ||
      !FromVT.isInteger() || FromVT.getVectorMinNumElements() != 2 * Count)
    return;
  unsigned Bytes = FromVT.getScalarSizeInBits() / 8;
  SDValue Wide = getZip(N->getConstantOperandVal(1) == 0 ? BedrockISD::ZIPLO
                                                         : BedrockISD::ZIPHI,
                        Bytes, From, DAG.getConstant(0, DL, FromVT), DL, DAG);
  Results.push_back(
      DAG.getNode(ISD::TRUNCATE, DL, VT,
                  DAG.getBitcast(getIntegerVector(2 * Bytes), Wide)));
}

SDValue BedrockTargetLowering::LowerOperation(SDValue Op,
                                              SelectionDAG &DAG) const {
  SDLoc DL(Op);
  EVT VT = Op.getValueType();
  SDVTList WithGlue = DAG.getVTList(MVT::i64, MVT::Glue);
  if (VT.isScalableVector() ||
      any_of(Op->op_values(),
             [](SDValue V) { return V.getValueType().isScalableVector(); }))
    return lowerVector(Op, DAG);
  switch (Op.getOpcode()) {
  case ISD::VSCALE:
    return DAG.getNode(ISD::TRUNCATE, DL, VT,
                       DAG.getVScale(DL, MVT::i64,
                                     Op.getConstantOperandAPInt(0).sext(64)));
  case ISD::GlobalAddress:
  case ISD::ExternalSymbol:
  case ISD::BlockAddress:
  case ISD::ConstantPool:
  case ISD::JumpTable:
    return lowerSymbol(Op, DAG);
  case ISD::GlobalTLSAddress:
    return lowerThreadLocal(Op, DAG);

  // Only those with a vector operand or result need a change, in lowerVector.
  case ISD::INTRINSIC_WO_CHAIN:
    return Op;

  case ISD::INTRINSIC_W_CHAIN:
    // The count of a loop is in an ordinary register.
    switch (Op.getConstantOperandVal(1)) {
    case Intrinsic::start_loop_iterations:
      return DAG.getMergeValues({Op.getOperand(2), Op.getOperand(0)}, DL);
    case Intrinsic::loop_decrement_reg:
      return DAG.getMergeValues({DAG.getNode(ISD::SUB, DL, VT, Op.getOperand(2),
                                             Op.getOperand(3)),
                                 Op.getOperand(0)},
                                DL);
    default:
      return SDValue();
    }

  case ISD::SETCC: {
    auto [Glue, CC] = getCompare(Op.getOperand(0), Op.getOperand(1),
                                 Op.getOperand(2), DL, DAG);
    return DAG.getNode(BedrockISD::SETCC, DL, VT, CC, Glue);
  }
  // A quiet NaN sets NV in FCMP, and not in FQCMP.
  case ISD::STRICT_FSETCC:
  case ISD::STRICT_FSETCCS: {
    SDValue LHS = Op.getOperand(1), RHS = Op.getOperand(2);
    BedrockMC::CondCode Condition = orderFloatOperands(
        LHS, RHS, cast<CondCodeSDNode>(Op.getOperand(3))->get());
    SDValue Compare =
        DAG.getNode(Op.getOpcode() == ISD::STRICT_FSETCCS
                        ? BedrockISD::STRICT_FCMP
                        : BedrockISD::STRICT_FQCMP,
                    DL,
                    DAG.getVTList(MVT::Other, MVT::Glue), Op.getOperand(0), LHS,
                    RHS);
    SDValue Result = DAG.getNode(
        BedrockISD::SETCC, DL, VT, DAG.getTargetConstant(Condition, DL, MVT::i32),
        Compare.getValue(1));
    return DAG.getMergeValues({Result, Compare}, DL);
  }
  case ISD::SELECT_CC: {
    auto [Glue, CC] = getCompare(Op.getOperand(0), Op.getOperand(1),
                                 Op.getOperand(4), DL, DAG);
    return DAG.getNode(BedrockISD::SELECT, DL, VT, Op.getOperand(2),
                       Op.getOperand(3), CC, Glue);
  }
  case ISD::BR_CC: {
    auto [Glue, CC] = getCompare(Op.getOperand(2), Op.getOperand(3),
                                 Op.getOperand(1), DL, DAG);
    return DAG.getNode(BedrockISD::BRCC, DL, MVT::Other, Op.getOperand(0),
                       Op.getOperand(4), CC, Glue);
  }

  // ADD and SUB leave the flags alone. A comparison of the low half gives the
  // carry: a + b carries if it is less than a, and a - b borrows if a < b.
  case ISD::ADDC: {
    SDValue Sum = DAG.getNode(ISD::ADD, DL, MVT::i64, Op.getOperand(0),
                              Op.getOperand(1));
    SDValue Carry = DAG.getNode(BedrockISD::CMP, DL, MVT::Glue, Sum,
                                Op.getOperand(0));
    return DAG.getMergeValues({Sum, Carry}, DL);
  }
  case ISD::SUBC: {
    SDValue Difference = DAG.getNode(ISD::SUB, DL, MVT::i64, Op.getOperand(0),
                                     Op.getOperand(1));
    SDValue Borrow = DAG.getNode(BedrockISD::CMP, DL, MVT::Glue,
                                 Op.getOperand(0), Op.getOperand(1));
    return DAG.getMergeValues({Difference, Borrow}, DL);
  }
  case ISD::ADDE:
    return DAG.getNode(BedrockISD::ADC, DL, WithGlue, Op.getOperand(0),
                       Op.getOperand(1), Op.getOperand(2));
  case ISD::SUBE:
    return DAG.getNode(BedrockISD::SBB, DL, WithGlue, Op.getOperand(0),
                       Op.getOperand(1), Op.getOperand(2));

  case ISD::FP_TO_SINT_SAT:
  case ISD::FP_TO_UINT_SAT:
    // The range of a conversion is the range of its result.
    return cast<VTSDNode>(Op.getOperand(1))->getVT() == VT ? Op : SDValue();

  // FFLAGS.RM is bits 11:10. Its values 0 to 3 are to nearest, toward zero,
  // down and up, and those of FLT_ROUNDS are toward zero, to nearest, up and down.
  case ISD::GET_ROUNDING: {
    SDValue Flags(DAG.getMachineNode(Bedrock::RDFFLAGS_reg, DL, MVT::i64,
                                     MVT::Other, Op.getOperand(0)),
                  0);
    SDValue Mode = DAG.getNode(ISD::SRL, DL, MVT::i64, Flags,
                               DAG.getConstant(10, DL, MVT::i64));
    Mode = DAG.getNode(ISD::AND, DL, MVT::i64, Mode,
                       DAG.getConstant(3, DL, MVT::i64));
    Mode = DAG.getNode(ISD::XOR, DL, MVT::i64, Mode,
                       DAG.getConstant(1, DL, MVT::i64));
    return DAG.getMergeValues(
        {DAG.getZExtOrTrunc(Mode, DL, VT), Flags.getValue(1)}, DL);
  }

  case ISD::FSHL:
  case ISD::FSHR:
    return lowerFunnelShift(Op, DAG);
  case ISD::DYNAMIC_STACKALLOC:
    return lowerDynamicAlloca(Op, DAG);
  case ISD::VASTART:
    return lowerVAStart(Op, DAG);

  // Nothing in the frame of a function says where the frame of its caller is,
  // so only the function itself has an answer.
  case ISD::FRAMEADDR: {
    MachineFrameInfo &MFI = DAG.getMachineFunction().getFrameInfo();
    MFI.setFrameAddressIsTaken(true);
    if (Op.getConstantOperandVal(0) != 0)
      return DAG.getConstant(0, DL, VT);
    return DAG.getCopyFromReg(DAG.getEntryNode(), DL,
                              BedrockFrameLowering::FramePointer, VT);
  }
  case ISD::RETURNADDR: {
    MachineFrameInfo &MFI = DAG.getMachineFunction().getFrameInfo();
    MFI.setReturnAddressIsTaken(true);
    if (Op.getConstantOperandVal(0) != 0)
      return DAG.getConstant(0, DL, VT);
    int FI = MFI.CreateFixedObject(8, 0, /*IsImmutable=*/true);
    return DAG.getLoad(VT, DL, DAG.getEntryNode(), DAG.getFrameIndex(FI, VT),
                       MachinePointerInfo::getFixedStack(
                           DAG.getMachineFunction(), FI));
  }

  case ISD::ATOMIC_FENCE:
    if (Op.getConstantOperandVal(2) == SyncScope::SingleThread)
      return DAG.getNode(ISD::MEMBARRIER, DL, MVT::Other, Op.getOperand(0));
    return Op;
  }
  llvm_unreachable("this operation is not custom");
}

//===----------------------------------------------------------------------===//
// Calls.
//===----------------------------------------------------------------------===//

/// The value of an argument or a result from its location.
static SDValue fromLocation(SDValue Value, const CCValAssign &VA,
                            const SDLoc &DL, SelectionDAG &DAG) {
  if (VA.getLocVT() == VA.getValVT())
    return Value;
  if (VA.getLocInfo() != CCValAssign::AExt)
    Value = DAG.getNode(VA.getLocInfo() == CCValAssign::SExt ? ISD::AssertSext
                                                             : ISD::AssertZext,
                        DL, VA.getLocVT(), Value,
                        DAG.getValueType(VA.getValVT()));
  return DAG.getNode(ISD::TRUNCATE, DL, VA.getValVT(), Value);
}

static SDValue toLocation(SDValue Value, const CCValAssign &VA, const SDLoc &DL,
                          SelectionDAG &DAG) {
  switch (VA.getLocInfo()) {
  case CCValAssign::SExt:
    return DAG.getNode(ISD::SIGN_EXTEND, DL, VA.getLocVT(), Value);
  case CCValAssign::ZExt:
    return DAG.getNode(ISD::ZERO_EXTEND, DL, VA.getLocVT(), Value);
  case CCValAssign::AExt:
    return DAG.getNode(ISD::ANY_EXTEND, DL, VA.getLocVT(), Value);
  default:
    return Value;
  }
}

/// If another vector of the same tuple follows an argument.
static bool hasNextVector(ISD::ArgFlagsTy Flags) {
  return Flags.isInConsecutiveRegs() && !Flags.isInConsecutiveRegsLast();
}

/// The type of a scalable value in memory for a call.
static EVT getScalableObjectType(EVT VT) {
  return VT.getVectorElementType() == MVT::i1 ? EVT(MVT::nxv16i1) : VT;
}

/// The same bits of a predicate register for elements of another size.
static SDValue changePredicateType(SDValue Value, EVT VT, const SDLoc &DL,
                                   SelectionDAG &DAG) {
  if (Value.getValueType() == VT)
    return Value;
  return SDValue(
      DAG.getMachineNode(TargetOpcode::COPY_TO_REGCLASS, DL, VT, Value,
                         DAG.getTargetConstant(Bedrock::PRRegClassID, DL,
                                               MVT::i32)),
      0);
}

bool BedrockTargetLowering::functionArgumentNeedsConsecutiveRegisters(
    Type *Ty, CallingConv::ID CC, bool IsVarArg, const DataLayout &DL) const {
  return isVectorTuple(Ty);
}

// A half is in the low bits of a floating-point register, as it is.
MVT BedrockTargetLowering::getRegisterTypeForCallingConv(LLVMContext &Context,
                                                         CallingConv::ID CC,
                                                         EVT VT) const {
  if (VT == MVT::f16)
    return MVT::f32;
  return TargetLowering::getRegisterTypeForCallingConv(Context, CC, VT);
}

unsigned BedrockTargetLowering::getNumRegistersForCallingConv(
    LLVMContext &Context, CallingConv::ID CC, EVT VT) const {
  if (VT == MVT::f16)
    return 1;
  return TargetLowering::getNumRegistersForCallingConv(Context, CC, VT);
}

bool BedrockTargetLowering::splitValueIntoRegisterParts(
    SelectionDAG &DAG, const SDLoc &DL, SDValue Val, SDValue *Parts,
    unsigned NumParts, MVT PartVT, std::optional<CallingConv::ID> CC) const {
  if (!CC || Val.getValueType() != MVT::f16 || PartVT != MVT::f32)
    return false;
  SDValue Bits = DAG.getNode(ISD::ANY_EXTEND, DL, MVT::i32,
                             DAG.getBitcast(MVT::i16, Val));
  Parts[0] = DAG.getBitcast(MVT::f32, Bits);
  return true;
}

SDValue BedrockTargetLowering::joinRegisterPartsIntoValue(
    SelectionDAG &DAG, const SDLoc &DL, const SDValue *Parts, unsigned NumParts,
    MVT PartVT, EVT ValueVT, std::optional<CallingConv::ID> CC) const {
  if (!CC || ValueVT != MVT::f16 || PartVT != MVT::f32)
    return SDValue();
  SDValue Bits = DAG.getNode(ISD::TRUNCATE, DL, MVT::i16,
                             DAG.getBitcast(MVT::i32, Parts[0]));
  return DAG.getBitcast(MVT::f16, Bits);
}

static void checkCallingConv(CallingConv::ID CallConv) {
  if (CallConv != CallingConv::C && CallConv != CallingConv::Fast)
    report_fatal_error("Bedrock only has the C calling convention");
}

SDValue BedrockTargetLowering::LowerFormalArguments(
    SDValue Chain, CallingConv::ID CallConv, bool IsVarArg,
    const SmallVectorImpl<ISD::InputArg> &Ins, const SDLoc &DL,
    SelectionDAG &DAG, SmallVectorImpl<SDValue> &InVals) const {
  checkCallingConv(CallConv);
  MachineFunction &MF = DAG.getMachineFunction();
  MachineFrameInfo &MFI = MF.getFrameInfo();
  auto &Info = *MF.getInfo<BedrockMachineFunctionInfo>();

  SmallVector<CCValAssign, 16> Locations;
  BedrockCCState CCInfo(CallConv, IsVarArg, MF, Locations, *DAG.getContext());
  CCInfo.AnalyzeFormalArguments(Ins, CC_Bedrock);

  SmallVector<SDValue, 8> Chains{Chain};
  // The address of the last vector, when more of its tuple follow in memory.
  SDValue TupleAddress;
  for (const CCValAssign &VA : Locations) {
    SDValue Value;
    bool HasNext = hasNextVector(Ins[VA.getValNo()].Flags);
    if (TupleAddress) {
      SDValue Address = DAG.getMemBasePlusOffset(
          TupleAddress, TypeSize::getScalable(16), DL);
      TupleAddress = HasNext ? Address : SDValue();
      Value = DAG.getLoad(VA.getValVT(), DL, Chain, Address,
                          MachinePointerInfo(), Align(16));
      Chains.push_back(Value.getValue(1));
      InVals.push_back(Value);
      continue;
    }
    if (VA.isRegLoc()) {
      Register Reg =
          MF.addLiveIn(VA.getLocReg(), getRegClassFor(VA.getLocVT()));
      if (VA.getLocInfo() == CCValAssign::ZExt)
        Info.ZeroExtendedArguments[Reg] =
            Ins[VA.getValNo()].ArgVT.getFixedSizeInBits();
      Value = DAG.getCopyFromReg(Chain, DL, Reg, VA.getLocVT());
    } else {
      int FI = MFI.CreateFixedObject(
          VA.getLocVT().getStoreSize(),
          BedrockCABI::FirstArgumentOffset + VA.getLocMemOffset(),
          /*IsImmutable=*/true);
      Value = DAG.getLoad(VA.getLocVT(), DL, Chain,
                          DAG.getFrameIndex(FI, MVT::i64),
                          MachinePointerInfo::getFixedStack(MF, FI));
    }
    Chains.push_back(Value.getValue(1));
    if (VA.getLocInfo() == CCValAssign::Indirect) {
      // The object of a shorter predicate has all the bits of the register.
      EVT ObjectVT = getScalableObjectType(VA.getValVT());
      TupleAddress = HasNext ? Value : SDValue();
      Value = DAG.getLoad(ObjectVT, DL, Value.getValue(1), Value,
                          MachinePointerInfo(), Align(16));
      Chains.push_back(Value.getValue(1));
      InVals.push_back(changePredicateType(Value, VA.getValVT(), DL, DAG));
      continue;
    }
    InVals.push_back(fromLocation(Value, VA, DL, DAG));
  }

  // The unnamed arguments follow the named ones on the stack.
  if (IsVarArg)
    Info.VarArgsFrameIndex = MFI.CreateFixedObject(
        1, BedrockCABI::FirstArgumentOffset + CCInfo.getStackSize(),
        /*IsImmutable=*/true);

  // The return gives back the address of the structure.
  for (const auto &[Argument, Value] : zip(Ins, InVals)) {
    if (!Argument.Flags.isSRet())
      continue;
    Info.StructReturn =
        MF.getRegInfo().createVirtualRegister(&Bedrock::GPR64RegClass);
    Chains.push_back(DAG.getCopyToReg(Chain, DL, Info.StructReturn, Value));
  }
  return DAG.getNode(ISD::TokenFactor, DL, MVT::Other, Chains);
}

/// If Value can be an address in the frame of this function.
static bool usesFrameIndex(SDValue Value, SmallPtrSetImpl<SDNode *> &Visited) {
  if (!Visited.insert(Value.getNode()).second)
    return false;
  return isa<FrameIndexSDNode>(Value) ||
         any_of(Value->op_values(),
                [&](SDValue Op) { return usesFrameIndex(Op, Visited); });
}

bool BedrockTargetLowering::isTailCall(const CallLoweringInfo &CLI,
                                       const CCState &CCInfo,
                                       ArrayRef<CCValAssign> Locations) const {
  const Function &Caller = CLI.DAG.getMachineFunction().getFunction();
  if (!CLI.IsTailCall || CLI.CallConv != Caller.getCallingConv() ||
      CCInfo.getStackSize() != 0)
    return false;
  bool HasStructReturn = false;
  // The copy of a vector is in the frame.
  if (any_of(Locations, [](const CCValAssign &VA) {
        return VA.getLocInfo() == CCValAssign::Indirect;
      }))
    return false;
  for (const auto &[Argument, Value] : zip(CLI.Outs, CLI.OutVals)) {
    HasStructReturn |= Argument.Flags.isSRet();
    // The frame of this function is gone when the callee runs.
    SmallPtrSet<SDNode *, 16> Visited;
    if (Argument.Flags.isByVal() ||
        (Argument.OrigTy && Argument.OrigTy->isPointerTy() &&
         usesFrameIndex(Value, Visited)))
      return false;
  }
  // The callee returns to the caller of this function, in its place.
  if (HasStructReturn != Caller.hasStructRetAttr() ||
      (!Caller.getReturnType()->isVoidTy() &&
       CLI.OrigRetTy != Caller.getReturnType()) ||
      CLI.RetSExt != Caller.hasRetAttribute(Attribute::SExt) ||
      CLI.RetZExt != Caller.hasRetAttribute(Attribute::ZExt))
    return false;
  // An address in a register needs one that no argument uses.
  bool IsDirect = isa<GlobalAddressSDNode, ExternalSymbolSDNode>(CLI.Callee) &&
                  getTargetMachine().getCodeModel() != CodeModel::Large;
  return IsDirect || !CCInfo.isAllocated(Bedrock::R7);
}

SDValue
BedrockTargetLowering::LowerCall(CallLoweringInfo &CLI,
                                 SmallVectorImpl<SDValue> &InVals) const {
  checkCallingConv(CLI.CallConv);
  SelectionDAG &DAG = CLI.DAG;
  const SDLoc &DL = CLI.DL;
  MachineFunction &MF = DAG.getMachineFunction();
  SDValue Chain = CLI.Chain;
  auto *Global = dyn_cast<GlobalAddressSDNode>(CLI.Callee);

  // The type of the call can hide that the function is variadic.
  if (auto *F = Global ? dyn_cast<Function>(Global->getGlobal()) : nullptr;
      F && F->isVarArg()) {
    CLI.IsVarArg = true;
    for (ISD::OutputArg &Out : CLI.Outs)
      if (Out.OrigArgIndex >= F->arg_size())
        Out.Flags.setVarArg();
  }

  SmallVector<CCValAssign, 16> Locations;
  BedrockCCState CCInfo(CLI.CallConv, CLI.IsVarArg, MF, Locations,
                        *DAG.getContext());
  CCInfo.AnalyzeCallOperands(CLI.Outs, CC_Bedrock);
  CLI.IsTailCall = isTailCall(CLI, CCInfo, Locations);
  if (!CLI.IsTailCall && CLI.CB && CLI.CB->isMustTailCall())
    report_fatal_error("failed to perform Bedrock tail call elimination on a "
                       "call site marked musttail");

  // The callee can change a structure that it gets, so it gets a copy.
  for (auto [Argument, Value] : zip(CLI.Outs, CLI.OutVals)) {
    if (!Argument.Flags.isByVal())
      continue;
    uint64_t Bytes = Argument.Flags.getByValSize();
    Align Alignment = std::max(Argument.Flags.getNonZeroByValAlign(),
                               Align(BedrockCABI::ArgumentSlot));
    int FI = MF.getFrameInfo().CreateStackObject(Bytes, Alignment,
                                                 /*isSpillSlot=*/false);
    SDValue Copy = DAG.getFrameIndex(FI, MVT::i64);
    Chain = DAG.getMemcpy(Chain, DL, Copy, Value,
                          DAG.getConstant(Bytes, DL, MVT::i64), Alignment,
                          /*isVol=*/false, /*AlwaysInline=*/false,
                          /*CI=*/nullptr, std::nullopt,
                          MachinePointerInfo::getFixedStack(MF, FI),
                          MachinePointerInfo());
    Value = Copy;
  }

  // A vector with no register goes to memory, and its address is the argument.
  // The copy has all the vectors of a tuple, whose first has the address.
  SDValue TupleAddress;
  for (auto [VA, Value] : zip_equal(Locations, CLI.OutVals)) {
    if (VA.getLocInfo() != CCValAssign::Indirect)
      continue;
    bool HasNext = hasNextVector(CLI.Outs[VA.getValNo()].Flags);
    if (TupleAddress) {
      SDValue Address = DAG.getMemBasePlusOffset(
          TupleAddress, TypeSize::getScalable(16), DL);
      TupleAddress = HasNext ? Address : SDValue();
      Chain = DAG.getStore(Chain, DL, Value, Address, MachinePointerInfo(),
                           Align(16));
      Value = SDValue();
      continue;
    }
    EVT ObjectVT = getScalableObjectType(VA.getValVT());
    unsigned Parts = 1;
    while (hasNextVector(CLI.Outs[VA.getValNo() + Parts - 1].Flags))
      ++Parts;
    SDValue Copy = DAG.CreateStackTemporary(TypeSize::getScalable(16 * Parts),
                                            Align(16));
    TupleAddress = HasNext ? Copy : SDValue();
    int FI = cast<FrameIndexSDNode>(Copy)->getIndex();
    Chain = DAG.getStore(Chain, DL,
                         changePredicateType(Value, ObjectVT, DL, DAG), Copy,
                         MachinePointerInfo::getFixedStack(MF, FI), Align(16));
    Value = Copy;
  }

  // The return address goes below the arguments.
  uint64_t CallBytes = BedrockCABI::FirstArgumentOffset -
                       BedrockCABI::ReturnAddress + CCInfo.getStackSize();
  if (!CLI.IsTailCall)
    Chain = DAG.getCALLSEQ_START(Chain, CallBytes, 0, DL);

  // The C ABI writes the stack arguments from right to left, which a signal
  // handler can see.
  SmallVector<std::pair<MCRegister, SDValue>, 8> Registers;
  for (const auto &[VA, Value] : reverse(zip_equal(Locations, CLI.OutVals))) {
    if (!Value)
      continue;
    SDValue Located = toLocation(Value, VA, DL, DAG);
    if (VA.isRegLoc()) {
      Registers.emplace_back(VA.getLocReg(), Located);
      continue;
    }
    int64_t Offset = BedrockCABI::FirstArgumentOffset -
                     BedrockCABI::ReturnAddress + VA.getLocMemOffset();
    SDValue Address =
        DAG.getNode(BedrockISD::SP_OFFSET, DL, MVT::i64,
                    DAG.getTargetConstant(Offset, DL, MVT::i64));
    // The other bits of the register of a half are not a part of the argument.
    if (CLI.Outs[VA.getValNo()].ArgVT == MVT::f16)
      Chain = DAG.getTruncStore(Chain, DL, DAG.getBitcast(MVT::i32, Located),
                                Address, MachinePointerInfo::getStack(MF, Offset),
                                MVT::i16, MaybeAlign(),
                                MachineMemOperand::MOVolatile);
    else
      Chain = DAG.getStore(Chain, DL, Located, Address,
                           MachinePointerInfo::getStack(MF, Offset),
                           MaybeAlign(), MachineMemOperand::MOVolatile);
  }

  // A symbol that the call can reach is in the instruction.
  SDValue Callee = CLI.Callee;
  if (isa<GlobalAddressSDNode, ExternalSymbolSDNode>(Callee)) {
    if (getTargetMachine().getCodeModel() == CodeModel::Large) {
      Callee = lowerSymbol(Callee, DAG);
    } else {
      bool IsLocal = !getTargetMachine().isPositionIndependent() ||
                     (Global && Global->getGlobal()->isDSOLocal());
      Callee = getTargetSymbol(
          Callee, DAG, IsLocal ? ELF::R_BEDROCK_NONE : ELF::R_BEDROCK_PLT32S);
    }
  }

  SDValue Glue;
  for (const auto &[Reg, Value] : Registers) {
    Chain = DAG.getCopyToReg(Chain, DL, Reg, Value, Glue);
    Glue = Chain.getValue(1);
  }
  SmallVector<SDValue, 16> Ops{Chain, Callee};
  for (const auto &[Reg, Value] : Registers)
    Ops.push_back(DAG.getRegister(Reg, Value.getValueType()));
  Ops.push_back(DAG.getRegisterMask(
      Subtarget.getRegisterInfo()->getCallPreservedMask(MF, CLI.CallConv)));
  if (Glue)
    Ops.push_back(Glue);

  if (CLI.IsTailCall) {
    MF.getFrameInfo().setHasTailCall();
    return DAG.getNode(BedrockISD::TAIL_CALL, DL, MVT::Other, Ops);
  }
  Chain = DAG.getNode(BedrockISD::CALL, DL,
                      DAG.getVTList(MVT::Other, MVT::Glue), Ops);
  Chain = DAG.getCALLSEQ_END(Chain, CallBytes, 0, Chain.getValue(1), DL);
  Glue = Chain.getValue(1);

  SmallVector<CCValAssign, 4> Results;
  CCState ResultInfo(CLI.CallConv, CLI.IsVarArg, MF, Results,
                     *DAG.getContext());
  ResultInfo.AnalyzeCallResult(CLI.Ins, RetCC_Bedrock);
  for (const CCValAssign &VA : Results) {
    SDValue Value =
        DAG.getCopyFromReg(Chain, DL, VA.getLocReg(), VA.getLocVT(), Glue);
    Chain = Value.getValue(1);
    Glue = Value.getValue(2);
    InVals.push_back(fromLocation(Value, VA, DL, DAG));
  }
  return Chain;
}

bool BedrockTargetLowering::CanLowerReturn(
    CallingConv::ID CallConv, MachineFunction &MF, bool IsVarArg,
    const SmallVectorImpl<ISD::OutputArg> &Outs, LLVMContext &Context,
    const Type *RetTy) const {
  SmallVector<CCValAssign, 4> Locations;
  CCState CCInfo(CallConv, IsVarArg, MF, Locations, Context);
  return CCInfo.CheckReturn(Outs, RetCC_Bedrock);
}

SDValue
BedrockTargetLowering::LowerReturn(SDValue Chain, CallingConv::ID CallConv,
                                   bool IsVarArg,
                                   const SmallVectorImpl<ISD::OutputArg> &Outs,
                                   const SmallVectorImpl<SDValue> &OutVals,
                                   const SDLoc &DL, SelectionDAG &DAG) const {
  MachineFunction &MF = DAG.getMachineFunction();
  SmallVector<CCValAssign, 4> Locations;
  CCState CCInfo(CallConv, IsVarArg, MF, Locations, *DAG.getContext());
  CCInfo.AnalyzeReturn(Outs, RetCC_Bedrock);

  SmallVector<std::pair<MCRegister, SDValue>, 2> Registers;
  for (const auto &[VA, Value] : zip_equal(Locations, OutVals))
    Registers.emplace_back(VA.getLocReg(), toLocation(Value, VA, DL, DAG));
  if (Register Struct =
          MF.getInfo<BedrockMachineFunctionInfo>()->StructReturn) {
    SDValue Address = DAG.getCopyFromReg(Chain, DL, Struct, MVT::i64);
    Chain = Address.getValue(1);
    Registers.emplace_back(BedrockCABI::StructReturnRegister, Address);
  }

  SDValue Glue;
  SmallVector<SDValue, 4> Ops{SDValue()};
  for (const auto &[Reg, Value] : Registers) {
    Chain = DAG.getCopyToReg(Chain, DL, Reg, Value, Glue);
    Glue = Chain.getValue(1);
    Ops.push_back(DAG.getRegister(Reg, Value.getValueType()));
  }
  Ops[0] = Chain;
  if (Glue)
    Ops.push_back(Glue);
  return DAG.getNode(BedrockISD::RET, DL, MVT::Other, Ops);
}

/// PLOOP_NEXT gives the flags of a test of its count, so the test goes.
static void removeTest(MachineInstr &MI) {
  Register Remaining = MI.getOperand(3).getReg();
  for (MachineInstr &Next :
       make_range(std::next(MI.getIterator()), MI.getParent()->instr_end())) {
    if (Next.getOpcode() == Bedrock::TEST_reg_reg_Q &&
        Next.getOperand(0).getReg() == Remaining &&
        Next.getOperand(1).getReg() == Remaining) {
      Next.eraseFromParent();
      MI.findRegisterDefOperand(Bedrock::FLAGS, nullptr)->setIsDead(false);
      return;
    }
    if (Next.modifiesRegister(Bedrock::FLAGS, nullptr))
      return;
  }
}

void BedrockTargetLowering::finalizeLowering(MachineFunction &MF) const {
  for (MachineBasicBlock &MBB : MF)
    for (MachineInstr &MI : MBB)
      if (MI.getOpcode() == Bedrock::PLOOP_NEXT)
        removeTest(MI);
  TargetLowering::finalizeLowering(MF);
}
