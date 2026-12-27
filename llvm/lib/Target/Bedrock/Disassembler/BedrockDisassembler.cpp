//===-- BedrockDisassembler.cpp - Decode Bedrock instructions -------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "MCTargetDesc/BedrockBaseInfo.h"
#include "MCTargetDesc/BedrockMCTargetDesc.h"
#include "TargetInfo/BedrockTargetInfo.h"
#include "llvm/MC/MCContext.h"
#include "llvm/MC/MCDecoder.h"
#include "llvm/MC/MCDecoderOps.h"
#include "llvm/MC/MCDisassembler/MCDisassembler.h"
#include "llvm/MC/MCInst.h"
#include "llvm/MC/MCInstrInfo.h"
#include "llvm/MC/MCRegisterInfo.h"
#include "llvm/MC/MCSubtargetInfo.h"
#include "llvm/MC/TargetRegistry.h"
#include "llvm/Support/Compiler.h"

using namespace llvm;
using namespace llvm::MCD;

#define DEBUG_TYPE "bedrock-disassembler"

using DecodeStatus = MCDisassembler::DecodeStatus;

namespace {

class BedrockDisassembler : public MCDisassembler {
  std::unique_ptr<const MCInstrInfo> MCII;

public:
  BedrockDisassembler(const MCSubtargetInfo &STI, MCContext &Ctx,
                      std::unique_ptr<const MCInstrInfo> MCII)
      : MCDisassembler(STI, Ctx), MCII(std::move(MCII)) {}

  DecodeStatus getInstruction(MCInst &MI, uint64_t &Size,
                              ArrayRef<uint8_t> Bytes, uint64_t Address,
                              raw_ostream &CStream) const override;

private:
  bool decodeTail(MCInst &MI, ArrayRef<uint8_t> Bytes) const;
};

} // end anonymous namespace

static DecodeStatus decodeRegister(MCInst &MI, uint64_t Number, unsigned Class,
                                   const MCDisassembler *Decoder) {
  const MCRegisterClass &RC =
      Decoder->getContext().getRegisterInfo()->getRegClass(Class);
  if (Number >= RC.getNumRegs())
    return MCDisassembler::Fail;
  MI.addOperand(MCOperand::createReg(RC.getRegister(Number)));
  return MCDisassembler::Success;
}

#define DECODE_REGISTER_CLASS(NAME)                                            \
  static DecodeStatus Decode##NAME##RegisterClass(                             \
      MCInst &MI, uint64_t Number, uint64_t, const MCDisassembler *Decoder) {  \
    return decodeRegister(MI, Number, Bedrock::NAME##RegClassID, Decoder);     \
  }
DECODE_REGISTER_CLASS(GPR64)
DECODE_REGISTER_CLASS(SREG)
DECODE_REGISTER_CLASS(PR)

template <unsigned Least>
static DecodeStatus decodeUImm(MCInst &MI, uint64_t Value, uint64_t,
                               const MCDisassembler *) {
  MI.addOperand(MCOperand::createImm(Value));
  return Value >= Least ? MCDisassembler::Success : MCDisassembler::Fail;
}

static DecodeStatus decodePageLevel(MCInst &MI, uint64_t Value, uint64_t,
                                    const MCDisassembler *) {
  MI.addOperand(MCOperand::createImm(Value));
  return Value >= 1 && Value <= 4 ? MCDisassembler::Success
                                  : MCDisassembler::Fail;
}

static DecodeStatus decodeRelField(MCInst &MI, uint64_t Value, uint64_t,
                                   const MCDisassembler *) {
  MI.addOperand(MCOperand::createImm(SignExtend64<8>(Value)));
  return MCDisassembler::Success;
}

template <unsigned Mask>
static DecodeStatus decodeCond(MCInst &MI, uint64_t Value, uint64_t,
                               const MCDisassembler *) {
  MI.addOperand(MCOperand::createImm(Value));
  return (Mask >> Value) & 1 ? MCDisassembler::Success : MCDisassembler::Fail;
}

static DecodeStatus decodeOrder(MCInst &MI, uint64_t Value, uint64_t,
                                const MCDisassembler *) {
  MI.addOperand(MCOperand::createImm(Value));
  return Value <= 4 ? MCDisassembler::Success : MCDisassembler::Fail;
}

// What follows the header is not known here. These leave a place for it, which
// decodeTail fills.
static DecodeStatus decodePayload(MCInst &MI, const MCDisassembler *) {
  MI.addOperand(MCOperand::createImm(0));
  return MCDisassembler::Success;
}

static DecodeStatus decodeEAField(MCInst &MI, uint64_t Field, uint64_t,
                                  const MCDisassembler *) {
  for (unsigned I = 0; I != BedrockII::NumEAOperands; ++I)
    MI.addOperand(MCOperand::createImm(Field));
  return MCDisassembler::Success;
}

#include "BedrockGenDisassemblerTables.inc"

/// Read the descriptors and the payloads after the header into the operands.
bool BedrockDisassembler::decodeTail(MCInst &MI, ArrayRef<uint8_t> Bytes) const {
  using namespace BedrockISA;
  const MCInstrDesc &Desc = MCII->get(MI.getOpcode());
  const MCRegisterInfo &MRI = *getContext().getRegisterInfo();
  Bytes = Bytes.drop_front(Desc.getSize());

  auto ReadPayload = [&](unsigned Size) -> std::optional<int64_t> {
    if (Bytes.size() < Size)
      return std::nullopt;
    uint64_t Value = 0;
    for (unsigned I = 0; I != Size; ++I)
      Value |= uint64_t(Bytes[I]) << (8 * I);
    Bytes = Bytes.drop_front(Size);
    return SignExtend64(Value, 8 * Size);
  };

  // The descriptors.
  SmallVector<std::pair<unsigned, unsigned>, 2> Displacements;
  for (unsigned High : {0, 1}) {
    unsigned OpNo = BedrockII::getEAOperand(Desc, High);
    if (OpNo == BedrockII::NoOperand)
      continue;
    uint64_t Field = MI.getOperand(OpNo).getImm();
    const EAFormBits *Form = nullptr;
    uint64_t Descriptor = 0;
    for (const EAFormBits &F : EAForms) {
      unsigned Size = F.Descriptor.size() / 8;
      if (!matchesPattern(F.Compact, Field) || Bytes.size() < Size)
        continue;
      Descriptor = 0;
      for (uint8_t Byte : Bytes.take_front(Size))
        Descriptor = Descriptor << 8 | Byte;
      if (!matchesPattern(F.Descriptor, Descriptor))
        continue;
      Form = &F;
      break;
    }
    if (!Form)
      return false;
    Bytes = Bytes.drop_front(Form->Descriptor.size() / 8);

    auto SetRegister = [&](unsigned Part, unsigned Class, char Letter) {
      uint64_t Number = extractField(Form->Compact, Field, Letter) |
                        extractField(Form->Descriptor, Descriptor, Letter);
      const MCRegisterClass &RC = MRI.getRegClass(Class);
      if (Number >= RC.getNumRegs())
        return false;
      MI.getOperand(OpNo + Part) =
          MCOperand::createReg(RC.getRegister(Number));
      return true;
    };
    for (unsigned Part :
         {BedrockII::EASegment, BedrockII::EABase, BedrockII::EAIndex})
      MI.getOperand(OpNo + Part) = MCOperand::createReg(MCRegister());
    if (Form->Segment && !SetRegister(BedrockII::EASegment,
                                      Bedrock::SREGRegClassID, Form->Segment))
      return false;
    if (Form->Base == 'S')
      MI.getOperand(OpNo + BedrockII::EABase).setReg(Bedrock::SP);
    else if (Form->Base == 'P')
      MI.getOperand(OpNo + BedrockII::EABase).setReg(Bedrock::PC);
    else if (Form->Base != '0' &&
             !SetRegister(BedrockII::EABase, Bedrock::GPR64RegClassID,
                          Form->Base))
      return false;
    if (Form->Index && !SetRegister(BedrockII::EAIndex,
                                    Bedrock::GPR64RegClassID, Form->Index))
      return false;
    MI.getOperand(OpNo + BedrockII::EAMode)
        .setImm(BedrockII::makeEAMode(Form->Update));
    MI.getOperand(OpNo + BedrockII::EADisplacement).setImm(0);
    if (unsigned Size = getEAPayloadBytes(Form->Compact, Field))
      Displacements.emplace_back(OpNo, Size);
  }

  for (auto [OpNo, Size] : Displacements) {
    std::optional<int64_t> Value = ReadPayload(Size);
    if (!Value)
      return false;
    MI.getOperand(OpNo + BedrockII::EADisplacement).setImm(*Value);
    // The text of a displacement of zero says that it has a payload.
    MCOperand &Mode = MI.getOperand(OpNo + BedrockII::EAMode);
    if (*Value == 0)
      Mode.setImm(BedrockII::makeEAMode(BedrockII::getEAUpdate(Mode.getImm()),
                                        /*DisplacementBytes=*/1));
  }
  for (unsigned I = 0; I != BedrockII::MaxPayloads; ++I) {
    unsigned OpNo = BedrockII::getPayloadOperand(Desc, I);
    if (OpNo == BedrockII::NoOperand)
      continue;
    std::optional<int64_t> Value =
        ReadPayload(BedrockII::getPayloadBytes(Desc, I));
    if (!Value)
      return false;
    MI.getOperand(OpNo).setImm(*Value);
  }
  return true;
}

DecodeStatus BedrockDisassembler::getInstruction(MCInst &MI, uint64_t &Size,
                                                 ArrayRef<uint8_t> Bytes,
                                                 uint64_t Address,
                                                 raw_ostream &CStream) const {
  Size = 0;
  if (Bytes.empty())
    return MCDisassembler::Fail;

  // The first byte gives the length.
  const uint8_t First = Bytes[0];
  const unsigned Length = First < 0x80   ? 1
                          : First < 0xc0 ? 2
                                         : 3 + ((First >> 2) & 15);
  if (Length > BedrockISA::MaxInstructionBytes || Length > Bytes.size())
    return MCDisassembler::Fail;
  const ArrayRef<uint8_t> Next = Bytes.drop_front(Length);
  Bytes = Bytes.take_front(Length);

  static constexpr std::pair<unsigned, const uint8_t *> Tables[] = {
      {1, DecoderTableHeader18},  {2, DecoderTableHeader216},
      {3, DecoderTableHeader324}, {4, DecoderTableHeader432},
      {5, DecoderTableHeader540}, {6, DecoderTableHeader648},
  };
  bool IsDecoded = false;
  for (auto [HeaderBytes, Table] : Tables) {
    if (std::min(HeaderBytes, 3u) != std::min(Length, 3u) ||
        HeaderBytes > Length)
      continue;
    uint64_t Header = 0;
    for (uint8_t Byte : Bytes.take_front(HeaderBytes))
      Header = Header << 8 | Byte;
    MI.clear();
    if (decodeInstruction(Table, MI, Header, Address, this, STI) ==
        MCDisassembler::Success) {
      IsDecoded = true;
      break;
    }
  }
  if (!IsDecoded || !decodeTail(MI, Bytes))
    return MCDisassembler::Fail;
  Size = Length;

  // The body of a repeat is the instruction after it.
  if (MI.getOpcode() == Bedrock::REPcc_reg) {
    MCInst *Body = getContext().createMCInst();
    uint64_t BodySize;
    if (getInstruction(*Body, BodySize, Next, Address + Length, CStream) !=
            MCDisassembler::Success ||
        !BedrockMC::isRepeatBody(
            *Body, MI.getOperand(BedrockMC::RepeatCond).getImm(), *MCII))
      return MCDisassembler::Fail;
    MI.getOperand(BedrockMC::RepeatedBody) = MCOperand::createInst(Body);
    Size += BodySize;
  }

  // Say the length and the padding if the text alone does not give them.
  const MCRegisterInfo &MRI = *getContext().getRegisterInfo();
  if (Length != BedrockMC::getAssembledBytes(MI, *MCII, MRI)) {
    ArrayRef<uint8_t> Padding =
        Bytes.drop_front(BedrockMC::getRequiredBytes(MI, *MCII, MRI));
    MCInst Assembled = MI;
    BedrockMC::widenRelativeForm(Assembled, Length, *MCII, MRI);
    unsigned Wanted =
        Length - BedrockMC::getAssembledBytes(Assembled, *MCII, MRI);
    MI.setFlags(Length);
    if (any_of(Padding, [](uint8_t Byte) { return Byte != 0; })) {
      for (unsigned I = Padding.size(); I < Wanted; ++I)
        MI.addOperand(MCOperand::createImm(0));
      for (uint8_t Byte : Padding)
        MI.addOperand(MCOperand::createImm(Byte));
    }
  }
  return MCDisassembler::Success;
}

static MCDisassembler *createBedrockDisassembler(const Target &T,
                                                 const MCSubtargetInfo &STI,
                                                 MCContext &Ctx) {
  return new BedrockDisassembler(
      STI, Ctx, std::unique_ptr<const MCInstrInfo>(T.createMCInstrInfo()));
}

extern "C" LLVM_ABI LLVM_EXTERNAL_VISIBILITY void
LLVMInitializeBedrockDisassembler() {
  TargetRegistry::RegisterMCDisassembler(getTheBedrockTarget(),
                                         createBedrockDisassembler);
}
