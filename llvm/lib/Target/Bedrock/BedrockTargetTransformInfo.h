//===-- BedrockTargetTransformInfo.h - Bedrock costs ---------- -*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#ifndef LLVM_LIB_TARGET_BEDROCK_BEDROCKTARGETTRANSFORMINFO_H
#define LLVM_LIB_TARGET_BEDROCK_BEDROCKTARGETTRANSFORMINFO_H

#include "BedrockSubtarget.h"
#include "BedrockTargetMachine.h"
#include "llvm/CodeGen/BasicTTIImpl.h"

namespace llvm {

/// The costs that follow from which operations are legal.
class BedrockTTIImpl final : public BasicTTIImplBase<BedrockTTIImpl> {
  using BaseT = BasicTTIImplBase<BedrockTTIImpl>;
  friend BaseT;

  const BedrockSubtarget *ST;
  const BedrockTargetLowering *TLI;

  const BedrockSubtarget *getST() const { return ST; }
  const BedrockTargetLowering *getTLI() const { return TLI; }

public:
  BedrockTTIImpl(const BedrockTargetMachine *TM, const Function &F)
      : BaseT(TM, F.getDataLayout()), ST(TM->getSubtargetImpl(F)),
        TLI(ST->getTargetLowering()) {}
};

} // namespace llvm

#endif // LLVM_LIB_TARGET_BEDROCK_BEDROCKTARGETTRANSFORMINFO_H
