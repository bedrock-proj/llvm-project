//===-- Bedrock.h - Bedrock code generation ------------------- -*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#ifndef LLVM_LIB_TARGET_BEDROCK_BEDROCK_H
#define LLVM_LIB_TARGET_BEDROCK_BEDROCK_H

#include "MCTargetDesc/BedrockBaseInfo.h"
#include "MCTargetDesc/BedrockMCTargetDesc.h"
#include "llvm/Support/CodeGen.h"

namespace llvm {

class BedrockTargetMachine;
class FunctionPass;
class PassRegistry;

FunctionPass *createBedrockISelDag(BedrockTargetMachine &TM,
                                   CodeGenOptLevel OptLevel);

FunctionPass *createBedrockAddressUpdatePass();
FunctionPass *createBedrockCompareJumpPass();
FunctionPass *createBedrockGatherScatterPass();
FunctionPass *createBedrockLoopBoundPass();
FunctionPass *createBedrockBranchConditionsPass();
FunctionPass *createBedrockPredicateLoopPass();
FunctionPass *createBedrockZeroExtensionPass();

void initializeBedrockAddressUpdatePass(PassRegistry &);
void initializeBedrockAsmPrinterPass(PassRegistry &);
void initializeBedrockCompareJumpPass(PassRegistry &);
void initializeBedrockDAGToDAGISelLegacyPass(PassRegistry &);
void initializeBedrockGatherScatterPass(PassRegistry &);
void initializeBedrockLoopBoundPass(PassRegistry &);
void initializeBedrockBranchConditionsPass(PassRegistry &);
void initializeBedrockPredicateLoopPass(PassRegistry &);
void initializeBedrockZeroExtensionPass(PassRegistry &);

} // namespace llvm

#endif // LLVM_LIB_TARGET_BEDROCK_BEDROCK_H
