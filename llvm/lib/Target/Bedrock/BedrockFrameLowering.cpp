//===-- BedrockFrameLowering.cpp - Bedrock stack frames -------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "BedrockFrameLowering.h"
#include "BedrockMachineFunctionInfo.h"
#include "BedrockSubtarget.h"
#include "MCTargetDesc/BedrockBaseInfo.h"
#include "llvm/BinaryFormat/Dwarf.h"
#include "llvm/CodeGen/CFIInstBuilder.h"
#include "llvm/CodeGen/LivePhysRegs.h"
#include "llvm/CodeGen/MachineFrameInfo.h"
#include "llvm/CodeGen/MachineFunction.h"
#include "llvm/CodeGen/MachineInstrBuilder.h"
#include "llvm/CodeGen/MachineRegisterInfo.h"
#include "llvm/CodeGen/RegisterScavenging.h"
#include "llvm/Support/LEB128.h"
#include "llvm/Target/TargetMachine.h"

using namespace llvm;

static constexpr unsigned ReturnAddressBytes = 8;
static constexpr unsigned SlotBytes = 8;
static constexpr unsigned FrameAlignment = 16;

// The areas for calls are multiples of 8 bytes.
BedrockFrameLowering::BedrockFrameLowering()
    : TargetFrameLowering(StackGrowsDown, Align(8), /*LocalAreaOffset=*/0,
                          /*TransientStackAlignment=*/Align(8)) {}

bool BedrockFrameLowering::isRealigned(const MachineFunction &MF) const {
  return MF.getFrameInfo().getMaxAlign() > Align(FrameAlignment);
}

// The place of the local objects does not depend on VLEN from there.
bool BedrockFrameLowering::hasBasePointer(const MachineFunction &MF) const {
  return isRealigned(MF) ||
         (MF.getFrameInfo().hasVarSizedObjects() &&
          MF.getSubtarget<BedrockSubtarget>().hasVECTOR());
}

bool BedrockFrameLowering::hasFPImpl(const MachineFunction &MF) const {
  const MachineFrameInfo &MFI = MF.getFrameInfo();
  return MF.getTarget().Options.DisableFramePointerElim(MF) ||
         isRealigned(MF) || MFI.hasVarSizedObjects() ||
         MFI.isFrameAddressTaken();
}

bool BedrockFrameLowering::hasReservedCallFrame(
    const MachineFunction &MF) const {
  return !MF.getFrameInfo().hasVarSizedObjects() && !isRealigned(MF);
}

void BedrockFrameLowering::adjustSP(MachineBasicBlock &MBB,
                                    MachineBasicBlock::iterator I,
                                    const DebugLoc &DL, int64_t Amount,
                                    MachineInstr::MIFlag Flag) const {
  if (Amount == 0)
    return;
  const TargetInstrInfo &TII = *MBB.getParent()->getSubtarget().getInstrInfo();
  bool Down = Amount < 0;
  int64_t Bytes = Down ? -Amount : Amount;
  if (Bytes == 8) {
    BuildMI(MBB, I, DL, TII.get(Down ? Bedrock::SUB_sp_dec8
                                     : Bedrock::ADD_sp_inc8))
        .setMIFlag(Flag);
    return;
  }
  if (!isInt<32>(Bytes))
    report_fatal_error("the stack frame is larger than 2 GiB");
  unsigned Opcode =
      isUInt<8>(Bytes)  ? (Down ? Bedrock::SUB_sp_imm8 : Bedrock::ADD_sp_imm8)
      : isInt<16>(Bytes) ? (Down ? Bedrock::SUB_sp_imm_I16
                                 : Bedrock::ADD_sp_imm_I16)
                         : (Down ? Bedrock::SUB_sp_imm_I32
                                 : Bedrock::ADD_sp_imm_I32);
  BuildMI(MBB, I, DL, TII.get(Opcode)).addImm(Bytes).setMIFlag(Flag);
}

/// If the frame has an area for vectors and predicates.
static bool hasScalableObjects(const MachineFunction &MF) {
  const MachineFrameInfo &MFI = MF.getFrameInfo();
  for (int FI = MFI.getObjectIndexBegin(); FI != MFI.getObjectIndexEnd(); ++FI)
    if (MFI.getStackID(FI) == TargetStackID::ScalableVector &&
        !MFI.isDeadObjectIndex(FI))
      return true;
  return false;
}

void BedrockFrameLowering::addScalable(MachineBasicBlock &MBB,
                                       MachineBasicBlock::iterator I,
                                       const DebugLoc &DL, Register Reg,
                                       int64_t Amount,
                                       MachineInstr::MIFlag Flag) const {
  assert(Amount % PredicateBytes == 0 && "a part of a predicate");
  const TargetInstrInfo &TII = *MBB.getParent()->getSubtarget().getInstrInfo();
  // The steps are a vector of bytes and one of quadwords: the bytes of a vector
  // and of a predicate.
  for (auto [Opcode, Step] :
       {std::pair(Bedrock::VECADD_imm_reg_B, int64_t(VectorBytes)),
        std::pair(Bedrock::VECADD_imm_reg_Q, int64_t(PredicateBytes))}) {
    int64_t Count = Amount / Step;
    Amount -= Count * Step;
    while (Count) {
      int64_t Part = std::clamp<int64_t>(Count, -128, 127);
      BuildMI(MBB, I, DL, TII.get(Opcode), Reg)
          .addImm(Part)
          .addReg(Reg)
          .setMIFlag(Flag);
      Count -= Part;
    }
  }
}

static bool isPushed(MCRegister Reg) {
  return Bedrock::GPR64RegClass.contains(Reg) ||
         Bedrock::FPR64RegClass.contains(Reg);
}

/// The saved registers that a push saves. The others come after them.
static ArrayRef<CalleeSavedInfo> getPushed(ArrayRef<CalleeSavedInfo> CSI) {
  return CSI.take_while(
      [](const CalleeSavedInfo &CS) { return isPushed(CS.getReg()); });
}

/// The bytes from the return address to the area for vectors, which is as
/// aligned as the return address.
static uint64_t getScalableTop(const MachineFunction &MF) {
  return alignTo(getPushed(MF.getFrameInfo().getCalleeSavedInfo()).size() *
                     SlotBytes,
                 FrameAlignment);
}

static uint64_t getScalableBytes(const MachineFunction &MF) {
  return MF.getInfo<BedrockMachineFunctionInfo>()->ScalableBytes;
}

/// The bytes that the frame leaves out above the area for vectors. The local
/// objects keep their alignment.
static uint64_t getScalablePadding(const MachineFunction &MF) {
  size_t Pushed = getPushed(MF.getFrameInfo().getCalleeSavedInfo()).size();
  return getScalableBytes(MF) && Pushed % 2 ? FrameAlignment : 0;
}

/// A general register that the prologue or the epilogue can change at I. One
/// that is pushed holds nothing that the function needs there.
static MCRegister findScratch(const MachineBasicBlock &MBB,
                              MachineBasicBlock::const_iterator I,
                              ArrayRef<CalleeSavedInfo> CSI) {
  const MachineFunction &MF = *MBB.getParent();
  const MachineRegisterInfo &MRI = MF.getRegInfo();
  for (const CalleeSavedInfo &CS : CSI)
    if (Bedrock::GPR64RegClass.contains(CS.getReg()) &&
        !MRI.isReserved(CS.getReg()))
      return CS.getReg();
  LivePhysRegs Live(*MF.getSubtarget().getRegisterInfo());
  Live.addLiveOuts(MBB);
  for (auto J = MBB.end(); J != I;)
    Live.stepBackward(*--J);
  for (MCRegister Reg : Bedrock::TailGPR64RegClass)
    if (Live.available(MRI, Reg))
      return Reg;
  return MCRegister();
}

bool BedrockFrameLowering::canUseAsPrologue(
    const MachineBasicBlock &MBB) const {
  return !hasScalableObjects(*MBB.getParent()) ||
         findScratch(MBB, MBB.begin(), {});
}

bool BedrockFrameLowering::canUseAsEpilogue(
    const MachineBasicBlock &MBB) const {
  return !hasScalableObjects(*MBB.getParent()) ||
         findScratch(MBB, MBB.getFirstTerminator(), {});
}

/// The saved registers that no push saves, by their addresses.
static SmallVector<CalleeSavedInfo, 8>
getSavedScalable(const MachineFunction &MF) {
  const MachineFrameInfo &MFI = MF.getFrameInfo();
  ArrayRef<CalleeSavedInfo> CSI = MFI.getCalleeSavedInfo();
  SmallVector<CalleeSavedInfo, 8> Saved(CSI.drop_front(getPushed(CSI).size()));
  sort(Saved, [&](const CalleeSavedInfo &A, const CalleeSavedInfo &B) {
    return MFI.getObjectOffset(A.getFrameIdx()) <
           MFI.getObjectOffset(B.getFrameIdx());
  });
  return Saved;
}

/// The bytes that the frame has between the pushed registers and the area for
/// vectors when the prologue makes that area. Where it stores there, only what
/// aligns it comes first. Otherwise it is the whole rest, in one step.
static uint64_t getBytesBeforeScalable(const MachineFunction &MF,
                                       uint64_t FixedBytes) {
  uint64_t Pushed =
      getPushed(MF.getFrameInfo().getCalleeSavedInfo()).size() * SlotBytes;
  return (getSavedScalable(MF).empty() ? FixedBytes : getScalableTop(MF)) -
         Pushed;
}

int64_t BedrockFrameLowering::moveScalable(MachineBasicBlock &MBB,
                                           MachineBasicBlock::iterator I,
                                           const DebugLoc &DL, Register Address,
                                           Move Which,
                                           MachineInstr::MIFlag Flag) const {
  using BedrockISA::EAUpdate;
  MachineFunction &MF = *MBB.getParent();
  const MachineFrameInfo &MFI = MF.getFrameInfo();
  const TargetInstrInfo &TII = *MF.getSubtarget().getInstrInfo();
  SmallVector<CalleeSavedInfo, 8> Saved = getSavedScalable(MF);
  int64_t Place = -int64_t(getScalableBytes(MF));
  bool HasMask = false;
  for (auto [N, CS] : enumerate(Saved)) {
    int FI = CS.getFrameIdx();
    const int64_t Offset = MFI.getObjectOffset(FI);
    const int64_t Bytes = MFI.getObjectSize(FI);
    addScalable(MBB, I, DL, Address, Offset - Place, Flag);
    // The access steps to what comes next: another one, or the top.
    const int64_t End = Offset + Bytes;
    const bool Steps =
        N + 1 != Saved.size()
            ? MFI.getObjectOffset(Saved[N + 1].getFrameIdx()) == End
            : Which == Move::Restore && End == 0;
    Place = Steps ? End : Offset;

    MCRegister Reg = CS.getReg();
    const bool IsVector = Bedrock::VRRegClass.contains(Reg);
    if (IsVector && !HasMask) {
      BuildMI(MBB, I, DL, TII.get(Bedrock::PTRUE_reg_B), Bedrock::P7)
          .setMIFlag(Flag);
      HasMask = true;
    }
    MachineInstrBuilder MIB;
    if (Which == Move::Save) {
      MIB = BuildMI(MBB, I, DL,
                    TII.get(IsVector ? Bedrock::VMOV_reg_ea_B
                                     : Bedrock::PMOV_reg_ea));
      if (IsVector)
        MIB.addReg(Bedrock::P7);
      MIB.addReg(Reg, RegState::Kill);
    } else {
      MIB = BuildMI(MBB, I, DL,
                    TII.get(IsVector ? Bedrock::VMOVZ_ea_reg_B
                                     : Bedrock::PMOV_ea_reg),
                    Reg);
      if (IsVector)
        MIB.addReg(Bedrock::P7);
    }
    MIB.addReg(Register())
        .addReg(Address)
        .addReg(Register())
        .addImm(BedrockII::makeEAMode(Steps ? EAUpdate::IncrementBase
                                            : EAUpdate::None))
        .addImm(0)
        .addMemOperand(MF.getMachineMemOperand(
            MachinePointerInfo::getFixedStack(MF, FI),
            Which == Move::Save ? MachineMemOperand::MOStore
                                : MachineMemOperand::MOLoad,
            LocationSize::precise(TypeSize::getScalable(Bytes)),
            MFI.getObjectAlign(FI)))
        .setMIFlag(Flag);
    if (Steps)
      MIB.addReg(Address, RegState::ImplicitDefine);
  }
  return Place;
}

static bool isFloating(MCRegister Reg) {
  return Bedrock::FPR64RegClass.contains(Reg);
}

/// The number of a saved register in its class.
static unsigned getNumber(MCRegister Reg) {
  return Reg - (isFloating(Reg) ? Bedrock::F0 : Bedrock::R0);
}

/// The register that the same push saves as R, or none.
static MCRegister getPairSecond(ArrayRef<CalleeSavedInfo> CSI, unsigned I) {
  if (getNumber(CSI[I].getReg()) % 2 == 0 && I + 1 != CSI.size() &&
      CSI[I + 1].getReg() == CSI[I].getReg() + 1)
    return CSI[I + 1].getReg();
  return MCRegister();
}

bool BedrockFrameLowering::assignCalleeSavedSpillSlots(
    MachineFunction &MF, const TargetRegisterInfo *TRI,
    std::vector<CalleeSavedInfo> &CSI) const {
  // The frame record comes first, and the floating-point registers last. Before
  // them is a general register whose pair is not saved.
  auto Order = [&](const CalleeSavedInfo &CS) {
    MCRegister Reg = CS.getReg();
    if (Reg == FramePointer && hasFP(MF))
      return 0u;
    if (!isPushed(Reg))
      return 256u + Reg.id();
    unsigned Number = getNumber(Reg);
    if (isFloating(Reg))
      return 128u + Number;
    MCRegister Other = Bedrock::R0 + (Number ^ 1);
    bool HasPair = !(Other == FramePointer && hasFP(MF)) &&
                   any_of(CSI, [&](const CalleeSavedInfo &O) {
                     return O.getReg() == Other;
                   });
    return (HasPair ? 32u : 64u) + Number;
  };
  SmallVector<std::pair<unsigned, CalleeSavedInfo>, 8> Ordered;
  for (const CalleeSavedInfo &CS : CSI)
    Ordered.emplace_back(Order(CS), CS);
  sort(Ordered, less_first());

  int64_t Offset = 0;
  for (auto [CS, Next] : zip_equal(CSI, Ordered)) {
    CS = Next.second;
    if (!isPushed(CS.getReg())) {
      unsigned Bytes = Bedrock::VRRegClass.contains(CS.getReg())
                           ? VectorBytes
                           : PredicateBytes;
      int FI = MF.getFrameInfo().CreateSpillStackObject(Bytes, Align(Bytes));
      MF.getFrameInfo().setStackID(FI, TargetStackID::ScalableVector);
      CS.setFrameIdx(FI);
      continue;
    }
    Offset -= SlotBytes;
    CS.setFrameIdx(
        MF.getFrameInfo().CreateFixedSpillStackObject(SlotBytes, Offset));
  }
  return true;
}

bool BedrockFrameLowering::spillCalleeSavedRegisters(
    MachineBasicBlock &MBB, MachineBasicBlock::iterator I,
    ArrayRef<CalleeSavedInfo> CSI, const TargetRegisterInfo *TRI) const {
  const TargetInstrInfo &TII = *MBB.getParent()->getSubtarget().getInstrInfo();
  DebugLoc DL;
  // An argument can be in none of these, but the function can read the frame
  // pointer.
  auto Kill = [&](MCRegister Reg) {
    return getKillRegState(!MBB.getParent()->getRegInfo().isReserved(Reg));
  };
  ArrayRef<CalleeSavedInfo> Pushed = getPushed(CSI);
  for (const CalleeSavedInfo &CS : CSI)
    MBB.addLiveIn(CS.getReg());
  for (unsigned N = 0; N != Pushed.size(); ++N) {
    MCRegister Reg = Pushed[N].getReg();
    if (MCRegister Second = getPairSecond(Pushed, N)) {
      BuildMI(MBB, I, DL,
              TII.get(isFloating(Reg) ? Bedrock::FPUSHP_pair
                                      : Bedrock::PUSHP_pair))
          .addImm(getNumber(Reg) / 2)
          .addReg(Reg, RegState::Implicit | Kill(Reg))
          .addReg(Second, RegState::Implicit | Kill(Second))
          .setMIFlag(MachineInstr::FrameSetup);
      ++N;
      continue;
    }
    BuildMI(MBB, I, DL, TII.get(Bedrock::PUSH_reg))
        .addReg(Reg, Kill(Reg))
        .setMIFlag(MachineInstr::FrameSetup);
  }
  // The prologue stores the others when it has made their area.
  return true;
}

bool BedrockFrameLowering::restoreCalleeSavedRegisters(
    MachineBasicBlock &MBB, MachineBasicBlock::iterator I,
    MutableArrayRef<CalleeSavedInfo> CSI, const TargetRegisterInfo *TRI) const {
  const TargetInstrInfo &TII = *MBB.getParent()->getSubtarget().getInstrInfo();
  DebugLoc DL = I != MBB.end() ? I->getDebugLoc() : DebugLoc();
  ArrayRef<CalleeSavedInfo> Pushed =
      getPushed(ArrayRef<CalleeSavedInfo>(CSI));
  // Each pop goes before those that are there.
  for (unsigned N = 0; N != Pushed.size(); ++N) {
    MCRegister Reg = Pushed[N].getReg();
    if (MCRegister Second = getPairSecond(Pushed, N)) {
      I = BuildMI(MBB, I, DL,
                  TII.get(isFloating(Reg) ? Bedrock::RESTORE_FPAIR
                                          : Bedrock::RESTORE_PAIR))
              .addImm(getNumber(Reg) / 2)
              .addReg(Reg, RegState::ImplicitDefine)
              .addReg(Second, RegState::ImplicitDefine)
              .setMIFlag(MachineInstr::FrameDestroy);
      ++N;
      continue;
    }
    I = BuildMI(MBB, I, DL, TII.get(Bedrock::POP_reg), Reg)
            .setMIFlag(MachineInstr::FrameDestroy);
  }
  return true;
}

uint64_t BedrockFrameLowering::getFrameBytes(const MachineFunction &MF) const {
  const MachineFrameInfo &MFI = MF.getFrameInfo();
  uint64_t Bytes = alignTo(MFI.getStackSize(), SlotBytes);
  // Each call makes its area at a multiple of 16. The offsets of the local
  // objects are aligned from the top of the frame, so the bottom of a realigned
  // one has to be as aligned as they are.
  if (!hasReservedCallFrame(MF))
    return alignTo(Bytes, std::max(Align(FrameAlignment), MFI.getMaxAlign()));
  uint64_t CallBytes = MFI.getMaxCallFrameSize();
  if (!CallBytes)
    return Bytes;
  // Nothing is in the last slot of the area, so a saved register can be there
  // when no call has stack arguments.
  if (CallBytes > SlotBytes)
    Bytes += CallBytes;
  return alignTo(Bytes + SlotBytes, FrameAlignment) - SlotBytes;
}

namespace {
/// A DWARF expression that adds to an address.
class AddressExpression {
  SmallString<32> Bytes;

  void op(unsigned Op) { Bytes.push_back(Op); }
  void number(int64_t Value) {
    op(dwarf::DW_OP_consts);
    raw_svector_ostream OS(Bytes);
    encodeSLEB128(Value, OS);
  }

public:
  void addRegister(unsigned Number) {
    op(dwarf::DW_OP_breg0 + Number);
    op(0);
  }

  void add(StackOffset Offset) {
    if (Offset.getFixed()) {
      number(Offset.getFixed());
      op(dwarf::DW_OP_plus);
    }
    if (!Offset.getScalable())
      return;
    // VSTATUS.VLEN is bits 2:0, and vscale is 1 shifted left by it.
    constexpr unsigned VSTATUS = 59;
    number(Offset.getScalable());
    op(dwarf::DW_OP_bregx);
    raw_svector_ostream OS(Bytes);
    encodeULEB128(VSTATUS, OS);
    op(0);
    op(dwarf::DW_OP_lit7);
    op(dwarf::DW_OP_and);
    op(dwarf::DW_OP_shl);
    op(dwarf::DW_OP_plus);
  }

  /// The instruction of the call frame information that has the expression.
  std::string getEscape(ArrayRef<unsigned> Instruction) const {
    std::string Result(Instruction.begin(), Instruction.end());
    raw_string_ostream OS(Result);
    encodeULEB128(Bytes.size(), OS);
    OS << Bytes;
    return Result;
  }
};
} // namespace

/// CFA is SP plus Offset.
static void buildDefCFAFromSP(CFIInstBuilder &CFI, StackOffset Offset) {
  constexpr unsigned SP = 16;
  AddressExpression Expression;
  Expression.addRegister(SP);
  Expression.add(Offset);
  CFI.buildEscape(Expression.getEscape({dwarf::DW_CFA_def_cfa_expression}));
}

// The assembler has no initial state for it.
void BedrockFrameLowering::emitEntryCFI(CFIInstBuilder &CFI) {
  CFI.buildDefCFA(Bedrock::SP, ReturnAddressBytes);
  CFI.buildOffset(Bedrock::PC, -int64_t(ReturnAddressBytes));
}

void BedrockFrameLowering::emitPrologue(MachineFunction &MF,
                                        MachineBasicBlock &MBB) const {
  constexpr MachineInstr::MIFlag Flag = MachineInstr::FrameSetup;
  MachineFrameInfo &MFI = MF.getFrameInfo();
  const TargetInstrInfo &TII = *MF.getSubtarget().getInstrInfo();
  MachineBasicBlock::iterator I = MBB.begin();
  DebugLoc DL;
  const bool HasMoves = MF.needsFrameMoves();
  const bool HasFP = hasFP(MF);

  const uint64_t FrameBytes = getFrameBytes(MF);
  MFI.setStackSize(FrameBytes);

  CFIInstBuilder CFI(MBB, I, Flag);
  if (HasMoves)
    emitEntryCFI(CFI);

  // The pushes are already there.
  ArrayRef<CalleeSavedInfo> CSI = getPushed(MFI.getCalleeSavedInfo());
  uint64_t Pushed = 0;
  for (unsigned N = 0; N != CSI.size(); ++N) {
    unsigned First = N;
    if (getPairSecond(CSI, N))
      ++N;
    Pushed = (N + 1) * SlotBytes;
    CFI.setInsertPoint(++I);
    if (HasMoves) {
      if (!HasFP || First == 0)
        CFI.buildDefCFAOffset(Pushed + ReturnAddressBytes);
      for (const CalleeSavedInfo &CS : CSI.slice(First, N + 1 - First))
        CFI.buildOffset(CS.getReg(), MFI.getObjectOffset(CS.getFrameIdx()) -
                                         ReturnAddressBytes);
    }
    if (!HasFP || First != 0)
      continue;
    BuildMI(MBB, I, DL, TII.get(Bedrock::MOV_from_sp), FramePointer)
        .setMIFlag(Flag);
    if (HasMoves)
      CFI.buildDefCFARegister(FramePointer);
  }

  const uint64_t FixedBytes = FrameBytes + getScalablePadding(MF);
  const uint64_t ScalableBytes = getScalableBytes(MF);
  const uint64_t Before =
      ScalableBytes ? getBytesBeforeScalable(MF, FixedBytes)
                    : FixedBytes - Pushed;
  adjustSP(MBB, I, DL, -int64_t(Before), Flag);
  if (HasMoves && !HasFP && Before)
    CFI.buildDefCFAOffset(Pushed + Before + ReturnAddressBytes);
  if (ScalableBytes) {
    MCRegister Scratch = findScratch(MBB, I, CSI);
    assert(Scratch && "no register for the size of the vectors");
    BuildMI(MBB, I, DL, TII.get(Bedrock::MOV_from_sp), Scratch).setMIFlag(Flag);
    addScalable(MBB, I, DL, Scratch, -int64_t(ScalableBytes), Flag);
    BuildMI(MBB, I, DL, TII.get(Bedrock::MOV_to_sp))
        .addReg(Scratch)
        .setMIFlag(Flag);
    if (HasMoves && !HasFP)
      buildDefCFAFromSP(CFI,
                        StackOffset::get(Pushed + Before + ReturnAddressBytes,
                                         ScalableBytes));
    moveScalable(MBB, I, DL, Scratch, Move::Save, Flag);
    if (HasMoves)
      for (const CalleeSavedInfo &CS : getSavedScalable(MF)) {
        // The expression starts with CFA.
        AddressExpression Expression;
        Expression.add(StackOffset::get(
            -int64_t(getScalableTop(MF) + ReturnAddressBytes),
            MFI.getObjectOffset(CS.getFrameIdx())));
        CFI.buildEscape(Expression.getEscape(
            {dwarf::DW_CFA_expression,
             unsigned(MF.getSubtarget().getRegisterInfo()->getDwarfRegNum(
                 CS.getReg(), /*isEH=*/true))}));
      }
    if (uint64_t After = FixedBytes - Pushed - Before) {
      adjustSP(MBB, I, DL, -int64_t(After), Flag);
      if (HasMoves && !HasFP)
        buildDefCFAFromSP(CFI, StackOffset::get(FixedBytes + ReturnAddressBytes,
                                                ScalableBytes));
    }
  }
  if (!hasBasePointer(MF))
    return;
  BuildMI(MBB, I, DL, TII.get(Bedrock::MOV_from_sp), BasePointer)
      .setMIFlag(Flag);
  if (!isRealigned(MF))
    return;
  const int64_t Mask = -int64_t(MFI.getMaxAlign().value());
  BuildMI(MBB, I, DL,
          TII.get(isInt<8>(Mask)    ? Bedrock::AND_imm_reg_Q_I8
                  : isInt<16>(Mask) ? Bedrock::AND_imm_reg_Q_I16
                                    : Bedrock::AND_imm_reg_Q_I32),
          BasePointer)
      .addImm(Mask)
      .addReg(BasePointer)
      .setMIFlag(Flag);
  BuildMI(MBB, I, DL, TII.get(Bedrock::MOV_to_sp))
      .addReg(BasePointer)
      .setMIFlag(Flag);
}

void BedrockFrameLowering::emitEpilogue(MachineFunction &MF,
                                        MachineBasicBlock &MBB) const {
  constexpr MachineInstr::MIFlag Flag = MachineInstr::FrameDestroy;
  const MachineFrameInfo &MFI = MF.getFrameInfo();
  const TargetInstrInfo &TII = *MF.getSubtarget().getInstrInfo();
  MachineBasicBlock::iterator End = MBB.getFirstTerminator();
  DebugLoc DL = End != MBB.end() ? End->getDebugLoc() : DebugLoc();
  const bool HasMoves = MF.needsFrameMoves();

  // The pops are already there.
  ArrayRef<CalleeSavedInfo> CSI = getPushed(MFI.getCalleeSavedInfo());
  SmallVector<unsigned, 8> Pops;
  for (unsigned N = 0; N != CSI.size(); ++N) {
    Pops.push_back(N);
    if (getPairSecond(CSI, N))
      ++N;
  }
  MachineBasicBlock::iterator I = std::prev(End, Pops.size());
  const uint64_t Pushed = CSI.size() * SlotBytes;

  const uint64_t FixedBytes = MFI.getStackSize() + getScalablePadding(MF);
  const uint64_t ScalableBytes = getScalableBytes(MF);
  const bool IsKnown =
      hasReservedCallFrame(MF) && !(ScalableBytes && hasFP(MF));
  CFIInstBuilder CFI(MBB, I, Flag);
  const uint64_t Before =
      ScalableBytes ? getBytesBeforeScalable(MF, FixedBytes)
                    : FixedBytes - Pushed;
  const bool HasSaved = !getSavedScalable(MF).empty();
  MCRegister Scratch;
  if (IsKnown ? ScalableBytes != 0 : HasSaved)
    Scratch = findScratch(MBB, I, CSI);
  if (IsKnown) {
    // The same steps as in the prologue, from the last one.
    if (ScalableBytes) {
      if (uint64_t After = FixedBytes - Pushed - Before) {
        adjustSP(MBB, I, DL, After, Flag);
        if (HasMoves)
          buildDefCFAFromSP(CFI,
                            StackOffset::get(Pushed + Before + ReturnAddressBytes,
                                             ScalableBytes));
      }
      assert(Scratch && "no register for the size of the vectors");
      BuildMI(MBB, I, DL, TII.get(Bedrock::MOV_from_sp), Scratch)
          .setMIFlag(Flag);
      int64_t Place = moveScalable(MBB, I, DL, Scratch, Move::Restore, Flag);
      addScalable(MBB, I, DL, Scratch, -Place, Flag);
      BuildMI(MBB, I, DL, TII.get(Bedrock::MOV_to_sp))
          .addReg(Scratch, RegState::Kill)
          .setMIFlag(Flag);
      if (HasMoves)
        CFI.buildDefCFA(Bedrock::SP, Pushed + Before + ReturnAddressBytes);
    }
    adjustSP(MBB, I, DL, Before, Flag);
  } else {
    if (HasSaved) {
      // The area is below the pushed registers, and SP is not above it.
      assert(Scratch && "no register for the address of the vectors");
      BuildMI(MBB, I, DL, TII.get(Bedrock::LEA_ea_reg_Q), Scratch)
          .addReg(Register())
          .addReg(FramePointer)
          .addReg(Register())
          .addImm(BedrockII::makeEAMode(BedrockISA::EAUpdate::None))
          .addImm(int64_t(SlotBytes) - int64_t(getScalableTop(MF)))
          .setMIFlag(Flag);
      addScalable(MBB, I, DL, Scratch, -int64_t(ScalableBytes), Flag);
      moveScalable(MBB, I, DL, Scratch, Move::Restore, Flag);
    }
    // SP is not known. The frame record is the first thing that is pushed.
    BuildMI(MBB, I, DL, TII.get(Bedrock::MOV_to_sp))
        .addReg(FramePointer)
        .setMIFlag(Flag);
    adjustSP(MBB, I, DL, -int64_t(Pushed - SlotBytes), Flag);
  }
  if (!HasMoves)
    return;
  if (hasFP(MF))
    CFI.buildDefCFA(Bedrock::SP, Pushed + ReturnAddressBytes);
  else if (Before)
    CFI.buildDefCFAOffset(Pushed + ReturnAddressBytes);
  for (unsigned First : reverse(Pops)) {
    CFI.setInsertPoint(++I);
    CFI.buildDefCFAOffset(First * SlotBytes + ReturnAddressBytes);
  }
}

void BedrockFrameLowering::determineCalleeSaves(MachineFunction &MF,
                                                BitVector &SavedRegs,
                                                RegScavenger *RS) const {
  TargetFrameLowering::determineCalleeSaves(MF, SavedRegs, RS);
  const MachineFrameInfo &MFI = MF.getFrameInfo();
  // Only a push of a pair saves floating-point registers.
  for (unsigned Pair = 0; Pair != 8; ++Pair) {
    MCRegister Even = Bedrock::F0 + 2 * Pair, Odd = Even + 1;
    if (SavedRegs[Even] || SavedRegs[Odd]) {
      SavedRegs.set(Even);
      SavedRegs.set(Odd);
    }
  }
  if (hasFP(MF))
    SavedRegs.set(FramePointer);
  if (hasBasePointer(MF))
    SavedRegs.set(BasePointer);

  // The size of the vectors goes through a register.
  bool HasScalable = hasScalableObjects(MF);
  bool HasPushed = false;
  for (unsigned Reg : SavedRegs.set_bits()) {
    HasScalable |= !isPushed(Reg);
    HasPushed |= Bedrock::GPR64RegClass.contains(Reg) &&
                 !MF.getRegInfo().isReserved(Reg);
  }
  if (!HasScalable || HasPushed)
    return;
  const MachineBasicBlock *Save = MFI.getSavePoints().empty()
                                      ? &MF.front()
                                      : MFI.getSavePoints().begin()->first;
  bool HasScratch = bool(findScratch(*Save, Save->begin(), {}));
  for (const MachineBasicBlock &MBB : MF)
    if (MBB.isReturnBlock())
      HasScratch &= bool(findScratch(MBB, MBB.getFirstTerminator(), {}));
  if (!HasScratch)
    SavedRegs.set(Bedrock::R8);
}

void BedrockFrameLowering::processFunctionBeforeFrameFinalized(
    MachineFunction &MF, RegScavenger *RS) const {
  MachineFrameInfo &MFI = MF.getFrameInfo();
  // The registers that the prologue stores come last, so that one register with
  // steps gives their addresses. Before them are the others of each size, and
  // the vectors come first, which need the most alignment.
  ArrayRef<CalleeSavedInfo> CSI = MFI.getCalleeSavedInfo();
  SmallVector<int, 8> Saved;
  for (const CalleeSavedInfo &CS : CSI.drop_front(getPushed(CSI).size()))
    Saved.push_back(CS.getFrameIdx());
  auto IsPredicate = [&](int FI) {
    return MFI.getObjectSize(FI) < VectorBytes;
  };
  uint64_t Bytes = 0;
  auto Place = [&](int FI) {
    Bytes = alignTo(Bytes + MFI.getObjectSize(FI),
                    IsPredicate(FI) ? PredicateBytes : VectorBytes);
    MFI.setObjectOffset(FI, -int64_t(Bytes));
  };
  for (bool Predicates : {false, true}) {
    for (int FI = 0; FI != MFI.getObjectIndexEnd(); ++FI)
      if (MFI.getStackID(FI) == TargetStackID::ScalableVector &&
          !MFI.isDeadObjectIndex(FI) && IsPredicate(FI) == Predicates &&
          !is_contained(Saved, FI))
        Place(FI);
    if (Predicates) {
      // What aligns the area is above the last ones.
      uint64_t SavedPredicates = count_if(Saved, IsPredicate) * PredicateBytes;
      Bytes = alignTo(Bytes + SavedPredicates, VectorBytes) - SavedPredicates;
    }
    for (int FI : reverse(Saved))
      if (IsPredicate(FI) == Predicates)
        Place(FI);
  }
  assert(Bytes % VectorBytes == 0 && "the bottom of the area is not aligned");
  MF.getInfo<BedrockMachineFunctionInfo>()->ScalableBytes = Bytes;
  // The scalable part of an address can need a register where none is free.
  if (Bytes && RS)
    RS->addScavengingFrameIndex(MFI.CreateSpillStackObject(8, Align(8)));
}

MachineBasicBlock::iterator BedrockFrameLowering::eliminateCallFramePseudoInstr(
    MachineFunction &MF, MachineBasicBlock &MBB,
    MachineBasicBlock::iterator MI) const {
  if (!hasReservedCallFrame(MF)) {
    int64_t Bytes = MI->getOperand(0).getImm();
    adjustSP(MBB, MI, MI->getDebugLoc(),
             MI->getOpcode() == Bedrock::ADJCALLSTACKDOWN ? -Bytes : Bytes);
  }
  return MBB.erase(MI);
}

// The objects with the most uses for their size go nearest to the register that
// addresses them, where a displacement of 8 bits reaches the most uses.
void BedrockFrameLowering::orderFrameObjects(
    const MachineFunction &MF, SmallVectorImpl<int> &Objects) const {
  const MachineFrameInfo &MFI = MF.getFrameInfo();
  DenseMap<int, uint64_t> Uses;
  for (const MachineBasicBlock &MBB : MF)
    for (const MachineInstr &MI : MBB)
      if (!MI.isDebugInstr())
        for (const MachineOperand &MO : MI.operands())
          if (MO.isFI())
            ++Uses[MO.getIndex()];

  // Uses[A] / Size(A) < Uses[B] / Size(B), and then the smaller alignment.
  auto Size = [&](int FI) {
    return std::max<uint64_t>(MFI.getObjectSize(FI), 1);
  };
  llvm::stable_sort(Objects, [&](int A, int B) {
    uint64_t DensityA = Uses.lookup(A) * Size(B);
    uint64_t DensityB = Uses.lookup(B) * Size(A);
    if (DensityA != DensityB)
      return DensityA < DensityB;
    return MFI.getObjectAlign(A) < MFI.getObjectAlign(B);
  });
  // The last object is the nearest to SP, and the first to the frame pointer.
  if (hasFP(MF) && !hasBasePointer(MF) && !hasScalableObjects(MF))
    std::reverse(Objects.begin(), Objects.end());
}

StackOffset
BedrockFrameLowering::getFrameIndexReference(const MachineFunction &MF, int FI,
                                             Register &FrameReg) const {
  const MachineFrameInfo &MFI = MF.getFrameInfo();
  const int64_t ScalableBytes = getScalableBytes(MF);
  const int64_t Bottom = MFI.getStackSize();
  const bool IsScalable = MFI.getStackID(FI) == TargetStackID::ScalableVector;
  // Whether the object is above the area for vectors or in it.
  const bool IsAbove = IsScalable || MFI.isFixedObjectIndex(FI);
  // From the return address, or from the top of the area for vectors.
  StackOffset Offset =
      IsScalable
          ? StackOffset::get(-int64_t(getScalableTop(MF)),
                             MFI.getObjectOffset(FI))
          : StackOffset::getFixed(MFI.getObjectOffset(FI) +
                                  MFI.getOffsetAdjustment());
  // How far the objects above are from the base pointer depends on the caller
  // and on VLEN, and how far the others are from the frame pointer on VLEN.
  if (hasFP(MF) && (IsAbove || (!hasBasePointer(MF) && !ScalableBytes))) {
    FrameReg = FramePointer;
    return Offset + StackOffset::getFixed(SlotBytes);
  }
  FrameReg = hasBasePointer(MF) ? BasePointer : MCPhysReg(Bedrock::SP);
  Offset += StackOffset::getFixed(Bottom);
  if (IsAbove)
    Offset += StackOffset::get(getScalablePadding(MF), ScalableBytes);
  return Offset;
}
