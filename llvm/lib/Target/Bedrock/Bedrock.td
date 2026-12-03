//===-- Bedrock.td - Describe the Bedrock target -----------*- tablegen -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

include "llvm/Target/Target.td"
include "llvm/TableGen/SearchableTable.td"

include "BedrockClasses.td"
include "Generated/BedrockGenFeatures.td"
include "Generated/BedrockGenRegisters.td"
include "Generated/BedrockGenTables.td"
include "Generated/BedrockGenOperands.td"
include "Generated/BedrockGenInstructions.td"

def : ProcessorModel<"generic", NoSchedModel, []>;

def BedrockInstrInfo : InstrInfo;

def BedrockAsmParser : AsmParser {
  let ShouldEmitMatchRegisterAltName = 0;
}

def BedrockAsmWriter : AsmWriter;

def Bedrock : Target {
  let InstructionSet = BedrockInstrInfo;
  let AssemblyParsers = [BedrockAsmParser];
  let AssemblyWriters = [BedrockAsmWriter];
  let AllowRegisterRenaming = 0;
}
