//===-- BedrockFrameLowering.h - Bedrock stack frames --------- -*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#ifndef LLVM_LIB_TARGET_BEDROCK_BEDROCKFRAMELOWERING_H
#define LLVM_LIB_TARGET_BEDROCK_BEDROCKFRAMELOWERING_H

#include "MCTargetDesc/BedrockMCTargetDesc.h"
#include "llvm/CodeGen/TargetFrameLowering.h"

namespace llvm {

class BedrockSubtarget;

/// The frame of a function, from high to low addresses:
///
///   the stack arguments          entry SP + 16
///   the return address           entry SP, a multiple of 16
///   the saved registers and the local objects
///   the area for calls, 16n + 8  SP
///
/// CALL pushes 8 bytes, which makes SP a multiple of 16 in the callee. When SP
/// changes in the body, each call makes its area instead. The body then uses
/// the frame pointer.
class BedrockFrameLowering : public TargetFrameLowering {
public:
  /// SP at the end of the prologue.
  static constexpr MCPhysReg FramePointer = Bedrock::R15;
  /// The same, rounded down for an object that needs more than 16 bytes.
  static constexpr MCPhysReg AlignedPointer = Bedrock::R14;

  BedrockFrameLowering();

  /// If a local object needs more alignment than SP has.
  bool isRealigned(const MachineFunction &MF) const;

  void emitPrologue(MachineFunction &MF, MachineBasicBlock &MBB) const override;
  void emitEpilogue(MachineFunction &MF, MachineBasicBlock &MBB) const override;
  void determineCalleeSaves(MachineFunction &MF, BitVector &SavedRegs,
                            RegScavenger *RS) const override;
  MachineBasicBlock::iterator
  eliminateCallFramePseudoInstr(MachineFunction &MF, MachineBasicBlock &MBB,
                                MachineBasicBlock::iterator MI) const override;
  StackOffset getFrameIndexReference(const MachineFunction &MF, int FI,
                                     Register &FrameReg) const override;
  bool hasReservedCallFrame(const MachineFunction &MF) const override;
  bool targetHandlesStackFrameRounding() const override { return true; }

protected:
  bool hasFPImpl(const MachineFunction &MF) const override;

private:
  void adjustSP(MachineBasicBlock &MBB, MachineBasicBlock::iterator I,
                const DebugLoc &DL, int64_t Amount,
                MachineInstr::MIFlag Flag = MachineInstr::NoFlags) const;
};

} // namespace llvm

#endif // LLVM_LIB_TARGET_BEDROCK_BEDROCKFRAMELOWERING_H
