//===-- BedrockISelDAGToDAG.cpp - Bedrock instruction selection -----------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "Bedrock.h"
#include "BedrockTargetMachine.h"
#include "llvm/CodeGen/SelectionDAGISel.h"
#include "llvm/InitializePasses.h"

using namespace llvm;

#define DEBUG_TYPE "bedrock-isel"
#define PASS_NAME "Bedrock DAG->DAG Pattern Instruction Selection"

namespace {

/// The parts of an EA. The displacement is a number or a symbol.
struct Address {
  SDValue Base;
  SDValue Index;
  SDValue Symbol;
  int64_t Displacement = 0;

  bool isPCRelative() const {
    auto *Reg = dyn_cast_or_null<RegisterSDNode>(Base);
    return Reg && Reg->getReg() == Bedrock::PC;
  }
};

class BedrockDAGToDAGISel : public SelectionDAGISel {
public:
  BedrockDAGToDAGISel(BedrockTargetMachine &TM, CodeGenOptLevel OptLevel)
      : SelectionDAGISel(TM, OptLevel) {}

  void Select(SDNode *N) override;
  bool SelectInlineAsmMemoryOperand(const SDValue &Op,
                                    InlineAsm::ConstraintCode Constraint,
                                    std::vector<SDValue> &OutOps) override;

private:
  bool addToAddress(SDValue N, Address &A, unsigned Bytes, unsigned Depth);
  void getEA(const Address &A, const SDLoc &DL, SDValue (&Ops)[5]);
  void selectEA(SDValue N, unsigned Bytes, SDValue (&Ops)[5]);

  /// The complex pattern of an access of so many bytes.
  template <unsigned Bytes>
  bool selectEA(SDValue N, SDValue &Segment, SDValue &Base, SDValue &Index,
                SDValue &Mode, SDValue &Displacement) {
    SDValue Ops[5];
    selectEA(N, Bytes, Ops);
    std::tie(Segment, Base, Index, Mode, Displacement) =
        std::tie(Ops[0], Ops[1], Ops[2], Ops[3], Ops[4]);
    return true;
  }

  bool trySelectLEA(SDNode *N);
  bool trySelectAtomic(SDNode *N);
  void selectCall(SDNode *N);

  static bool isUsedForCondition(const SDNode *Compare, bool IsSigned);

#include "BedrockGenDAGISel.inc"
};

class BedrockDAGToDAGISelLegacy : public SelectionDAGISelLegacy {
public:
  static char ID;
  BedrockDAGToDAGISelLegacy(BedrockTargetMachine &TM, CodeGenOptLevel OptLevel)
      : SelectionDAGISelLegacy(
            ID, std::make_unique<BedrockDAGToDAGISel>(TM, OptLevel)) {}
};

} // end anonymous namespace

char BedrockDAGToDAGISelLegacy::ID = 0;

INITIALIZE_PASS(BedrockDAGToDAGISelLegacy, DEBUG_TYPE, PASS_NAME, false, false)

FunctionPass *llvm::createBedrockISelDag(BedrockTargetMachine &TM,
                                         CodeGenOptLevel OptLevel) {
  return new BedrockDAGToDAGISelLegacy(TM, OptLevel);
}

/// Add the value of N to the address, if there is a place for it. The index
/// counts accesses of so many bytes.
bool BedrockDAGToDAGISel::addToAddress(SDValue N, Address &A, unsigned Bytes,
                                       unsigned Depth) {
  // A symbol in 64 bits leaves no room for an index.
  bool CanHaveIndex =
      !A.Index && !(A.Symbol && A.isPCRelative() &&
                    BedrockII::getSpecifierBytes(A.Symbol->getOpcode() ==
                                                         ISD::TargetGlobalAddress
                                                     ? cast<GlobalAddressSDNode>(
                                                           A.Symbol)
                                                           ->getTargetFlags()
                                                     : 0) == 8);
  switch (N.getOpcode()) {
  default:
    break;

  case ISD::FrameIndex:
    if (A.Base)
      break;
    A.Base = CurDAG->getTargetFrameIndex(cast<FrameIndexSDNode>(N)->getIndex(),
                                         MVT::i64);
    return true;

  case BedrockISD::SP_OFFSET: {
    int64_t Sum = A.Displacement + N.getConstantOperandVal(0);
    if (A.Base || A.Symbol || !isInt<32>(Sum))
      break;
    A.Base = CurDAG->getRegister(Bedrock::SP, MVT::i64);
    A.Displacement = Sum;
    return true;
  }

  case BedrockISD::PCREL:
    if (A.Base || A.Symbol || A.Displacement || A.Index)
      break;
    A.Base = CurDAG->getRegister(Bedrock::PC, MVT::i64);
    A.Symbol = N.getOperand(0);
    return true;

  case BedrockISD::ABS32:
    if (A.isPCRelative() || A.Symbol || A.Displacement)
      break;
    A.Symbol = N.getOperand(0);
    return true;

  case ISD::ADD:
  case ISD::OR: {
    if (Depth == 6 || (N.getOpcode() == ISD::OR && !CurDAG->isADDLike(N)))
      break;
    if (auto *C = dyn_cast<ConstantSDNode>(N.getOperand(1))) {
      int64_t Sum = A.Displacement + C->getSExtValue();
      if (!A.Symbol && isInt<32>(Sum)) {
        A.Displacement = Sum;
        if (addToAddress(N.getOperand(0), A, Bytes, Depth + 1))
          return true;
        A.Displacement -= C->getSExtValue();
      }
      break;
    }
    Address Saved = A;
    for (unsigned First : {0, 1}) {
      if (addToAddress(N.getOperand(First), A, Bytes, Depth + 1) &&
          addToAddress(N.getOperand(1 - First), A, Bytes, Depth + 1))
        return true;
      A = Saved;
    }
    break;
  }

  case ISD::SHL: {
    auto *C = dyn_cast<ConstantSDNode>(N.getOperand(1));
    if (Bytes == 1 || !C || C->getZExtValue() != Log2_32(Bytes) ||
        !CanHaveIndex)
      break;
    A.Index = N.getOperand(0);
    return true;
  }
  }

  if (!A.Base) {
    A.Base = N;
    return true;
  }
  if (Bytes == 1 && CanHaveIndex) {
    A.Index = N;
    return true;
  }
  return false;
}

/// The operands of an EA, in the order of BedrockII::EAOperand.
void BedrockDAGToDAGISel::getEA(const Address &A, const SDLoc &DL,
                                SDValue (&Ops)[5]) {
  SDValue None = CurDAG->getRegister(Register(), MVT::i64);
  // Only an EA with a segment can have an index and a general register or no
  // base. Everything else uses the segment that belongs to its base, and a
  // frame index gets its segment with its register.
  bool NeedsSegment = A.Index && (!A.Base || (!isa<FrameIndexSDNode>(A.Base) &&
                                              !isa<RegisterSDNode>(A.Base)));
  Ops[BedrockII::EASegment] =
      NeedsSegment ? CurDAG->getRegister(Bedrock::DS, MVT::i64) : None;
  Ops[BedrockII::EABase] = A.Base ? A.Base : None;
  Ops[BedrockII::EAIndex] = A.Index ? A.Index : None;
  Ops[BedrockII::EAMode] = CurDAG->getTargetConstant(
      BedrockII::makeEAMode(BedrockISA::EAUpdate::None), DL, MVT::i32);
  Ops[BedrockII::EADisplacement] =
      A.Symbol ? A.Symbol
               : CurDAG->getSignedTargetConstant(A.Displacement, DL, MVT::i64);
}

void BedrockDAGToDAGISel::selectEA(SDValue N, unsigned Bytes,
                                   SDValue (&Ops)[5]) {
  Address A;
  bool Found = addToAddress(N, A, Bytes, 0);
  assert(Found && "an empty address has a place for a base");
  (void)Found;
  getEA(A, SDLoc(N), Ops);
}

bool BedrockDAGToDAGISel::SelectInlineAsmMemoryOperand(
    const SDValue &Op, InlineAsm::ConstraintCode Constraint,
    std::vector<SDValue> &OutOps) {
  if (Constraint != InlineAsm::ConstraintCode::m &&
      Constraint != InlineAsm::ConstraintCode::o)
    return true;
  // The assembly can access any size, so nothing can be an index.
  SDValue Ops[5];
  selectEA(Op, 0, Ops);
  OutOps.insert(OutOps.end(), std::begin(Ops), std::end(Ops));
  return false;
}

/// LEA adds a register, a scaled register and a constant.
bool BedrockDAGToDAGISel::trySelectLEA(SDNode *N) {
  EVT VT = N->getValueType(0);
  if (VT != MVT::i32 && VT != MVT::i64)
    return false;
  // INC and DEC are shorter.
  if (N->getOpcode() == ISD::ADD && 
      (isOneConstant(N->getOperand(1)) ||
       isAllOnesConstant(N->getOperand(1))))
    return false;
  Address A;
  addToAddress(SDValue(N, 0), A, VT.getStoreSize(), 0);
  bool IsRegister = A.Base == SDValue(N, 0);
  if (IsRegister || (!A.Index && !A.Symbol && !A.Displacement &&
                     !isa<FrameIndexSDNode, RegisterSDNode>(A.Base)))
    return false;
  SDValue Ops[5];
  getEA(A, SDLoc(N), Ops);
  CurDAG->SelectNodeTo(
      N, VT == MVT::i32 ? Bedrock::LEA_ea_reg_L : Bedrock::LEA_ea_reg_Q, VT,
      Ops);
  return true;
}

/// If everything that uses the flags of a comparison asks for equality, or for
/// an order with this signedness.
bool BedrockDAGToDAGISel::isUsedForCondition(const SDNode *Compare,
                                             bool IsSigned) {
  return all_of(Compare->users(), [&](const SDNode *User) {
    // Selection goes from the uses to the definitions, so the user is an
    // instruction by now.
    if (!User->isMachineOpcode())
      return false;
    switch (User->getMachineOpcode()) {
    default:
      return false;
    case Bedrock::SETcc_reg:
    case Bedrock::MOVcc_reg_reg_Q:
    case Bedrock::MOVcc_simm_reg_I8:
    case Bedrock::MOVcc_simm_reg_I16:
    case Bedrock::MOVcc_simm_reg_I32:
    case Bedrock::MOVcc_uimm_reg_I8:
    case Bedrock::MOVcc_uimm_reg_I16:
    case Bedrock::MOVcc_uimm_reg_I32:
    case Bedrock::Jcc_rel_I16:
      break;
    }
    switch (User->getConstantOperandVal(0)) {
    case BedrockMC::COND_EQ:
    case BedrockMC::COND_NE:
      return true;
    case BedrockMC::COND_ULT:
    case BedrockMC::COND_UGE:
    case BedrockMC::COND_ULE:
    case BedrockMC::COND_UGT:
      return !IsSigned;
    case BedrockMC::COND_LT:
    case BedrockMC::COND_GE:
    case BedrockMC::COND_LE:
    case BedrockMC::COND_GT:
      return IsSigned;
    default:
      return false;
    }
  });
}

static unsigned getOrder(AtomicOrdering Ordering) {
  // The numbers of BedrockMC::getOrderName.
  switch (Ordering) {
  case AtomicOrdering::Acquire:
    return 1;
  case AtomicOrdering::Release:
    return 2;
  case AtomicOrdering::AcquireRelease:
    return 3;
  case AtomicOrdering::SequentiallyConsistent:
    return 4;
  default:
    return 0;
  }
}

bool BedrockDAGToDAGISel::trySelectAtomic(SDNode *N) {
#define SIZES(NAME)                                                            \
  { Bedrock::NAME##_B, Bedrock::NAME##_W, Bedrock::NAME##_L, Bedrock::NAME##_Q }
  using Opcodes = std::array<unsigned, 4>;
  static constexpr Opcodes CompareExchange = SIZES(CMPXCHG_regs_ea);
  static constexpr Opcodes Add = SIZES(FETCHADD_reg_ea);
  static constexpr Opcodes Sub = SIZES(FETCHSUB_reg_ea);
  static constexpr Opcodes And = SIZES(FETCHAND_reg_ea);
  static constexpr Opcodes Or = SIZES(FETCHOR_reg_ea);
  static constexpr Opcodes Xor = SIZES(FETCHXOR_reg_ea);
#undef SIZES
  const Opcodes *Sizes;
  switch (N->getOpcode()) {
  default:
    return false;
  case ISD::ATOMIC_CMP_SWAP:
    Sizes = &CompareExchange;
    break;
  case ISD::ATOMIC_LOAD_ADD:
    Sizes = &Add;
    break;
  case ISD::ATOMIC_LOAD_SUB:
    Sizes = &Sub;
    break;
  case ISD::ATOMIC_LOAD_AND:
    Sizes = &And;
    break;
  case ISD::ATOMIC_LOAD_OR:
    Sizes = &Or;
    break;
  case ISD::ATOMIC_LOAD_XOR:
    Sizes = &Xor;
    break;
  }

  // The order, the values, the memory, and the chain.
  auto *Atomic = cast<AtomicSDNode>(N);
  unsigned Bytes = Atomic->getMemoryVT().getStoreSize();
  SDLoc DL(N);
  SmallVector<SDValue, 9> Ops{CurDAG->getTargetConstant(
      getOrder(Atomic->getMergedOrdering()), DL, MVT::i32)};
  for (unsigned I = 2; I != N->getNumOperands(); ++I)
    Ops.push_back(N->getOperand(I));
  SDValue EA[5];
  selectEA(Atomic->getBasePtr(), Bytes, EA);
  Ops.append(std::begin(EA), std::end(EA));
  Ops.push_back(Atomic->getChain());
  MachineSDNode *Result = CurDAG->getMachineNode((*Sizes)[Log2_32(Bytes)], DL,
                                                 N->getVTList(), Ops);
  CurDAG->setNodeMemRefs(Result, {Atomic->getMemOperand()});
  ReplaceNode(N, Result);
  return true;
}

void BedrockDAGToDAGISel::selectCall(SDNode *N) {
  bool IsTail = N->getOpcode() == BedrockISD::TAIL_CALL;
  SDValue Callee = N->getOperand(1);
  bool IsSymbol = Callee.getOpcode() == ISD::TargetGlobalAddress ||
                  Callee.getOpcode() == ISD::TargetExternalSymbol;
  unsigned Opcode =
      IsTail ? (IsSymbol ? Bedrock::TAIL_rel : Bedrock::TAIL_reg)
             : (IsSymbol ? Bedrock::CALL_rel_I16 : Bedrock::CALL_reg);
  // The chain goes after the operands, and the glue after the chain.
  SmallVector<SDValue, 16> Ops;
  SDValue Glue;
  for (SDValue Op : drop_begin(N->op_values())) {
    if (Op.getValueType() == MVT::Glue)
      Glue = Op;
    else
      Ops.push_back(Op);
  }
  Ops.push_back(N->getOperand(0));
  if (Glue)
    Ops.push_back(Glue);
  ReplaceNode(N, CurDAG->getMachineNode(Opcode, SDLoc(N), N->getVTList(), Ops));
}

void BedrockDAGToDAGISel::Select(SDNode *N) {
  if (N->isMachineOpcode()) {
    N->setNodeId(-1);
    return;
  }
  switch (N->getOpcode()) {
  default:
    if (trySelectAtomic(N))
      return;
    break;
  case ISD::ADD:
  case ISD::OR:
  case ISD::SHL:
  case ISD::FrameIndex:
  case BedrockISD::PCREL:
  case BedrockISD::SP_OFFSET:
    if (trySelectLEA(N))
      return;
    break;
  case BedrockISD::CALL:
  case BedrockISD::TAIL_CALL:
    selectCall(N);
    return;
  }
  SelectCode(N);
}
