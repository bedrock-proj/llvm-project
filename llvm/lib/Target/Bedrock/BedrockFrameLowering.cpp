//===-- BedrockFrameLowering.cpp - Bedrock stack frames -------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "BedrockFrameLowering.h"
#include "BedrockSubtarget.h"
#include "llvm/CodeGen/CFIInstBuilder.h"
#include "llvm/CodeGen/MachineFrameInfo.h"
#include "llvm/CodeGen/MachineFunction.h"
#include "llvm/CodeGen/MachineInstrBuilder.h"
#include "llvm/CodeGen/MachineRegisterInfo.h"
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
  for (unsigned N = 0; N != CSI.size(); ++N) {
    MCRegister Reg = CSI[N].getReg();
    MBB.addLiveIn(Reg);
    if (MCRegister Second = getPairSecond(CSI, N)) {
      MBB.addLiveIn(Second);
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
  return true;
}

bool BedrockFrameLowering::restoreCalleeSavedRegisters(
    MachineBasicBlock &MBB, MachineBasicBlock::iterator I,
    MutableArrayRef<CalleeSavedInfo> CSI, const TargetRegisterInfo *TRI) const {
  const TargetInstrInfo &TII = *MBB.getParent()->getSubtarget().getInstrInfo();
  DebugLoc DL = I != MBB.end() ? I->getDebugLoc() : DebugLoc();
  // Each one goes before those that are there.
  for (unsigned N = 0; N != CSI.size(); ++N) {
    MCRegister Reg = CSI[N].getReg();
    if (MCRegister Second = getPairSecond(CSI, N)) {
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
  ArrayRef<CalleeSavedInfo> CSI = MFI.getCalleeSavedInfo();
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

  adjustSP(MBB, I, DL, int64_t(Pushed) - int64_t(FrameBytes), Flag);
  if (HasMoves && !HasFP && FrameBytes != Pushed)
    CFI.buildDefCFAOffset(FrameBytes + ReturnAddressBytes);
  if (!isRealigned(MF))
    return;
  BuildMI(MBB, I, DL, TII.get(Bedrock::MOV_from_sp), AlignedPointer)
      .setMIFlag(Flag);
  const int64_t Mask = -int64_t(MFI.getMaxAlign().value());
  BuildMI(MBB, I, DL,
          TII.get(isInt<8>(Mask)    ? Bedrock::AND_imm_reg_Q_I8
                  : isInt<16>(Mask) ? Bedrock::AND_imm_reg_Q_I16
                                    : Bedrock::AND_imm_reg_Q_I32),
          AlignedPointer)
      .addImm(Mask)
      .addReg(AlignedPointer)
      .setMIFlag(Flag);
  BuildMI(MBB, I, DL, TII.get(Bedrock::MOV_to_sp))
      .addReg(AlignedPointer)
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
  ArrayRef<CalleeSavedInfo> CSI = MFI.getCalleeSavedInfo();
  SmallVector<unsigned, 8> Pops;
  for (unsigned N = 0; N != CSI.size(); ++N) {
    Pops.push_back(N);
    if (getPairSecond(CSI, N))
      ++N;
  }
  MachineBasicBlock::iterator I = std::prev(End, Pops.size());
  const uint64_t Pushed = CSI.size() * SlotBytes;

  if (hasReservedCallFrame(MF)) {
    adjustSP(MBB, I, DL, MFI.getStackSize() - Pushed, Flag);
  } else {
    // SP is not known. The frame record is the first thing that is pushed.
    BuildMI(MBB, I, DL, TII.get(Bedrock::MOV_to_sp))
        .addReg(FramePointer)
        .setMIFlag(Flag);
    adjustSP(MBB, I, DL, -int64_t(Pushed - SlotBytes), Flag);
  }
  if (!HasMoves)
    return;
  CFIInstBuilder CFI(MBB, I, Flag);
  if (hasFP(MF))
    CFI.buildDefCFA(Bedrock::SP, Pushed + ReturnAddressBytes);
  else if (MFI.getStackSize() != Pushed)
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
  if (isRealigned(MF))
    SavedRegs.set(AlignedPointer);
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
  if (hasFP(MF) && !isRealigned(MF))
    std::reverse(Objects.begin(), Objects.end());
}

StackOffset
BedrockFrameLowering::getFrameIndexReference(const MachineFunction &MF, int FI,
                                             Register &FrameReg) const {
  const MachineFrameInfo &MFI = MF.getFrameInfo();
  int64_t Offset = MFI.getObjectOffset(FI) + MFI.getOffsetAdjustment();
  // How far the arguments are from the aligned pointer depends on the caller.
  if (hasFP(MF) && (!isRealigned(MF) || MFI.isFixedObjectIndex(FI))) {
    FrameReg = FramePointer;
    return StackOffset::getFixed(Offset + SlotBytes);
  }
  FrameReg = hasFP(MF) ? AlignedPointer : MCPhysReg(Bedrock::SP);
  return StackOffset::getFixed(Offset + MFI.getStackSize());
}
