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
#include "llvm/IR/Module.h"
#include "llvm/Target/TargetMachine.h"

using namespace llvm;

static constexpr unsigned ReturnAddressBytes = 8;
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

/// If the function has an unwind table, or debug information that needs one.
/// needsFrameMoves is also true for assembly text with neither.
static bool needsCFI(const MachineFunction &MF) {
  const Function &F = MF.getFunction();
  return F.hasUWTable() || MF.getTarget().Options.ForceDwarfFrameSection ||
         !F.getParent()->debug_compile_units().empty();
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

void BedrockFrameLowering::emitPrologue(MachineFunction &MF,
                                        MachineBasicBlock &MBB) const {
  constexpr MachineInstr::MIFlag Flag = MachineInstr::FrameSetup;
  MachineFrameInfo &MFI = MF.getFrameInfo();
  const TargetInstrInfo &TII = *MF.getSubtarget().getInstrInfo();
  MachineBasicBlock::iterator I = MBB.begin();
  DebugLoc DL;

  // The offsets of the local objects are aligned from the top of the frame, so
  // its bottom has to be as aligned as they are.
  uint64_t FrameBytes =
      alignTo(MFI.getStackSize(), std::max(Align(FrameAlignment), MFI.getMaxAlign()));
  if (hasReservedCallFrame(MF))
    FrameBytes += MFI.getMaxCallFrameSize();
  MFI.setStackSize(FrameBytes);

  adjustSP(MBB, I, DL, -int64_t(FrameBytes), Flag);
  CFIInstBuilder CFI(MBB, I, Flag);
  if (needsCFI(MF)) {
    // At the entry, the return address is at SP. The assembler has no initial
    // state for it.
    CFIInstBuilder Entry(MBB, MBB.begin(), Flag);
    Entry.buildDefCFA(Bedrock::SP, ReturnAddressBytes);
    Entry.buildOffset(Bedrock::PC, -int64_t(ReturnAddressBytes));
    if (FrameBytes)
      CFI.buildDefCFAOffset(FrameBytes + ReturnAddressBytes);
  }

  // The saves are already there.
  std::advance(I, MFI.getCalleeSavedInfo().size());
  CFI.setInsertPoint(I);
  if (needsCFI(MF))
    for (const CalleeSavedInfo &CS : MFI.getCalleeSavedInfo())
      CFI.buildOffset(CS.getReg(), MFI.getObjectOffset(CS.getFrameIdx()) -
                                       ReturnAddressBytes);

  if (!hasFP(MF))
    return;
  BuildMI(MBB, I, DL, TII.get(Bedrock::MOV_from_sp), FramePointer)
      .setMIFlag(Flag);
  if (needsCFI(MF))
    CFI.buildDefCFARegister(FramePointer);
  if (!isRealigned(MF))
    return;
  BuildMI(MBB, I, DL, TII.get(Bedrock::MOV_from_sp), AlignedPointer)
      .setMIFlag(Flag);
  BuildMI(MBB, I, DL, TII.get(Bedrock::AND_imm_reg_Q_I32), AlignedPointer)
      .addImm(-int64_t(MFI.getMaxAlign().value()))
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
  uint64_t FrameBytes = MFI.getStackSize();

  if (hasFP(MF)) {
    // The restores are already there, and they use SP.
    MachineBasicBlock::iterator Restores = End;
    std::advance(Restores, -int64_t(MFI.getCalleeSavedInfo().size()));
    BuildMI(MBB, Restores, DL, TII.get(Bedrock::MOV_to_sp))
        .addReg(FramePointer)
        .setMIFlag(Flag);
    if (needsCFI(MF))
      CFIInstBuilder(MBB, Restores, Flag)
          .buildDefCFA(Bedrock::SP, FrameBytes + ReturnAddressBytes);
  }
  adjustSP(MBB, End, DL, FrameBytes, Flag);
  if (needsCFI(MF) && FrameBytes)
    CFIInstBuilder(MBB, End, Flag).buildDefCFAOffset(ReturnAddressBytes);
}

void BedrockFrameLowering::determineCalleeSaves(MachineFunction &MF,
                                                BitVector &SavedRegs,
                                                RegScavenger *RS) const {
  TargetFrameLowering::determineCalleeSaves(MF, SavedRegs, RS);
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

StackOffset
BedrockFrameLowering::getFrameIndexReference(const MachineFunction &MF, int FI,
                                             Register &FrameReg) const {
  const MachineFrameInfo &MFI = MF.getFrameInfo();
  bool IsSavedRegister =
      any_of(MFI.getCalleeSavedInfo(),
             [&](const CalleeSavedInfo &CS) { return CS.getFrameIdx() == FI; });
  if (IsSavedRegister || !hasFP(MF))
    FrameReg = Bedrock::SP;
  // How far the arguments are from the aligned pointer depends on the caller.
  else if (isRealigned(MF) && !MFI.isFixedObjectIndex(FI))
    FrameReg = AlignedPointer;
  else
    FrameReg = FramePointer;
  return StackOffset::getFixed(MFI.getObjectOffset(FI) + MFI.getStackSize() +
                               MFI.getOffsetAdjustment());
}
