//===-- BedrockSubtarget.h - Bedrock subtarget ---------------- -*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#ifndef LLVM_LIB_TARGET_BEDROCK_BEDROCKSUBTARGET_H
#define LLVM_LIB_TARGET_BEDROCK_BEDROCKSUBTARGET_H

#include "BedrockFrameLowering.h"
#include "BedrockISelLowering.h"
#include "BedrockInstrInfo.h"
#include "BedrockSelectionDAGInfo.h"
#include "llvm/CodeGen/MachineScheduler.h"
#include "llvm/CodeGen/TargetSubtargetInfo.h"

#define GET_SUBTARGETINFO_HEADER
#include "BedrockGenSubtargetInfo.inc"

namespace llvm {

class BedrockSubtarget : public BedrockGenSubtargetInfo {
#define GET_SUBTARGETINFO_MACRO(ATTRIBUTE, DEFAULT, GETTER)                    \
  bool ATTRIBUTE = DEFAULT;
#include "BedrockGenSubtargetInfo.inc"

  /// Parses the features before the members that depend on them.
  BedrockSubtarget &initializeFeatures(StringRef CPU, StringRef FS);

  BedrockInstrInfo InstrInfo;
  BedrockFrameLowering FrameLowering;
  BedrockTargetLowering TLInfo;
  BedrockSelectionDAGInfo TSInfo;

public:
  BedrockSubtarget(const Triple &TT, StringRef CPU, StringRef FS,
                   const TargetMachine &TM);

  /// Generated.
  void ParseSubtargetFeatures(StringRef CPU, StringRef TuneCPU, StringRef FS);

#define GET_SUBTARGETINFO_MACRO(ATTRIBUTE, DEFAULT, GETTER)                    \
  bool GETTER() const { return ATTRIBUTE; }
#include "BedrockGenSubtargetInfo.inc"

  const BedrockInstrInfo *getInstrInfo() const override { return &InstrInfo; }
  const BedrockFrameLowering *getFrameLowering() const override {
    return &FrameLowering;
  }
  const BedrockRegisterInfo *getRegisterInfo() const override {
    return &InstrInfo.getRegisterInfo();
  }
  const BedrockTargetLowering *getTargetLowering() const override {
    return &TLInfo;
  }
  const BedrockSelectionDAGInfo *getSelectionDAGInfo() const override {
    return &TSInfo;
  }

  // The scheduler tracks how many registers are live, and the order of the
  // source can keep more values than there are registers.
  bool enableMachineScheduler() const override { return true; }
  void overrideSchedPolicy(MachineSchedPolicy &Policy,
                           const SchedRegion &Region) const override {
    Policy.ShouldTrackPressure = true;
    Policy.DisableLatencyHeuristic = true;
  }
};

} // namespace llvm

#endif // LLVM_LIB_TARGET_BEDROCK_BEDROCKSUBTARGET_H
