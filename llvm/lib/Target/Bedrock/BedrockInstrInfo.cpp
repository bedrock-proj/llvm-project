//===-- BedrockInstrInfo.cpp - Bedrock instructions -----------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "BedrockInstrInfo.h"
#include "Bedrock.h"
#include "BedrockFrameLowering.h"
#include "BedrockSubtarget.h"
#include "llvm/CodeGen/CFIInstBuilder.h"
#include "llvm/CodeGen/MachineFrameInfo.h"
#include "llvm/CodeGen/MachineInstrBuilder.h"
#include "llvm/CodeGen/MachineMemOperand.h"
#include "llvm/IR/Module.h"
#include "llvm/MC/MCExpr.h"
#include "llvm/Target/TargetMachine.h"

using namespace llvm;

#define GET_INSTRINFO_CTOR_DTOR
#define GET_INSTRMAP_INFO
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
    BuildMI(MBB, I, DL, get(Bedrock::FMOV_d_reg_reg), Dst)
        .addReg(Src, getKillRegState(KillSrc));
    return;
  }
  if (Bedrock::VRRegClass.contains(Dst, Src)) {
    BuildMI(MBB, I, DL, get(Bedrock::VMOV_reg_reg), Dst)
        .addReg(Src, getKillRegState(KillSrc));
    return;
  }
  // Two tuples of a class can have some registers in common. When Dst starts at
  // a register of Src after the first, the copy goes from the last register.
  for (const TargetRegisterClass *Class :
       {&Bedrock::VRPairRegClass, &Bedrock::VRTrioRegClass,
        &Bedrock::VRQuadRegClass}) {
    if (!Class->contains(Dst, Src))
      continue;
    const TargetRegisterInfo &TRI = getRegisterInfo();
    SmallVector<unsigned, 4> Indices;
    for (unsigned Index :
         {Bedrock::vsub0, Bedrock::vsub1, Bedrock::vsub2, Bedrock::vsub3})
      if (TRI.getSubReg(Dst, Index))
        Indices.push_back(Index);
    if (TRI.regsOverlap(TRI.getSubReg(Dst, Bedrock::vsub0), Src))
      std::reverse(Indices.begin(), Indices.end());
    for (unsigned Index : Indices)
      BuildMI(MBB, I, DL, get(Bedrock::VMOV_reg_reg), TRI.getSubReg(Dst, Index))
          .addReg(TRI.getSubReg(Src, Index), getKillRegState(KillSrc));
    return;
  }
  // No instruction moves a predicate.
  if (Bedrock::PRRegClass.contains(Dst, Src)) {
    BuildMI(MBB, I, DL, get(Bedrock::PFALSE_reg), Dst);
    BuildMI(MBB, I, DL, get(Bedrock::POR_reg_reg), Dst)
        .addReg(Src, getKillRegState(KillSrc))
        .addReg(Dst);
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
  LocationSize Size = LocationSize::precise(TypeSize::get(
      MFI.getObjectSize(FrameIndex),
      MFI.getStackID(FrameIndex) == TargetStackID::ScalableVector));
  return MI.addReg(Register())
      .addFrameIndex(FrameIndex)
      .addReg(Register())
      .addImm(BedrockII::makeEAMode(BedrockISA::EAUpdate::None))
      .addImm(0)
      .addMemOperand(MF.getMachineMemOperand(
          MachinePointerInfo::getFixedStack(MF, FrameIndex), F, Size,
          MFI.getObjectAlign(FrameIndex)));
}

namespace {
/// The instructions that save and restore a register of a class.
struct SpillOpcodes {
  unsigned Store, Load;
  bool IsScalable;
};
} // namespace

static SpillOpcodes getSpillOpcodes(const TargetRegisterClass *RC) {
  if (Bedrock::GPR64RegClass.hasSubClassEq(RC))
    return {Bedrock::MOV_reg_ea_Q, Bedrock::MOV_ea_reg_Q, false};
  if (Bedrock::FPR64RegClass.hasSubClassEq(RC))
    return {Bedrock::FMOV_reg_ea_D, Bedrock::FMOV_ea_reg_D, false};
  if (Bedrock::VRRegClass.hasSubClassEq(RC))
    return {Bedrock::SPILL_VR, Bedrock::RELOAD_VR, true};
  if (Bedrock::VRPairRegClass.hasSubClassEq(RC))
    return {Bedrock::SPILL_VRPair, Bedrock::RELOAD_VRPair, true};
  if (Bedrock::VRTrioRegClass.hasSubClassEq(RC))
    return {Bedrock::SPILL_VRTrio, Bedrock::RELOAD_VRTrio, true};
  if (Bedrock::VRQuadRegClass.hasSubClassEq(RC))
    return {Bedrock::SPILL_VRQuad, Bedrock::RELOAD_VRQuad, true};
  if (Bedrock::PRRegClass.hasSubClassEq(RC))
    return {Bedrock::PMOV_reg_ea, Bedrock::PMOV_ea_reg, true};
  llvm_unreachable("no spill of this class");
}

Register BedrockInstrInfo::isLoadFromStackSlot(const MachineInstr &MI,
                                               int &FrameIndex) const {
  switch (MI.getOpcode()) {
  case Bedrock::MOV_ea_reg_Q:
  case Bedrock::FMOV_ea_reg_D:
  case Bedrock::RELOAD_VR:
  case Bedrock::RELOAD_VRPair:
  case Bedrock::RELOAD_VRTrio:
  case Bedrock::RELOAD_VRQuad:
  case Bedrock::PMOV_ea_reg:
    if (isFrameIndexEA(MI, 1, FrameIndex))
      return MI.getOperand(0).getReg();
  }
  return Register();
}

Register BedrockInstrInfo::isStoreToStackSlot(const MachineInstr &MI,
                                              int &FrameIndex) const {
  switch (MI.getOpcode()) {
  case Bedrock::MOV_reg_ea_Q:
  case Bedrock::FMOV_reg_ea_D:
  case Bedrock::SPILL_VR:
  case Bedrock::SPILL_VRPair:
  case Bedrock::SPILL_VRTrio:
  case Bedrock::SPILL_VRQuad:
  case Bedrock::PMOV_reg_ea:
    if (isFrameIndexEA(MI, 1, FrameIndex))
      return MI.getOperand(0).getReg();
  }
  return Register();
}

void BedrockInstrInfo::storeRegToStackSlot(
    MachineBasicBlock &MBB, MachineBasicBlock::iterator I, Register Src,
    bool IsKill, int FrameIndex, const TargetRegisterClass *RC, Register VReg,
    MachineInstr::MIFlag Flags) const {
  SpillOpcodes Opcodes = getSpillOpcodes(RC);
  if (Opcodes.IsScalable)
    MBB.getParent()->getFrameInfo().setStackID(FrameIndex,
                                               TargetStackID::ScalableVector);
  addFrameIndexEA(BuildMI(MBB, I, DebugLoc(), get(Opcodes.Store))
                      .addReg(Src, getKillRegState(IsKill)),
                  FrameIndex, MachineMemOperand::MOStore)
      .setMIFlag(Flags);
}

void BedrockInstrInfo::loadRegFromStackSlot(
    MachineBasicBlock &MBB, MachineBasicBlock::iterator I, Register Dst,
    int FrameIndex, const TargetRegisterClass *RC, Register VReg,
    unsigned SubReg, MachineInstr::MIFlag Flags) const {
  SpillOpcodes Opcodes = getSpillOpcodes(RC);
  if (Opcodes.IsScalable)
    MBB.getParent()->getFrameInfo().setStackID(FrameIndex,
                                               TargetStackID::ScalableVector);
  addFrameIndexEA(BuildMI(MBB, I, DebugLoc(), get(Opcodes.Load), Dst),
                  FrameIndex, MachineMemOperand::MOLoad)
      .setMIFlag(Flags);
}

/// Lets MI use, or change, a value where it is on the stack.
MachineInstr *BedrockInstrInfo::foldMemoryOperandImpl(
    MachineFunction &MF, MachineInstr &MI, ArrayRef<unsigned> Ops,
    MachineBasicBlock::iterator InsertPt, int FrameIndex, LiveIntervals *LIS,
    VirtRegMap *VRM) const {
  if (Ops.size() != 1)
    return nullptr;
  const unsigned Op = Ops[0], Opcode = MI.getOpcode();
  auto Build = [&](unsigned New, ArrayRef<unsigned> InMemory) {
    const unsigned EA = BedrockII::getEAOperand(get(New), /*High=*/false);
    MachineInstrBuilder MIB = BuildMI(*InsertPt->getParent(), InsertPt,
                                      MI.getDebugLoc(), get(New));
    unsigned Count = 0;
    auto AddEA = [&] {
      if (Count == EA)
        MIB.addReg(Register())
            .addFrameIndex(FrameIndex)
            .addReg(Register())
            .addImm(BedrockII::makeEAMode(BedrockISA::EAUpdate::None))
            .addImm(0);
    };
    for (unsigned I = 0; I != MI.getNumExplicitOperands(); ++I) {
      if (is_contained(InMemory, I))
        continue;
      AddEA();
      MIB.add(MI.getOperand(I));
      ++Count;
    }
    AddEA();
    return MIB.setMIFlags(MI.getFlags()).getInstr();
  };

  if (Op < MI.getNumExplicitDefs()) {
    // A narrow result has zeros above it in a register, but not in memory.
    int New = Bedrock::getDestinationInMemory(Opcode);
    if (New < 0 || !MI.getOperand(Op).isTied() || get(New).getNumDefs() ||
        BedrockII::getAccessBytes(
            get(New), BedrockII::getEAOperand(get(New), /*High=*/false)) != 8)
      return nullptr;
    return Build(New, {Op, MI.findTiedOperandIdx(Op)});
  }
  for (int New : {Bedrock::getSourceInMemory(Opcode),
                  Bedrock::getDestinationInMemory(Opcode)})
    if (New >= 0 &&
        get(New).getNumDefs() == MI.getNumExplicitDefs() &&
        BedrockII::getEAOperand(get(New), /*High=*/false) == Op)
      return Build(New, Op);
  return nullptr;
}

/// Makes a query of the MMU, then takes Z as the last result.
void BedrockInstrInfo::expandQuery(MachineInstr &MI, unsigned Opcode) const {
  MachineBasicBlock &MBB = *MI.getParent();
  const DebugLoc &DL = MI.getDebugLoc();
  auto Query = BuildMI(MBB, MI, DL, get(Opcode), MI.getOperand(0).getReg());
  for (const MachineOperand &MO : drop_begin(MI.explicit_operands(), 2))
    Query.add(MO);
  BuildMI(MBB, MI, DL, get(Bedrock::SETcc_reg), MI.getOperand(1).getReg())
      .addImm(BedrockMC::COND_EQ);
  MI.eraseFromParent();
}

bool BedrockInstrInfo::expandPostRAPseudo(MachineInstr &MI) const {
  unsigned Opcode;
  switch (MI.getOpcode()) {
  default:
    return false;
  case Bedrock::VTOP_VALID:
    expandQuery(MI, Bedrock::VTOP_reg_reg);
    return true;
  case Bedrock::PTQUERY_VALID:
    expandQuery(MI, Bedrock::PTQUERY_level_reg_reg);
    return true;
  case Bedrock::SPILL_VR:
    Opcode = Bedrock::VMOV_reg_ea_B;
    break;
  case Bedrock::SPILL_VRPair:
    Opcode = Bedrock::VMOVZIP_pair_ea_B;
    break;
  case Bedrock::SPILL_VRTrio:
    Opcode = Bedrock::VMOVZIP_trio_ea_B;
    break;
  case Bedrock::SPILL_VRQuad:
    Opcode = Bedrock::VMOVZIP_quad_ea_B;
    break;
  case Bedrock::RELOAD_VR:
    Opcode = Bedrock::VMOVZ_ea_reg_B;
    break;
  case Bedrock::RELOAD_VRPair:
    Opcode = Bedrock::VMOVUZIP_ea_pair_B;
    break;
  case Bedrock::RELOAD_VRTrio:
    Opcode = Bedrock::VMOVUZIP_ea_trio_B;
    break;
  case Bedrock::RELOAD_VRQuad:
    Opcode = Bedrock::VMOVUZIP_ea_quad_B;
    break;
  }
  bool IsLoad = MI.mayLoad();
  MachineBasicBlock &MBB = *MI.getParent();
  const DebugLoc &DL = MI.getDebugLoc();
  // P7 is reserved for this, so one PTRUE is enough until a call.
  const TargetRegisterInfo *TRI =
      MBB.getParent()->getSubtarget().getRegisterInfo();
  auto Before =
      reverse(make_range(MBB.begin(), MachineBasicBlock::iterator(MI)));
  auto Last = find_if(Before, [&](const MachineInstr &Other) {
    return Other.modifiesRegister(Bedrock::P7, TRI);
  });
  if (Last == Before.end() || Last->getOpcode() != Bedrock::PTRUE_reg_B)
    BuildMI(MBB, MI, DL, get(Bedrock::PTRUE_reg_B), Bedrock::P7)
        .setMIFlags(MI.getFlags());
  MachineInstrBuilder Move =
      IsLoad ? BuildMI(MBB, MI, DL, get(Opcode), MI.getOperand(0).getReg())
             : BuildMI(MBB, MI, DL, get(Opcode));
  Move.addReg(Bedrock::P7);
  for (const MachineOperand &MO :
       drop_begin(MI.explicit_operands(), IsLoad ? 1 : 0))
    Move.add(MO);
  Move.setMemRefs(MI.memoperands()).setMIFlags(MI.getFlags());
  MI.eraseFromParent();
  return true;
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

namespace {
/// How the sequence is reached, and how it returns.
enum OutlinedFrame : unsigned {
  /// It ends with a return. A jump goes to it, and SP does not change.
  OutlinedTail,
  /// It ends with a call, which becomes a jump. The callee has the same stack
  /// as before, and returns to the place that the sequence was in.
  OutlinedThunk,
  /// A call goes to it, and a return is added.
  OutlinedCall,
};
} // namespace

static constexpr int64_t ReturnAddressBytes = 8;

/// The bytes of a transfer to an outlined function, which is near, and of RET.
static constexpr unsigned CallBytes = 4;
static constexpr unsigned JumpBytes = 5;
static constexpr unsigned ReturnBytes = 1;

bool BedrockInstrInfo::shouldOutlineFromFunctionByDefault(
    MachineFunction &MF) const {
  return MF.getFunction().hasMinSize();
}

bool BedrockInstrInfo::isFunctionSafeToOutlineFrom(
    MachineFunction &MF, bool OutlineFromLinkOnceODRs) const {
  const Function &F = MF.getFunction();
  // The linker can drop a copy of the first. The code of the second has to stay
  // in its section, and the third has only its own instructions.
  return (OutlineFromLinkOnceODRs || !F.hasLinkOnceODRLinkage()) &&
         !F.hasSection() && !F.hasFnAttribute(Attribute::Naked);
}

/// The displacement of an EA from SP that can become 8 larger, if the EA at
/// operand OpNo is one.
static const MachineOperand *getStackDisplacement(const MachineInstr &MI,
                                                  unsigned OpNo) {
  const MachineOperand &Base = MI.getOperand(OpNo + BedrockII::EABase);
  const MachineOperand &Disp = MI.getOperand(OpNo + BedrockII::EADisplacement);
  unsigned Mode = MI.getOperand(OpNo + BedrockII::EAMode).getImm();
  if (!Base.isReg() || Base.getReg() != Bedrock::SP || !Disp.isImm() ||
      BedrockII::getEAUpdate(Mode) != BedrockISA::EAUpdate::None ||
      BedrockII::getEADisplacementBytes(Mode) != 0)
    return nullptr;
  return &Disp;
}

/// If the instruction does the same when SP is lower by the return address and
/// its displacements from SP are higher by as much.
static bool canMoveStack(const MachineInstr &MI) {
  const MCInstrDesc &Desc = MI.getDesc();
  if (MI.isPseudo() && MI.isCall())
    return false;
  SmallVector<unsigned, 2> Bases;
  for (unsigned High : {0, 1}) {
    unsigned OpNo = BedrockII::getEAOperand(Desc, High);
    if (!MI.isPseudo() && OpNo != BedrockII::NoOperand &&
        getStackDisplacement(MI, OpNo))
      Bases.push_back(OpNo + BedrockII::EABase);
  }
  for (const MachineOperand &MO : MI.operands())
    if (MO.isReg() && MO.getReg() == Bedrock::SP &&
        !is_contained(Bases, MO.getOperandNo()))
      return false;
  return true;
}

static bool isDirectCall(const MachineInstr &MI) {
  return MI.getOpcode() == Bedrock::CALL_rel19;
}

outliner::InstrType
BedrockInstrInfo::getOutliningTypeImpl(const MachineModuleInfo &MMI,
                                       MachineBasicBlock::iterator &MIT,
                                       unsigned Flags) const {
  const MachineInstr &MI = *MIT;
  // The offsets of the frame are not the same in two functions.
  if (MI.isCFIInstruction())
    return outliner::InstrType::Illegal;
  if (MI.isTerminator())
    return MI.isReturn() ? outliner::InstrType::Legal
                         : outliner::InstrType::Illegal;
  // The sequence can go up to the return.
  if (MI.getParent()->back().isReturn())
    return outliner::InstrType::Legal;
  if (isDirectCall(MI))
    return outliner::InstrType::LegalTerminator;
  return !MI.isCall() && canMoveStack(MI) ? outliner::InstrType::Legal
                                          : outliner::InstrType::Illegal;
}

/// About the bytes that the assembler makes of the instruction, when its
/// displacements from SP are larger by StackOffset.
static unsigned getEncodedBytes(const MachineInstr &MI, MachineFunction &MF,
                                int64_t StackOffset) {
  if (MI.isMetaInstruction())
    return 0;
  switch (MI.getOpcode()) {
  case Bedrock::RESTORE_PAIR:
  case Bedrock::RESTORE_FPAIR:
  case Bedrock::TAIL_reg:
    return 2;
  case Bedrock::RESTORE_PPAIR:
    return 3;
  case Bedrock::TAIL_rel:
    return JumpBytes;
  }
  if (MI.isPseudo())
    return 4;
  const TargetSubtargetInfo &STI = MF.getSubtarget();
  MCInst Inst;
  Inst.setOpcode(MI.getOpcode());
  for (const MachineOperand &MO : MI.explicit_operands()) {
    if (MO.isReg())
      Inst.addOperand(MCOperand::createReg(MO.getReg()));
    else if (MO.isImm())
      Inst.addOperand(MCOperand::createImm(MO.getImm()));
    else
      Inst.addOperand(
          MCOperand::createExpr(MCConstantExpr::create(0, MF.getContext())));
  }
  for (unsigned High : {0, 1}) {
    unsigned OpNo = BedrockII::getEAOperand(MI.getDesc(), High);
    if (OpNo == BedrockII::NoOperand)
      continue;
    if (const MachineOperand *Disp = getStackDisplacement(MI, OpNo))
      Inst.getOperand(OpNo + BedrockII::EADisplacement)
          .setImm(Disp->getImm() + StackOffset);
  }
  return BedrockMC::getRequiredBytes(Inst, *STI.getInstrInfo(),
                                     *STI.getRegisterInfo());
}

std::optional<std::unique_ptr<outliner::OutlinedFunction>>
BedrockInstrInfo::getOutliningCandidateInfo(
    const MachineModuleInfo &MMI,
    std::vector<outliner::Candidate> &RepeatedSequenceLocs,
    unsigned MinRepeats) const {
  // All of them are the same instructions.
  outliner::Candidate &First = RepeatedSequenceLocs.front();
  const MachineInstr &Last = First.back();
  OutlinedFrame Frame = Last.isReturn()      ? OutlinedTail
                        : isDirectCall(Last) ? OutlinedThunk
                                             : OutlinedCall;
  if (Frame != OutlinedTail)
    for (const MachineInstr &MI : First)
      if (!(&MI == &Last && Frame == OutlinedThunk) &&
          !MI.isMetaInstruction() && (MI.isCall() || !canMoveStack(MI)))
        return std::nullopt;

  unsigned SequenceBytes = 0, OutlinedBytes = 0;
  for (const MachineInstr &MI : First) {
    SequenceBytes += getEncodedBytes(MI, *First.getMF(), 0);
    OutlinedBytes += getEncodedBytes(
        MI, *First.getMF(), Frame == OutlinedTail ? 0 : ReturnAddressBytes);
  }
  for (outliner::Candidate &C : RepeatedSequenceLocs)
    C.setCallInfo(Frame, Frame == OutlinedTail ? JumpBytes : CallBytes);
  return std::make_unique<outliner::OutlinedFunction>(
      RepeatedSequenceLocs, SequenceBytes,
      OutlinedBytes - SequenceBytes +
          (Frame == OutlinedCall    ? ReturnBytes
           : Frame == OutlinedThunk ? JumpBytes - CallBytes
                                    : 0),
      Frame);
}

void BedrockInstrInfo::buildOutlinedFrame(
    MachineBasicBlock &MBB, MachineFunction &MF,
    const outliner::OutlinedFunction &OF) const {
  if (OF.FrameConstructionID != OutlinedTail)
    for (MachineInstr &MI : MBB)
      for (unsigned High : {0, 1}) {
        unsigned OpNo = BedrockII::getEAOperand(MI.getDesc(), High);
        if (MI.isPseudo() || OpNo == BedrockII::NoOperand)
          continue;
        if (const MachineOperand *Disp = getStackDisplacement(MI, OpNo))
          MI.getOperand(Disp->getOperandNo())
              .setImm(Disp->getImm() + ReturnAddressBytes);
      }

  if (OF.FrameConstructionID == OutlinedThunk) {
    MachineInstr &Call = MBB.back();
    MachineInstrBuilder Tail =
        BuildMI(MBB, Call, DebugLoc(), get(Bedrock::TAIL_rel));
    // The target, the arguments and the registers that the callee keeps.
    for (const MachineOperand &MO : Call.operands())
      if (!MO.isReg() || (MO.isUse() && MO.getReg() != Bedrock::SP))
        Tail.add(MO);
    Call.eraseFromParent();
  } else if (OF.FrameConstructionID == OutlinedCall) {
    BuildMI(MBB, MBB.end(), DebugLoc(), get(Bedrock::RET_ret));
  }

  if (MF.needsFrameMoves()) {
    CFIInstBuilder CFI(MBB, MBB.begin(), MachineInstr::FrameSetup);
    BedrockFrameLowering::emitEntryCFI(CFI);
  }
}

MachineBasicBlock::iterator BedrockInstrInfo::insertOutlinedCall(
    Module &M, MachineBasicBlock &MBB, MachineBasicBlock::iterator &It,
    MachineFunction &MF, outliner::Candidate &C) const {
  unsigned Opcode = C.CallConstructionID == OutlinedTail
                        ? Bedrock::TAIL_rel
                        : Bedrock::CALL_rel19;
  It = BuildMI(MBB, It, DebugLoc(), get(Opcode))
           .addGlobalAddress(M.getNamedValue(MF.getName()));
  return It;
}
