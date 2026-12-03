//===-- BedrockDisassembler.cpp - Disassemble Bedrock instructions --------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// Reads an instruction record (Encoding chapter): byte 0 gives the opcode space
// and the encoded length, the generated decoder table of the opcode header
// length selects the instruction, and the payloads follow in payload order.
// The operand decoders read the header fields; the payloads are read after the
// instruction is known.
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
#include "llvm/Support/MathExtras.h"

using namespace llvm;
using namespace llvm::MCD;

#define DEBUG_TYPE "bedrock-disassembler"

using DecodeStatus = MCDisassembler::DecodeStatus;

namespace {

class BedrockDisassembler : public MCDisassembler {
  std::unique_ptr<const MCInstrInfo> MCII;

public:
  BedrockDisassembler(const MCSubtargetInfo &STI, MCContext &Ctx,
                      const MCInstrInfo *MCII)
      : MCDisassembler(STI, Ctx), MCII(MCII) {}

  DecodeStatus getInstruction(MCInst &MI, uint64_t &Size,
                              ArrayRef<uint8_t> Bytes, uint64_t Address,
                              raw_ostream &CStream) const override;

private:
  DecodeStatus readPayloads(MCInst &MI, const MCInstrDesc &Desc,
                            ArrayRef<uint8_t> Record,
                            unsigned &Required) const;
};

} // end anonymous namespace

static MCRegister registerOf(const MCDisassembler *Decoder, unsigned Class,
                             unsigned Encoding) {
  const MCRegisterInfo *MRI = Decoder->getContext().getRegisterInfo();
  for (MCPhysReg Reg : MRI->getRegClass(Class))
    if (MRI->getEncodingValue(Reg) == Encoding)
      return Reg;
  return MCRegister();
}

template <unsigned Class>
static DecodeStatus decodeRegister(MCInst &MI, uint64_t Encoding,
                                   uint64_t Address,
                                   const MCDisassembler *Decoder) {
  MCRegister Reg = registerOf(Decoder, Class, Encoding);
  if (!Reg)
    return MCDisassembler::Fail;
  MI.addOperand(MCOperand::createReg(Reg));
  return MCDisassembler::Success;
}

// An operand without bits takes only the instruction and the decoder.
template <unsigned Reg>
static DecodeStatus decodeFixedRegister(MCInst &MI, const MCDisassembler *) {
  MI.addOperand(MCOperand::createReg(Reg));
  return MCDisassembler::Success;
}

template <int64_t Value>
static DecodeStatus decodeFixedImmediate(MCInst &MI, const MCDisassembler *) {
  MI.addOperand(MCOperand::createImm(Value));
  return MCDisassembler::Success;
}

template <unsigned Bits, bool Signed, unsigned Allowed>
static DecodeStatus decodeImmediate(MCInst &MI, uint64_t Field, uint64_t,
                                    const MCDisassembler *) {
  if (!Bedrock::allows(Allowed, Field))
    return MCDisassembler::Fail;
  MI.addOperand(MCOperand::createImm(
      Signed ? SignExtend64<Bits>(Field) : int64_t(Field)));
  return MCDisassembler::Success;
}

// readPayloads fills the operand after the instruction is known. Until then
// it holds the number of the set of values that the payload takes.
template <unsigned Bits, bool Signed, unsigned Allowed>
static DecodeStatus decodePayloadImmediate(MCInst &MI,
                                           const MCDisassembler *) {
  MI.addOperand(MCOperand::createImm(Allowed));
  return MCDisassembler::Success;
}

// getInstruction decodes the body after the record.
static DecodeStatus decodeBody(MCInst &MI, const MCDisassembler *) {
  MI.addOperand(MCOperand::createImm(0));
  return MCDisassembler::Success;
}

// The selector gives the compact encoding and the base that it holds;
// readPayloads fills the descriptor, its registers and the value. Until then
// the value sub-operand holds the operand kind.
template <unsigned Kind>
static DecodeStatus decodeEA(MCInst &MI, uint64_t Selector, uint64_t,
                             const MCDisassembler *Decoder) {
  using namespace Bedrock;
  const BedrockEAOperandKind &OperandKind = eaOperandKind(Kind);
  ArrayRef<BedrockEAEncoding> Rows = eaEncodings();
  for (unsigned Row = 0; Row != Rows.size(); ++Row) {
    const BedrockEAEncoding &Encoding = Rows[Row];
    if (Encoding.Kind == EAExtended ||
        (Selector & Encoding.Mask) != Encoding.Value ||
        profileOf(Encoding) != profileOf(OperandKind))
      continue;
    // A form that the operand excludes is a reserved encoding.
    if (!takesEncoding(OperandKind, Encoding))
      return MCDisassembler::Fail;
    MCRegister Base = Encoding.FixedBase;
    if (Encoding.BaseBits) {
      Base = registerOf(Decoder, Encoding.BaseClass,
                        (Selector >> Encoding.BaseLo) &
                            maskTrailingOnes<uint64_t>(Encoding.BaseBits));
      if (!Base)
        return MCDisassembler::Fail;
    }
    MI.addOperand(MCOperand::createImm(Row));
    MI.addOperand(MCOperand::createImm(-1));
    MI.addOperand(MCOperand::createReg(MCRegister()));
    MI.addOperand(MCOperand::createReg(Base));
    MI.addOperand(MCOperand::createReg(MCRegister()));
    MI.addOperand(MCOperand::createImm(Kind));
    return MCDisassembler::Success;
  }
  // No form of the profile matches the selector.
  return MCDisassembler::Fail;
}

#include "BedrockGenDisassemblerTables.inc"

namespace {
// Every opcode header fits a 64-bit integer.
template <> constexpr uint32_t InsnBitWidth<uint64_t> = 64;
} // end anonymous namespace

// In a named namespace as in BedrockBaseInfo.cpp: the generated lookup comes
// with a string accessor that this file does not call.
namespace llvm {
namespace Bedrock {
struct BedrockDecoderTable {
  uint8_t HeaderBytes;
  const uint8_t *Table;
};

#define GET_BedrockDecoderTables_DECL
#define GET_BedrockDecoderTables_IMPL
#include "BedrockGenSearchableTables.inc"
} // namespace Bedrock
} // namespace llvm

static uint64_t readBigEndian(ArrayRef<uint8_t> Bytes) {
  uint64_t Value = 0;
  for (uint8_t Byte : Bytes)
    Value = Value << 8 | Byte;
  return Value;
}

static int64_t readLittleEndian(ArrayRef<uint8_t> Bytes, bool Signed) {
  uint64_t Value = 0;
  for (unsigned I = 0; I != Bytes.size(); ++I)
    Value |= uint64_t(Bytes[I]) << (8 * I);
  return Signed ? SignExtend64(Value, 8 * Bytes.size()) : int64_t(Value);
}

DecodeStatus BedrockDisassembler::readPayloads(MCInst &MI,
                                               const MCInstrDesc &Desc,
                                               ArrayRef<uint8_t> Record,
                                               unsigned &Required) const {
  using namespace Bedrock;
  ArrayRef<BedrockEAEncoding> Rows = eaEncodings();
  SmallVector<unsigned, 4> EAs = eaOperandIndices(Desc.TSFlags);
  unsigned Offset = Desc.getSize();
  auto Take = [&](unsigned Bytes) -> std::optional<ArrayRef<uint8_t>> {
    if (Offset + Bytes > Record.size())
      return std::nullopt;
    ArrayRef<uint8_t> Taken = Record.slice(Offset, Bytes);
    Offset += Bytes;
    return Taken;
  };

  // Each extended EA descriptor.
  for (unsigned OpNo : EAs) {
    const BedrockEAEncoding &Selector =
        Rows[MI.getOperand(OpNo + EASelector).getImm()];
    if (!Selector.DescriptorBytes)
      continue;
    auto Bytes = Take(Selector.DescriptorBytes);
    if (!Bytes)
      return MCDisassembler::Fail;
    uint64_t Descriptor = readBigEndian(*Bytes);
    const BedrockEAOperandKind &Kind =
        eaOperandKind(MI.getOperand(OpNo + EAValue).getImm());
    std::optional<unsigned> Found;
    for (unsigned Row = 0; Row != Rows.size(); ++Row) {
      const BedrockEAEncoding &Encoding = Rows[Row];
      if (Encoding.Kind == EAExtended &&
          Encoding.Bits == 8 * Selector.DescriptorBytes &&
          profileOf(Encoding) == profileOf(Kind) &&
          (Descriptor & Encoding.Mask) == Encoding.Value) {
        Found = Row;
        break;
      }
    }
    // No form matches the descriptor, or the operand excludes the form.
    if (!Found || !takesEncoding(Kind, Rows[*Found]))
      return MCDisassembler::Fail;
    const BedrockEAEncoding &Address = Rows[*Found];
    auto Field = [&](unsigned Lo, unsigned Bits, unsigned Class) {
      return Bits ? registerOf(this, Class,
                               (Descriptor >> Lo) &
                                   maskTrailingOnes<uint64_t>(Bits))
                  : MCRegister();
    };
    MCRegister Segment =
        Field(Address.SegmentLo, Address.SegmentBits, Address.SegmentClass);
    MCRegister Base = Address.BaseBits
                          ? Field(Address.BaseLo, Address.BaseBits,
                                  Address.BaseClass)
                          : MCRegister(Address.FixedBase);
    MCRegister Index =
        Field(Address.IndexLo, Address.IndexBits, Address.IndexClass);
    if ((Address.SegmentBits && !Segment) || (Address.BaseBits && !Base) ||
        (Address.IndexBits && !Index))
      return MCDisassembler::Fail;
    MI.getOperand(OpNo + EADescriptor).setImm(*Found);
    MI.getOperand(OpNo + EASegment).setReg(Segment);
    MI.getOperand(OpNo + EABase).setReg(Base);
    MI.getOperand(OpNo + EAIndex).setReg(Index);
  }
  // Each other payload that an EA operand selects.
  for (unsigned OpNo : EAs) {
    const BedrockEAEncoding &Selector =
        Rows[MI.getOperand(OpNo + EASelector).getImm()];
    int64_t Value = 0;
    if (Selector.PayloadBits) {
      auto Bytes = Take(Selector.PayloadBits / 8);
      if (!Bytes)
        return MCDisassembler::Fail;
      Value = readLittleEndian(*Bytes, Selector.PayloadSigned);
    }
    MI.getOperand(OpNo + EAValue).setImm(Value);
  }
  // Each payload that is not part of an EA operand.
  for (const PayloadSlot &Slot : payloadSlots(Desc.TSFlags)) {
    auto Bytes = Take(Slot.Bytes);
    if (!Bytes)
      return MCDisassembler::Fail;
    MCOperand &Op = MI.getOperand(Slot.Operand);
    if (!allows(Op.getImm(), readLittleEndian(*Bytes, false)))
      return MCDisassembler::Fail;
    Op.setImm(readLittleEndian(*Bytes, Slot.Signed));
  }
  Required = Offset;
  return MCDisassembler::Success;
}

DecodeStatus BedrockDisassembler::getInstruction(MCInst &MI, uint64_t &Size,
                                                 ArrayRef<uint8_t> Bytes,
                                                 uint64_t Address,
                                                 raw_ostream &CS) const {
  using namespace Bedrock;
  Size = 1;
  if (Bytes.empty())
    return MCDisassembler::Fail;
  const BedrockOpcodeSpace *Space =
      findOpcodeSpace(Bytes[0], Bytes.size() > 1 ? Bytes[1] : 0);
  if (!Space || Bytes.size() < Space->HeaderBytes)
    return MCDisassembler::Fail;
  std::optional<unsigned> Length = encodedLength(*Space, Bytes[0]);
  if (!Length || *Length < Space->HeaderBytes || Bytes.size() < *Length)
    return MCDisassembler::Fail;
  const BedrockDecoderTable *Table = lookupDecoderTable(Space->HeaderBytes);
  if (!Table)
    return MCDisassembler::Fail;

  uint64_t Header = readBigEndian(Bytes.take_front(Space->HeaderBytes));
  DecodeStatus Status =
      decodeInstruction(Table->Table, MI, Header, Address, this, STI);
  if (Status == MCDisassembler::Fail)
    return Status;
  const MCInstrDesc &Desc = MCII->get(MI.getOpcode());
  ArrayRef<uint8_t> Record = Bytes.take_front(*Length);
  unsigned Required;
  if (readPayloads(MI, Desc, Record, Required) == MCDisassembler::Fail)
    return MCDisassembler::Fail;
  // An extended instruction longer than its required length shows the length
  // that it has (Encoding chapter, Assembly Length).
  if (Space->HasClass && *Length > Required)
    MI.setFlags(*Length);
  Size = *Length;

  // The body of a repeat is the instruction after the record, and its Repeat
  // field allows it for this repeat.
  if (std::optional<unsigned> OpNo = bodyOperand(Desc)) {
    MCInst *Body = getContext().createMCInst();
    uint64_t BodySize;
    if (getInstruction(*Body, BodySize, Bytes.drop_front(Size), Address + Size,
                       CS) == MCDisassembler::Fail ||
        !takesBody(Desc.TSFlags, MCII->get(Body->getOpcode()).TSFlags))
      return MCDisassembler::Fail;
    MI.getOperand(*OpNo) = MCOperand::createInst(Body);
    Size += BodySize;
  }
  // Two operands that must differ name the same register, or two immediates
  // add to a value that the operation size does not take (Restrictions).
  if (brokenRelation(MI, *getContext().getRegisterInfo()))
    return MCDisassembler::Fail;
  return Status;
}

static MCDisassembler *createBedrockDisassembler(const Target &T,
                                                 const MCSubtargetInfo &STI,
                                                 MCContext &Ctx) {
  return new BedrockDisassembler(STI, Ctx, T.createMCInstrInfo());
}

extern "C" LLVM_ABI LLVM_EXTERNAL_VISIBILITY void
LLVMInitializeBedrockDisassembler() {
  TargetRegistry::RegisterMCDisassembler(getTheBedrockTarget(),
                                         createBedrockDisassembler);
}
