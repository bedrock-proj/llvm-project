//===-- BedrockRegisterInfo.cpp - Bedrock registers -----------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "BedrockRegisterInfo.h"
#include "Bedrock.h"
#include "BedrockSubtarget.h"
#include "llvm/CodeGen/MachineFrameInfo.h"
#include "llvm/CodeGen/MachineFunction.h"

using namespace llvm;

#define GET_REGINFO_TARGET_DESC
#include "BedrockGenRegisterInfo.inc"

BedrockRegisterInfo::BedrockRegisterInfo()
    : BedrockGenRegisterInfo(Bedrock::PC) {}

const MCPhysReg *
BedrockRegisterInfo::getCalleeSavedRegs(const MachineFunction *MF) const {
  return CSR_Bedrock_Save_SaveList;
}

const uint32_t *
BedrockRegisterInfo::getCallPreservedMask(const MachineFunction &MF,
                                          CallingConv::ID CC) const {
  return CSR_Bedrock_RegMask;
}

BitVector
BedrockRegisterInfo::getReservedRegs(const MachineFunction &MF) const {
  const BedrockFrameLowering &TFL =
      *MF.getSubtarget<BedrockSubtarget>().getFrameLowering();
  BitVector Reserved(getNumRegs());
  for (MCRegister Reg : {Bedrock::SP, Bedrock::PC, Bedrock::FLAGS,
                         Bedrock::STATUS, Bedrock::FFLAGS, Bedrock::FSTATUS,
                         Bedrock::CS})
    Reserved.set(Reg);
  for (MCRegister Reg : Bedrock::SREGRegClass)
    Reserved.set(Reg);
  if (TFL.hasFP(MF))
    Reserved.set(BedrockFrameLowering::FramePointer);
  if (TFL.isRealigned(MF))
    Reserved.set(BedrockFrameLowering::AlignedPointer);
  return Reserved;
}

const TargetRegisterClass *
BedrockRegisterInfo::getPointerRegClass(unsigned) const {
  return &Bedrock::GPR64RegClass;
}

bool BedrockRegisterInfo::eliminateFrameIndex(MachineBasicBlock::iterator II,
                                              int SPAdj, unsigned FIOperandNum,
                                              RegScavenger *RS) const {
  assert(SPAdj == 0 && "the call frame pseudos are gone");
  MachineInstr &MI = *II;
  const MachineFunction &MF = *MI.getMF();
  const BedrockFrameLowering &TFL =
      *MF.getSubtarget<BedrockSubtarget>().getFrameLowering();

  // The frame index is the base of an EA.
  auto EA = [&](unsigned Operand) -> MachineOperand & {
    return MI.getOperand(FIOperandNum - BedrockII::EABase + Operand);
  };
  Register Base;
  int64_t Offset = TFL.getFrameIndexReference(
                          MF, EA(BedrockII::EABase).getIndex(), Base)
                       .getFixed();
  EA(BedrockII::EABase).ChangeToRegister(Base, /*isDef=*/false);
  MachineOperand &Displacement = EA(BedrockII::EADisplacement);
  if (Displacement.isImm())
    Displacement.setImm(Displacement.getImm() + Offset);
  else
    Displacement.setOffset(Displacement.getOffset() + Offset);
  // Only an EA with a segment can have a general register and an index.
  if (EA(BedrockII::EAIndex).getReg() && Base != Bedrock::SP)
    EA(BedrockII::EASegment).setReg(Bedrock::DS);
  return false;
}

Register
BedrockRegisterInfo::getFrameRegister(const MachineFunction &MF) const {
  return MF.getSubtarget().getFrameLowering()->hasFP(MF)
             ? Register(BedrockFrameLowering::FramePointer)
             : Register(Bedrock::SP);
}
