//===-- BedrockRegisterInfo.h - Bedrock registers ------------- -*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#ifndef LLVM_LIB_TARGET_BEDROCK_BEDROCKREGISTERINFO_H
#define LLVM_LIB_TARGET_BEDROCK_BEDROCKREGISTERINFO_H

#include "llvm/CodeGen/TargetRegisterInfo.h"

#define GET_REGINFO_HEADER
#include "BedrockGenRegisterInfo.inc"

namespace llvm {

class BedrockRegisterInfo final : public BedrockGenRegisterInfo {
public:
  BedrockRegisterInfo();

  const MCPhysReg *getCalleeSavedRegs(const MachineFunction *MF) const override;
  const uint32_t *getCallPreservedMask(const MachineFunction &MF,
                                       CallingConv::ID CC) const override;
  BitVector getReservedRegs(const MachineFunction &MF) const override;
  const TargetRegisterClass *getPointerRegClass(unsigned) const override;
  bool requiresRegisterScavenging(const MachineFunction &MF) const override;
  bool requiresFrameIndexScavenging(const MachineFunction &MF) const override;
  bool eliminateFrameIndex(MachineBasicBlock::iterator II, int SPAdj,
                           unsigned FIOperandNum,
                           RegScavenger *RS) const override;
  Register getFrameRegister(const MachineFunction &MF) const override;
  void getOffsetOpcodes(const StackOffset &Offset,
                        SmallVectorImpl<uint64_t> &Ops) const override;

  /// The DWARF number of VSTATUS. Bits 2 to 0 of the register are VLEN, and
  /// vscale is 1 shifted left by it.
  static constexpr unsigned DwarfVSTATUS = 176;
};

} // namespace llvm

#endif // LLVM_LIB_TARGET_BEDROCK_BEDROCKREGISTERINFO_H
