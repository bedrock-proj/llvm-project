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
#include "llvm/BinaryFormat/Dwarf.h"
#include "llvm/CodeGen/MachineFrameInfo.h"
#include "llvm/CodeGen/MachineFunction.h"
#include "llvm/IR/DebugInfoMetadata.h"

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
                         Bedrock::STATUS, Bedrock::FFLAGS, Bedrock::CS})
    Reserved.set(Reg);
  for (MCRegister Reg : Bedrock::SREGRegClass)
    Reserved.set(Reg);
  if (TFL.hasFP(MF))
    Reserved.set(BedrockFrameLowering::FramePointer);
  if (TFL.hasBasePointer(MF))
    Reserved.set(BedrockFrameLowering::BasePointer);
  // SPILL_VR and RELOAD_VR set it.
  Reserved.set(Bedrock::P7);
  // These tuples go from the last preserved registers to the first ones that a
  // call changes. A function that takes one for a value in V0 would save two
  // registers. The registers themselves stay free.
  Reserved.set(Bedrock::V30_V31_V0);
  Reserved.set(Bedrock::V30_V31_V0_V1);
  return Reserved;
}

const TargetRegisterClass *
BedrockRegisterInfo::getPointerRegClass(unsigned) const {
  return &Bedrock::GPR64RegClass;
}

// The place of a vector, and of what is beyond the vectors, needs a register
// for its scalable part.
bool BedrockRegisterInfo::requiresRegisterScavenging(
    const MachineFunction &MF) const {
  return MF.getSubtarget<BedrockSubtarget>().hasVECTOR();
}

bool BedrockRegisterInfo::requiresFrameIndexScavenging(
    const MachineFunction &MF) const {
  return MF.getSubtarget<BedrockSubtarget>().hasVECTOR();
}

/// The bytes for each vscale that one step of the index of an EA is, or 0 if
/// they do not scale.
static unsigned getScalableIndexBytes(const MachineInstr &MI, unsigned EA) {
  unsigned Type = MI.getDesc().operands()[EA].OperandType;
  if (Type == BedrockII::OPERAND_EA_PBYTES)
    return BedrockFrameLowering::PredicateBytes;
  return BedrockII::getAccessVectors(Type) * BedrockFrameLowering::VectorBytes;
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
  StackOffset Place =
      TFL.getFrameIndexReference(MF, EA(BedrockII::EABase).getIndex(), Base);
  int64_t Offset = Place.getFixed();
  bool IsKilled = false;
  if (int64_t Scalable = Place.getScalable()) {
    unsigned Step =
        getScalableIndexBytes(MI, FIOperandNum - BedrockII::EABase);
    MachineRegisterInfo &MRI = MI.getMF()->getRegInfo();
    Register Part = MRI.createVirtualRegister(&Bedrock::GPR64RegClass);
    MachineBasicBlock &MBB = *MI.getParent();
    const DebugLoc &DL = MI.getDebugLoc();
    const TargetInstrInfo &TII = *MF.getSubtarget().getInstrInfo();
    if (Step && !EA(BedrockII::EAIndex).getReg() && Scalable % Step == 0) {
      int64_t Index = Scalable / Step;
      BuildMI(MBB, II, DL,
              TII.get(isUInt<8>(Index)  ? Bedrock::MOV_imm8_reg
                      : isInt<8>(Index) ? Bedrock::MOV_simm_reg_I8
                                        : Bedrock::MOV_simm_reg_I32),
              Part)
          .addImm(Index);
      EA(BedrockII::EAIndex)
          .ChangeToRegister(Part, /*isDef=*/false, /*isImp=*/false,
                            /*isKill=*/true);
    } else {
      if (Base == Bedrock::SP)
        BuildMI(MBB, II, DL, TII.get(Bedrock::MOV_from_sp), Part);
      else
        BuildMI(MBB, II, DL, TII.get(Bedrock::MOV_reg_reg_Q), Part)
            .addReg(Base);
      TFL.addScalable(MBB, II, DL, Part, Scalable);
      Base = Part;
      IsKilled = true;
    }
  }
  EA(BedrockII::EABase)
      .ChangeToRegister(Base, /*isDef=*/false, /*isImp=*/false, IsKilled);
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

void BedrockRegisterInfo::getOffsetOpcodes(
    const StackOffset &Offset, SmallVectorImpl<uint64_t> &Ops) const {
  DIExpression::appendOffset(Ops, Offset.getFixed());
  int64_t Scalable = Offset.getScalable();
  if (!Scalable)
    return;
  Ops.append({dwarf::DW_OP_constu, uint64_t(std::abs(Scalable)),
              dwarf::DW_OP_bregx, DwarfVSTATUS, 0, dwarf::DW_OP_constu, 7,
              dwarf::DW_OP_and, dwarf::DW_OP_shl,
              uint64_t(Scalable > 0 ? dwarf::DW_OP_plus
                                    : dwarf::DW_OP_minus)});
}
