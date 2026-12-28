//===-- BedrockInstrInfo.cpp - Bedrock instructions -----------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "BedrockInstrInfo.h"
#include "Bedrock.h"
#include "BedrockSubtarget.h"
#include "llvm/CodeGen/MachineFrameInfo.h"
#include "llvm/CodeGen/MachineInstrBuilder.h"
#include "llvm/CodeGen/MachineMemOperand.h"
#include "llvm/Target/TargetMachine.h"

using namespace llvm;

#define GET_INSTRINFO_CTOR_DTOR
#include "BedrockGenInstrInfo.inc"

BedrockInstrInfo::BedrockInstrInfo(const BedrockSubtarget &STI)
    : BedrockGenInstrInfo(STI, RI, Bedrock::ADJCALLSTACKDOWN,
                          Bedrock::ADJCALLSTACKUP) {}

void BedrockInstrInfo::copyPhysReg(MachineBasicBlock &MBB,
                                   MachineBasicBlock::iterator I,
                                   const DebugLoc &DL, Register Dst,
                                   Register Src, bool KillSrc,
                                   bool RenamableDest,
                                   bool RenamableSrc) const {
  if (Bedrock::FPR64RegClass.contains(Dst, Src)) {
    BuildMI(MBB, I, DL, get(Bedrock::FMOV_reg_reg_D), Dst)
        .addReg(Src, getKillRegState(KillSrc));
    return;
  }
  bool FromGeneral = Bedrock::GPR64RegClass.contains(Src);
  if (Bedrock::GPR64RegClass.contains(Dst)) {
    if (Src == Bedrock::SP)
      BuildMI(MBB, I, DL, get(Bedrock::MOV_from_sp), Dst);
    else if (Src == Bedrock::FLAGS)
      BuildMI(MBB, I, DL, get(Bedrock::RDFLAGS_reg), Dst);
    else if (FromGeneral)
      BuildMI(MBB, I, DL, get(Bedrock::MOV_reg_reg_Q), Dst)
          .addReg(Src, getKillRegState(KillSrc));
    else
      llvm_unreachable("no copy from this register");
    return;
  }
  assert(FromGeneral && "a copy needs a general register");
  unsigned Opcode = Dst == Bedrock::SP      ? Bedrock::MOV_to_sp
                    : Dst == Bedrock::FLAGS ? Bedrock::WRFLAGS_reg
                                            : 0;
  if (!Opcode)
    llvm_unreachable("no copy to this register");
  BuildMI(MBB, I, DL, get(Opcode)).addReg(Src, getKillRegState(KillSrc));
}

/// If the EA that starts at operand OpNo is a frame index and nothing else.
static bool isFrameIndexEA(const MachineInstr &MI, unsigned OpNo, int &FI) {
  const MachineOperand &Base = MI.getOperand(OpNo + BedrockII::EABase);
  const MachineOperand &Disp = MI.getOperand(OpNo + BedrockII::EADisplacement);
  if (!Base.isFI() || MI.getOperand(OpNo + BedrockII::EAIndex).getReg() ||
      !Disp.isImm() || Disp.getImm() != 0)
    return false;
  FI = Base.getIndex();
  return true;
}

static const MachineInstrBuilder &addFrameIndexEA(const MachineInstrBuilder &MI,
                                                  int FrameIndex,
                                                  MachineMemOperand::Flags F) {
  MachineFunction &MF = *MI->getMF();
  const MachineFrameInfo &MFI = MF.getFrameInfo();
  return MI.addReg(Register())
      .addFrameIndex(FrameIndex)
      .addReg(Register())
      .addImm(BedrockII::makeEAMode(BedrockISA::EAUpdate::None))
      .addImm(0)
      .addMemOperand(MF.getMachineMemOperand(
          MachinePointerInfo::getFixedStack(MF, FrameIndex), F,
          MFI.getObjectSize(FrameIndex), MFI.getObjectAlign(FrameIndex)));
}

Register BedrockInstrInfo::isLoadFromStackSlot(const MachineInstr &MI,
                                               int &FrameIndex) const {
  if ((MI.getOpcode() == Bedrock::MOV_ea_reg_Q ||
       MI.getOpcode() == Bedrock::FMOV_ea_reg_D) &&
      isFrameIndexEA(MI, 1, FrameIndex))
    return MI.getOperand(0).getReg();
  return Register();
}

Register BedrockInstrInfo::isStoreToStackSlot(const MachineInstr &MI,
                                              int &FrameIndex) const {
  if ((MI.getOpcode() == Bedrock::MOV_reg_ea_Q ||
       MI.getOpcode() == Bedrock::FMOV_reg_ea_D) &&
      isFrameIndexEA(MI, 1, FrameIndex))
    return MI.getOperand(0).getReg();
  return Register();
}

void BedrockInstrInfo::storeRegToStackSlot(
    MachineBasicBlock &MBB, MachineBasicBlock::iterator I, Register Src,
    bool IsKill, int FrameIndex, const TargetRegisterClass *RC, Register VReg,
    MachineInstr::MIFlag Flags) const {
  bool IsFloat = Bedrock::FPR64RegClass.hasSubClassEq(RC);
  assert((IsFloat || Bedrock::GPR64RegClass.hasSubClassEq(RC)) &&
         "no spill of this class");
  addFrameIndexEA(BuildMI(MBB, I, DebugLoc(),
                          get(IsFloat ? Bedrock::FMOV_reg_ea_D
                                      : Bedrock::MOV_reg_ea_Q))
                      .addReg(Src, getKillRegState(IsKill)),
                  FrameIndex, MachineMemOperand::MOStore)
      .setMIFlag(Flags);
}

void BedrockInstrInfo::loadRegFromStackSlot(
    MachineBasicBlock &MBB, MachineBasicBlock::iterator I, Register Dst,
    int FrameIndex, const TargetRegisterClass *RC, Register VReg,
    unsigned SubReg, MachineInstr::MIFlag Flags) const {
  bool IsFloat = Bedrock::FPR64RegClass.hasSubClassEq(RC);
  assert((IsFloat || Bedrock::GPR64RegClass.hasSubClassEq(RC)) &&
         "no spill of this class");
  addFrameIndexEA(BuildMI(MBB, I, DebugLoc(),
                          get(IsFloat ? Bedrock::FMOV_ea_reg_D
                                      : Bedrock::MOV_ea_reg_Q),
                          Dst),
                  FrameIndex, MachineMemOperand::MOLoad)
      .setMIFlag(Flags);
}

/// At most so many bytes, whatever the assembler and the linker choose.
unsigned BedrockInstrInfo::getInstSizeInBytes(const MachineInstr &MI) const {
  if (MI.isMetaInstruction())
    return 0;
  if (MI.isInlineAsm())
    return getInlineAsmLength(
        MI.getOperand(0).getSymbolName(),
        *MI.getMF()->getTarget().getMCAsmInfo(), &MI.getMF()->getSubtarget());
  // The longest pseudo instruction becomes the two of a TLS descriptor call.
  if (MI.isPseudo())
    return 2 * BedrockISA::MaxInstructionBytes;
  const MCInstrDesc &Desc = MI.getDesc();
  // A relative target can become 4 bytes, and an EA adds a descriptor of 2
  // bytes and a displacement of 8.
  unsigned Bytes = Desc.getSize() + (MI.isBranch() || MI.isCall() ? 4 : 0);
  for (unsigned High : {0, 1})
    if (BedrockII::getEAOperand(Desc, High) != BedrockII::NoOperand)
      Bytes += 10;
  for (unsigned I = 0; I != BedrockII::MaxPayloads; ++I)
    Bytes += BedrockII::getPayloadBytes(Desc, I);
  return Bytes;
}

bool BedrockInstrInfo::analyzeBranch(MachineBasicBlock &MBB,
                                     MachineBasicBlock *&TBB,
                                     MachineBasicBlock *&FBB,
                                     SmallVectorImpl<MachineOperand> &Cond,
                                     bool AllowModify) const {
  // From the last instruction up. What is after a jump cannot run.
  for (MachineBasicBlock::iterator I = MBB.end(); I != MBB.begin();) {
    --I;
    if (I->isDebugInstr())
      continue;
    if (!isUnpredicatedTerminator(*I))
      break;
    if (I->getOpcode() == Bedrock::JMP_rel_I16) {
      if (AllowModify)
        MBB.erase(std::next(I), MBB.end());
      TBB = I->getOperand(0).getMBB();
      FBB = nullptr;
      Cond.clear();
      continue;
    }
    if (I->getOpcode() != Bedrock::Jcc_rel_I16 || !Cond.empty())
      return true;
    Cond.push_back(MachineOperand::CreateImm(I->getOperand(0).getImm()));
    FBB = TBB;
    TBB = I->getOperand(1).getMBB();
  }
  return false;
}

unsigned BedrockInstrInfo::removeBranch(MachineBasicBlock &MBB,
                                        int *BytesRemoved) const {
  assert(!BytesRemoved && "nothing measures branches");
  unsigned Count = 0;
  for (MachineBasicBlock::iterator I = MBB.end(); I != MBB.begin();) {
    --I;
    if (I->isDebugInstr())
      continue;
    if (I->getOpcode() != Bedrock::JMP_rel_I16 &&
        I->getOpcode() != Bedrock::Jcc_rel_I16)
      break;
    I = MBB.erase(I);
    ++Count;
  }
  return Count;
}

unsigned BedrockInstrInfo::insertBranch(MachineBasicBlock &MBB,
                                        MachineBasicBlock *TBB,
                                        MachineBasicBlock *FBB,
                                        ArrayRef<MachineOperand> Cond,
                                        const DebugLoc &DL,
                                        int *BytesAdded) const {
  assert(TBB && "a fallthrough has no branch");
  assert(!BytesAdded && "nothing measures branches");
  if (Cond.empty()) {
    BuildMI(&MBB, DL, get(Bedrock::JMP_rel_I16)).addMBB(TBB);
    return 1;
  }
  BuildMI(&MBB, DL, get(Bedrock::Jcc_rel_I16)).add(Cond[0]).addMBB(TBB);
  if (!FBB)
    return 1;
  BuildMI(&MBB, DL, get(Bedrock::JMP_rel_I16)).addMBB(FBB);
  return 2;
}

bool BedrockInstrInfo::reverseBranchCondition(
    SmallVectorImpl<MachineOperand> &Cond) const {
  // A condition and its opposite differ in the lowest bit.
  Cond[0].setImm(Cond[0].getImm() ^ 1);
  return false;
}
