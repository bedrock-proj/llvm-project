//===-- BedrockMCAsmInfo.cpp - Bedrock assembly properties ----------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "MCTargetDesc/BedrockMCAsmInfo.h"
#include "MCTargetDesc/BedrockBaseInfo.h"
#include "llvm/ADT/SmallVector.h"

using namespace llvm;

void BedrockMCAsmInfo::anchor() {}

BedrockMCAsmInfo::BedrockMCAsmInfo(const Triple &TT) {
  CodePointerSize = 8;
  CalleeSaveStackSlotSize = 8;
  MaxInstLength = BedrockISA::MaxInstructionBytes;
  CommentString = ";";
  SymbolQuoteCharacter = '`';
  UsesELFSectionDirectiveForBSS = true;
  SupportsDebugInformation = true;
  ExceptionsType = ExceptionHandling::DwarfCFI;

  SmallVector<AtSpecifier, 0> Notations;
  for (const BedrockII::SelectableRelocation &R :
       BedrockII::getSelectableRelocations())
    Notations.push_back({R.Type, R.Notation});
  initializeAtSpecifiers(Notations);
}

bool BedrockMCAsmInfo::isValidUnquotedName(StringRef Name) const {
  return MCAsmInfoELF::isValidUnquotedName(Name) &&
         !BedrockMC::isReservedName(Name);
}
