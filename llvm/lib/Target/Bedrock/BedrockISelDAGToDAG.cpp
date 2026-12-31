//===-- BedrockISelDAGToDAG.cpp - Bedrock instruction selection -----------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "Bedrock.h"
#include "BedrockTargetMachine.h"
#include "llvm/IR/IntrinsicsBedrock.h"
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

  /// The complex pattern of an access of a vector or of a packed predicate.
  /// The float whose low bits are a half, without what clears the others.
  bool selectHalf(SDValue N, SDValue &Value) {
    Value = N;
    if (N.getOpcode() != ISD::BITCAST)
      return true;
    SDValue Bits = N.getOperand(0);
    if (Bits.getOpcode() == ISD::AND && isa<ConstantSDNode>(Bits.getOperand(1)) &&
        (Bits.getConstantOperandVal(1) & 0xFFFF) == 0xFFFF)
      Bits = Bits.getOperand(0);
    if (Bits.getOpcode() == ISD::BITCAST &&
        Bits.getOperand(0).getValueType() == MVT::f32)
      Value = Bits.getOperand(0);
    return true;
  }
  template <unsigned Scale>
  bool selectVectorEA(SDValue N, SDValue &Segment, SDValue &Base,
                      SDValue &Index, SDValue &Mode, SDValue &Displacement) {
    SDValue Ops[5];
    selectEA(N, Scale, Ops);
    std::tie(Segment, Base, Index, Mode, Displacement) =
        std::tie(Ops[0], Ops[1], Ops[2], Ops[3], Ops[4]);
    return true;
  }

  SDValue getConstantBefore(int64_t Value, const SDLoc &DL, SDNode *Before);
  SDValue getVScale(int64_t Multiplier, const SDLoc &DL, SDNode *Before);
  bool trySelectAddVectors(SDNode *N);
  bool trySelectLEA(SDNode *N);
  bool trySelectAtomic(SDNode *N);
  void selectCall(SDNode *N);
  void selectGatherScatter(SDNode *N);
  void selectStructures(SDNode *N);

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
  auto *Global = dyn_cast_or_null<GlobalAddressSDNode>(A.Symbol.getNode());
  bool CanHaveIndex =
      !A.Index &&
      !(Global && A.isPCRelative() &&
        BedrockII::getSpecifierBits(Global->getTargetFlags()) == 64);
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

  // An index of 1 is the size of a vector or a predicate.
  case ISD::VSCALE:
  case ISD::MUL: {
    int64_t Step = Bytes == BedrockII::PBYTES
                       ? 2
                       : 16 * BedrockII::getScaleVectors(Bytes);
    if (!Step || !CanHaveIndex)
      break;
    if (N.getOpcode() == ISD::MUL) {
      if (N.getOperand(1).getOpcode() != ISD::VSCALE ||
          N.getOperand(1).getConstantOperandVal(0) != uint64_t(Step))
        break;
      A.Index = N.getOperand(0);
      return true;
    }
    int64_t Count = N.getConstantOperandAPInt(0).getSExtValue();
    if (Count % Step != 0)
      break;
    A.Index = getConstantBefore(Count / Step, SDLoc(N), N.getNode());
    return true;
  }

  case ISD::SHL: {
    auto *C = dyn_cast<ConstantSDNode>(N.getOperand(1));
    if (Bytes == 1 || Bytes >= BedrockII::VBYTES || !C ||
        C->getZExtValue() != Log2_32(Bytes) ||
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

/// The number of elements of each size for a vscale of 1.
static constexpr std::pair<int64_t, unsigned> AddVectorOpcodes[] = {
    {16, Bedrock::VECADD_imm_reg_B},
    {8, Bedrock::VECADD_imm_reg_W},
    {4, Bedrock::VECADD_imm_reg_L},
    {2, Bedrock::VECADD_imm_reg_Q}};

/// A constant to select after the node Before. The DAG can have the constant
/// already, for a node that is selected later still, and then it stays there.
SDValue BedrockDAGToDAGISel::getConstantBefore(int64_t Value, const SDLoc &DL,
                                               SDNode *Before) {
  SDValue C = CurDAG->getSignedConstant(Value, DL, MVT::i64);
  if (C->getNodeId() == -1 ||
      getUninvalidatedNodeId(C.getNode()) > getUninvalidatedNodeId(Before)) {
    CurDAG->RepositionNode(Before->getIterator(), C.getNode());
    C->setNodeId(Before->getNodeId());
    InvalidateNodeId(C.getNode());
  }
  return C;
}

/// vscale * Multiplier. A constant that it needs goes before the node Before.
SDValue BedrockDAGToDAGISel::getVScale(int64_t Multiplier, const SDLoc &DL,
                                       SDNode *Before) {
  auto Node = [&](unsigned Opcode, ArrayRef<SDValue> Ops) {
    return SDValue(CurDAG->getMachineNode(Opcode, DL, MVT::i64, Ops), 0);
  };
  auto Immediate = [&](int64_t Value) {
    return CurDAG->getSignedTargetConstant(Value, DL, MVT::i64);
  };
  if (Multiplier % 2 != 0)
    return Node(Bedrock::SHR_imm_reg_Q,
                {Immediate(1), getVScale(2 * Multiplier, DL, Before)});
  switch (Multiplier) {
  case 2:
    return Node(Bedrock::VECNT_reg_Q, {});
  case 4:
    return Node(Bedrock::VECNT_reg_L, {});
  case 8:
    return Node(Bedrock::VECNT_reg_W, {});
  case 16:
    return Node(Bedrock::VECNT_reg_B, {});
  }
  for (auto [Step, Opcode] : AddVectorOpcodes)
    if (Multiplier % Step == 0 && isInt<8>(Multiplier / Step))
      return Node(Opcode, {Immediate(Multiplier / Step),
                           Node(Bedrock::CLR_reg_q, {})});
  return Node(Bedrock::MUL_reg_reg_Q,
              {getConstantBefore(Multiplier / 2, DL, Before),
               Node(Bedrock::VECNT_reg_Q, {})});
}

/// VECADD adds a constant number of vectors.
bool BedrockDAGToDAGISel::trySelectAddVectors(SDNode *N) {
  if (N->getOpcode() != ISD::ADD || N->getValueType(0) != MVT::i64 ||
      N->getOperand(1).getOpcode() != ISD::VSCALE)
    return false;
  int64_t Amount =
      N->getOperand(1).getConstantOperandAPInt(0).getSExtValue();
  for (auto [Step, Opcode] : AddVectorOpcodes) {
    if (Amount % Step != 0 || !isInt<8>(Amount / Step))
      continue;
    CurDAG->SelectNodeTo(
        N, Opcode, MVT::i64,
        CurDAG->getSignedTargetConstant(Amount / Step, SDLoc(N), MVT::i64),
        N->getOperand(0));
    return true;
  }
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

/// VMOVUZIP and VMOVZIP of a tuple of vectors.
void BedrockDAGToDAGISel::selectStructures(SDNode *N) {
  using namespace Bedrock;
  static constexpr unsigned Loads[3][4] = {
      {VMOVUZIP_ea_pair_B, VMOVUZIP_ea_pair_W, VMOVUZIP_ea_pair_L,
       VMOVUZIP_ea_pair_Q},
      {VMOVUZIP_ea_trio_B, VMOVUZIP_ea_trio_W, VMOVUZIP_ea_trio_L,
       VMOVUZIP_ea_trio_Q},
      {VMOVUZIP_ea_quad_B, VMOVUZIP_ea_quad_W, VMOVUZIP_ea_quad_L,
       VMOVUZIP_ea_quad_Q}};
  static constexpr unsigned Stores[3][4] = {
      {VMOVZIP_pair_ea_B, VMOVZIP_pair_ea_W, VMOVZIP_pair_ea_L,
       VMOVZIP_pair_ea_Q},
      {VMOVZIP_trio_ea_B, VMOVZIP_trio_ea_W, VMOVZIP_trio_ea_L,
       VMOVZIP_trio_ea_Q},
      {VMOVZIP_quad_ea_B, VMOVZIP_quad_ea_W, VMOVZIP_quad_ea_L,
       VMOVZIP_quad_ea_Q}};
  static constexpr unsigned Classes[] = {VRPairRegClassID, VRTrioRegClassID,
                                         VRQuadRegClassID};
  static constexpr unsigned Parts[] = {vsub0, vsub1, vsub2, vsub3};
  SDLoc DL(N);
  bool IsLoad = N->getNumValues() > 1;
  // The chain, the address, the predicate, and the vectors of a store.
  unsigned Count = IsLoad ? N->getNumValues() - 1 : N->getNumOperands() - 3;
  MVT VT = (IsLoad ? SDValue(N, 0) : N->getOperand(3)).getSimpleValueType();
  unsigned Size = Log2_32(VT.getScalarSizeInBits() / 8);
  SDValue EA[5];
  selectEA(N->getOperand(1), BedrockII::VBYTES + Count - 1, EA);
  SmallVector<SDValue> Ops = {N->getOperand(2)};
  if (!IsLoad) {
    SmallVector<SDValue> Tuple = {
        CurDAG->getTargetConstant(Classes[Count - 2], DL, MVT::i32)};
    for (unsigned I = 0; I != Count; ++I) {
      Tuple.push_back(N->getOperand(3 + I));
      Tuple.push_back(CurDAG->getTargetConstant(Parts[I], DL, MVT::i32));
    }
    Ops.push_back(SDValue(CurDAG->getMachineNode(TargetOpcode::REG_SEQUENCE, DL,
                                                 MVT::Untyped, Tuple),
                          0));
  }
  Ops.append(std::begin(EA), std::end(EA));
  Ops.push_back(N->getOperand(0));
  MachineSDNode *New =
      IsLoad ? CurDAG->getMachineNode(Loads[Count - 2][Size], DL,
                                      {MVT::Untyped, MVT::Other}, Ops)
             : CurDAG->getMachineNode(Stores[Count - 2][Size], DL, MVT::Other,
                                      Ops);
  CurDAG->setNodeMemRefs(New, {cast<MemSDNode>(N)->getMemOperand()});
  if (IsLoad)
    for (unsigned I = 0; I != Count; ++I)
      ReplaceUses(SDValue(N, I), CurDAG->getTargetExtractSubreg(
                                     Parts[I], DL, VT, SDValue(New, 0)));
  ReplaceUses(SDValue(N, N->getNumValues() - 1),
              SDValue(New, New->getNumValues() - 1));
  CurDAG->RemoveDeadNode(N);
}

/// VGATHER and VSCATTER start with no element completed.
void BedrockDAGToDAGISel::selectGatherScatter(SDNode *N) {
  using namespace Bedrock;
  // An element that holds an address has 32 or 64 bits.
  static constexpr unsigned Instructions[8][4] = {
      {VGATHER_stride_B,
       VGATHER_stride_W,
       VGATHER_stride_L,
       VGATHER_stride_Q},
      {VGATHER_scaled_B,
       VGATHER_scaled_W,
       VGATHER_scaled_L,
       VGATHER_scaled_Q},
      {VGATHER_base_index_B,
       VGATHER_base_index_W,
       VGATHER_base_index_L,
       VGATHER_base_index_Q},
      {0, 0, VGATHER_index_L, VGATHER_index_Q},
      {VSCATTER_stride_B,
       VSCATTER_stride_W,
       VSCATTER_stride_L,
       VSCATTER_stride_Q},
      {VSCATTER_scaled_B,
       VSCATTER_scaled_W,
       VSCATTER_scaled_L,
       VSCATTER_scaled_Q},
      {VSCATTER_base_index_B,
       VSCATTER_base_index_W,
       VSCATTER_base_index_L,
       VSCATTER_base_index_Q},
      {0, 0, VSCATTER_index_L, VSCATTER_index_Q}};
  unsigned Form = 0;
  switch (N->getOpcode()) {
  case BedrockISD::GATHER_STRIDE:
    Form = 0;
    break;
  case BedrockISD::GATHER_SCALED:
    Form = 1;
    break;
  case BedrockISD::GATHER_INDEX:
    Form = 2;
    break;
  case BedrockISD::GATHER_ADDRESS:
    Form = 3;
    break;
  case BedrockISD::SCATTER_STRIDE:
    Form = 4;
    break;
  case BedrockISD::SCATTER_SCALED:
    Form = 5;
    break;
  case BedrockISD::SCATTER_INDEX:
    Form = 6;
    break;
  case BedrockISD::SCATTER_ADDRESS:
    Form = 7;
    break;
  default:
    llvm_unreachable("not a gather or a scatter");
  }
  SDLoc DL(N);
  bool IsScatter = Form >= 4;
  MVT VT = (IsScatter ? N->getOperand(1) : SDValue(N, 0)).getSimpleValueType();
  unsigned Size = Log2_32(VT.getScalarSizeInBits() / 8);
  SDValue Completion(CurDAG->getMachineNode(PFALSE_reg, DL, MVT::nxv16i1), 0);
  SmallVector<SDValue> Ops;
  if (IsScatter)
    Ops = {N->getOperand(4), Completion, N->getOperand(1), N->getOperand(2),
           N->getOperand(3), N->getOperand(0)};
  else
    Ops = {N->getOperand(3), Completion, N->getOperand(1), N->getOperand(2),
           N->getOperand(4), N->getOperand(0)};
  if (Form % 4 == 3)
    Ops.erase(Ops.begin() + (IsScatter ? 3 : 2)); // The base.
  SDVTList Types = IsScatter
                       ? CurDAG->getVTList(MVT::nxv16i1, MVT::Other)
                       : CurDAG->getVTList(MVT::nxv16i1, VT, MVT::Other);
  MachineSDNode *New =
      CurDAG->getMachineNode(Instructions[Form][Size], DL, Types, Ops);
  CurDAG->setNodeMemRefs(New, {cast<MemSDNode>(N)->getMemOperand()});
  // The predicate of the completed elements has no use.
  for (unsigned I = 0; I != N->getNumValues(); ++I)
    ReplaceUses(SDValue(N, I), SDValue(New, I + 1));
  CurDAG->RemoveDeadNode(N);
}

void BedrockDAGToDAGISel::selectCall(SDNode *N) {
  bool IsTail = N->getOpcode() == BedrockISD::TAIL_CALL;
  SDValue Callee = N->getOperand(1);
  bool IsSymbol = Callee.getOpcode() == ISD::TargetGlobalAddress ||
                  Callee.getOpcode() == ISD::TargetExternalSymbol;
  unsigned Opcode =
      IsTail ? (IsSymbol ? Bedrock::TAIL_rel : Bedrock::TAIL_reg)
             : (IsSymbol ? Bedrock::CALL_rel19 : Bedrock::CALL_reg);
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
    if (trySelectAddVectors(N) || trySelectLEA(N))
      return;
    break;
  case ISD::VSCALE:
    ReplaceNode(N, getVScale(N->getConstantOperandAPInt(0).getSExtValue(),
                             SDLoc(N), N)
                       .getNode());
    return;
  case ISD::INTRINSIC_WO_CHAIN: {
    if (N->getConstantOperandVal(0) != Intrinsic::bedrock_ploop)
      break;
    // The operand of size: the bytes of an element are 16 over the elements.
    SDLoc DL(N);
    MVT VT = N->getSimpleValueType(2);
    unsigned Size = Log2_32(16 / VT.getVectorMinNumElements());
    ReplaceNode(N, CurDAG->getMachineNode(
                       Bedrock::PLOOP_NEXT, DL, {MVT::i64, MVT::i64, VT},
                       {N->getOperand(1), N->getOperand(2), N->getOperand(3),
                        CurDAG->getTargetConstant(Size, DL, MVT::i32)}));
    return;
  }
  case BedrockISD::GATHER_STRIDE:
  case BedrockISD::GATHER_SCALED:
  case BedrockISD::GATHER_INDEX:
  case BedrockISD::GATHER_ADDRESS:
  case BedrockISD::SCATTER_STRIDE:
  case BedrockISD::SCATTER_SCALED:
  case BedrockISD::SCATTER_INDEX:
  case BedrockISD::SCATTER_ADDRESS:
    selectGatherScatter(N);
    return;
  case BedrockISD::LOAD_STRUCTURES2:
  case BedrockISD::LOAD_STRUCTURES3:
  case BedrockISD::LOAD_STRUCTURES4:
  case BedrockISD::STORE_STRUCTURES2:
  case BedrockISD::STORE_STRUCTURES3:
  case BedrockISD::STORE_STRUCTURES4:
    selectStructures(N);
    return;
  case BedrockISD::CALL:
  case BedrockISD::TAIL_CALL:
    selectCall(N);
    return;
  }
  SelectCode(N);
}
