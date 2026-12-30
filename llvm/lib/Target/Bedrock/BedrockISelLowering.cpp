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
#include "llvm/Support/KnownBits.h"
#include "llvm/Target/TargetMachine.h"

using namespace llvm;

#define DEBUG_TYPE "bedrock-lower"

#include "BedrockGenCallingConv.inc"

BedrockTargetLowering::BedrockTargetLowering(const TargetMachine &TM,
                                             const BedrockSubtarget &STI)
    : TargetLowering(TM, STI), Subtarget(STI) {
  addRegisterClass(MVT::i32, &Bedrock::GPR64RegClass);
  addRegisterClass(MVT::i64, &Bedrock::GPR64RegClass);
  addRegisterClass(MVT::f32, &Bedrock::FPR64RegClass);
  addRegisterClass(MVT::f64, &Bedrock::FPR64RegClass);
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
}

//===----------------------------------------------------------------------===//
// Types, costs and addresses.
//===----------------------------------------------------------------------===//

EVT BedrockTargetLowering::getSetCCResultType(const DataLayout &DL,
                                              LLVMContext &Context,
                                              EVT VT) const {
  return VT.isVector() ? VT.changeVectorElementTypeToInteger() : MVT::i32;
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
  return VT.isScalarInteger() || VT == MVT::f32 || VT == MVT::f64;
}

bool BedrockTargetLowering::isFPImmLegal(const APFloat &Imm, EVT VT,
                                         bool ForCodeSize) const {
  return VT == MVT::f32 || VT == MVT::f64;
}

bool BedrockTargetLowering::isFMAFasterThanFMulAndFAdd(
    const MachineFunction &MF, EVT VT) const {
  return VT == MVT::f32 || VT == MVT::f64;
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

SDValue BedrockTargetLowering::LowerOperation(SDValue Op,
                                              SelectionDAG &DAG) const {
  SDLoc DL(Op);
  EVT VT = Op.getValueType();
  SDVTList WithGlue = DAG.getVTList(MVT::i64, MVT::Glue);
  switch (Op.getOpcode()) {
  case ISD::GlobalAddress:
  case ISD::ExternalSymbol:
  case ISD::BlockAddress:
  case ISD::ConstantPool:
  case ISD::JumpTable:
    return lowerSymbol(Op, DAG);
  case ISD::GlobalTLSAddress:
    return lowerThreadLocal(Op, DAG);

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

  // FSTATUS.RM is bits 6:5. Its values 0 to 3 are to nearest, toward zero, down
  // and up, and those of FLT_ROUNDS are toward zero, to nearest, up and down.
  case ISD::GET_ROUNDING: {
    SDValue Status(DAG.getMachineNode(Bedrock::RDFSTATUS_reg, DL, MVT::i64,
                                      MVT::Other, Op.getOperand(0)),
                   0);
    SDValue Mode = DAG.getNode(ISD::SRL, DL, MVT::i64, Status,
                               DAG.getConstant(5, DL, MVT::i64));
    Mode = DAG.getNode(ISD::AND, DL, MVT::i64, Mode,
                       DAG.getConstant(3, DL, MVT::i64));
    Mode = DAG.getNode(ISD::XOR, DL, MVT::i64, Mode,
                       DAG.getConstant(1, DL, MVT::i64));
    return DAG.getMergeValues(
        {DAG.getZExtOrTrunc(Mode, DL, VT), Status.getValue(1)}, DL);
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
  for (const CCValAssign &VA : Locations) {
    SDValue Value;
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
                                       const CCState &CCInfo) const {
  const Function &Caller = CLI.DAG.getMachineFunction().getFunction();
  if (!CLI.IsTailCall || CLI.CallConv != Caller.getCallingConv() ||
      CCInfo.getStackSize() != 0)
    return false;
  bool HasStructReturn = false;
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
  CLI.IsTailCall = isTailCall(CLI, CCInfo);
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

  // The return address goes below the arguments.
  uint64_t CallBytes = BedrockCABI::FirstArgumentOffset -
                       BedrockCABI::ReturnAddress + CCInfo.getStackSize();
  if (!CLI.IsTailCall)
    Chain = DAG.getCALLSEQ_START(Chain, CallBytes, 0, DL);

  // The C ABI writes the stack arguments from right to left, which a signal
  // handler can see.
  SmallVector<std::pair<MCRegister, SDValue>, 8> Registers;
  for (const auto &[VA, Value] : reverse(zip_equal(Locations, CLI.OutVals))) {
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
