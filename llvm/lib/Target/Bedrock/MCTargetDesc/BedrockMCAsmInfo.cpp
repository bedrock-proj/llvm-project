//===-- BedrockMCAsmInfo.cpp - Bedrock assembly properties ----------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "MCTargetDesc/BedrockMCAsmInfo.h"
#include "MCTargetDesc/BedrockBaseInfo.h"

using namespace llvm;

static constexpr MCAsmInfo::AtSpecifier AtSpecifiers[] = {
    {BedrockII::S_ABS64, "abs64"},
    {BedrockII::S_PCREL32, "pcrel32"},
    {BedrockII::S_PCREL64, "pcrel64"},
    {BedrockII::S_GOTPCREL32, "gotpcrel32"},
    {BedrockII::S_GOTPCREL64, "gotpcrel64"},
    {BedrockII::S_PLT32, "plt32"},
    {BedrockII::S_PLT64, "plt64"},
    {BedrockII::S_TLS_OFFSET32, "tls_offset32"},
    {BedrockII::S_TLS_OFFSET64, "tls_offset64"},
    {BedrockII::S_TLSDESC32, "tlsdesc32"},
    {BedrockII::S_TLSDESC64, "tlsdesc64"},
};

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
  initializeAtSpecifiers(AtSpecifiers);
}

bool BedrockMCAsmInfo::isValidUnquotedName(StringRef Name) const {
  return MCAsmInfoELF::isValidUnquotedName(Name) &&
         !BedrockMC::isReservedName(Name);
}
