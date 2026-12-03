//===-- BedrockBaseInfo.cpp - The generated encoding tables ---------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "BedrockBaseInfo.h"
#include "BedrockMCTargetDesc.h"
#include "llvm/ADT/APFloat.h"
#include "llvm/MC/MCInst.h"
#include "llvm/MC/MCInstrDesc.h"
#include "llvm/MC/MCRegisterInfo.h"
#include "llvm/Support/ErrorHandling.h"
#include "llvm/Support/MathExtras.h"
#include <iterator>

using namespace llvm;

namespace llvm {
namespace Bedrock {
#define GET_BedrockOpcodeSpaces_IMPL
#define GET_BedrockLengthFields_IMPL
#define GET_BedrockAllowedValues_IMPL
#define GET_BedrockOperandRelations_DECL
#define GET_BedrockOperandRelations_IMPL
#define GET_BedrockEAEncodings_IMPL
#define GET_BedrockEAOperandKindTable_DECL
#define GET_BedrockEAOperandKindTable_IMPL
#include "BedrockGenSearchableTables.inc"
} // namespace Bedrock
} // namespace llvm

bool Bedrock::allows(unsigned Set, uint64_t Bits) {
  if (Set == 0)
    return true;
  for (const BedrockAllowedValue &Run : BedrockAllowedValues)
    if (Run.Set == Set && Run.Start <= Bits && Bits <= Run.End)
      return true;
  return false;
}

const Bedrock::BedrockOperandRelation *
Bedrock::brokenRelation(const MCInst &MI, const MCRegisterInfo &MRI) {
  for (const BedrockOperandRelation &Relation :
       lookupOperandRelations(MI.getOpcode())) {
    const MCOperand &First = MI.getOperand(Relation.First);
    const MCOperand &Second = MI.getOperand(Relation.Second);
    if (!Relation.Sum && MRI.regsOverlap(First.getReg(), Second.getReg()))
      return &Relation;
    // An immediate in a field has its value at assembly.
    if (Relation.Sum && First.isImm() && Second.isImm() &&
        uint64_t(First.getImm()) + uint64_t(Second.getImm()) >=
            Relation.Limit)
      return &Relation;
  }
  return nullptr;
}

static const fltSemantics &semanticsOf(unsigned Bits) {
  switch (Bits) {
  case 16:
    return APFloat::IEEEhalf();
  case 32:
    return APFloat::IEEEsingle();
  default:
    return APFloat::IEEEdouble();
  }
}

// The bits of the trailing significand field of the format of Bits bits.
static unsigned trailingBits(unsigned Bits) {
  return APFloat::semanticsPrecision(semanticsOf(Bits)) - 1;
}

// The NaN of the format of Bits bits with the sign and the trailing
// significand field.
static uint64_t encodeNaN(bool Negative, uint64_t Trailing, unsigned Bits) {
  unsigned T = trailingBits(Bits);
  return uint64_t(Negative) << (Bits - 1) |
         maskTrailingOnes<uint64_t>(Bits - 1 - T) << T | Trailing;
}

uint64_t Bedrock::convertFloat(uint64_t Bits, unsigned FromBits,
                               unsigned ToBits) {
  APFloat Value(semanticsOf(FromBits), APInt(FromBits, Bits));
  if (Value.isNaN()) {
    unsigned From = trailingBits(FromBits), To = trailingBits(ToBits);
    uint64_t Payload = Bits & maskTrailingOnes<uint64_t>(From);
    uint64_t Aligned =
        From <= To ? Payload << (To - From) : Payload >> (From - To);
    return encodeNaN(Value.isNegative(), Aligned | uint64_t(1) << (To - 1),
                     ToBits);
  }
  bool LosesInfo;
  Value.convert(semanticsOf(ToBits), APFloat::rmNearestTiesToEven,
                &LosesInfo);
  return Value.bitcastToAPInt().getZExtValue();
}

std::optional<uint64_t> Bedrock::narrowFloat(uint64_t Bits, unsigned WideBits,
                                             unsigned NarrowBits) {
  APFloat Value(semanticsOf(WideBits), APInt(WideBits, Bits));
  uint64_t Narrow;
  if (Value.isNaN()) {
    unsigned Wide = trailingBits(WideBits);
    uint64_t Payload = Bits & maskTrailingOnes<uint64_t>(Wide);
    Narrow = encodeNaN(Value.isNegative(),
                       Payload >> (Wide - trailingBits(NarrowBits)),
                       NarrowBits);
  } else {
    bool LosesInfo;
    Value.convert(semanticsOf(NarrowBits), APFloat::rmNearestTiesToEven,
                  &LosesInfo);
    Narrow = Value.bitcastToAPInt().getZExtValue();
  }
  if (convertFloat(Narrow, NarrowBits, WideBits) != Bits)
    return std::nullopt;
  return Narrow;
}

ArrayRef<Bedrock::BedrockEAEncoding> Bedrock::eaEncodings() {
  return BedrockEAEncodings;
}

const Bedrock::BedrockEAOperandKind &Bedrock::eaOperandKind(unsigned Kind) {
  const BedrockEAOperandKind *Found = lookupEAOperandKind(Kind);
  assert(Found && "no such EA kind");
  return *Found;
}

StringRef Bedrock::profileOf(const BedrockEAEncoding &Encoding) {
  return getBedrockEAEncodingStr(Encoding.Profile);
}

StringRef Bedrock::profileOf(const BedrockEAOperandKind &Kind) {
  return getBedrockEAOperandKindStr(Kind.Profile);
}

std::string Bedrock::scaleOf(const BedrockEAOperandKind &Kind) {
  if (Kind.Width)
    return std::to_string(Kind.Width / 8);
  return getBedrockEAOperandKindStr(Kind.Scale).str();
}

StringRef Bedrock::formOf(const BedrockEAEncoding &Encoding) {
  return getBedrockEAEncodingStr(Encoding.Form);
}

bool Bedrock::takesEncoding(const BedrockEAOperandKind &Kind,
                            const BedrockEAEncoding &Encoding) {
  return profileOf(Kind) == profileOf(Encoding) &&
         (Kind.Forms >> Encoding.FormIndex & 1);
}

const Bedrock::BedrockOpcodeSpace *Bedrock::findOpcodeSpace(uint8_t Byte0,
                                                            uint8_t Byte1) {
  for (const BedrockOpcodeSpace &Space : BedrockOpcodeSpaces) {
    if ((Byte0 & Space.FramingMask) != Space.Framing)
      continue;
    if (!Space.HasClass)
      return &Space;
    // The class field follows the framing, from bit 7 of byte 0.
    uint16_t Header = uint16_t(Byte0) << 8 | Byte1;
    unsigned Class = (Header >> (16 - Space.FramingBits - Space.ClassBits)) &
                     maskTrailingOnes<unsigned>(Space.ClassBits);
    if (Class >= Space.ClassLo && Class <= Space.ClassHi)
      return &Space;
  }
  return nullptr;
}

const Bedrock::BedrockLengthField &Bedrock::lengthField() {
  return BedrockLengthFields[0];
}

std::optional<unsigned>
Bedrock::encodedLength(const BedrockOpcodeSpace &Space, uint8_t Byte0) {
  if (!Space.HasClass)
    return Space.HeaderBytes;
  const BedrockLengthField &Field = lengthField();
  unsigned L = (Byte0 >> Field.Lo) & maskTrailingOnes<unsigned>(Field.Bits);
  if (L == Field.Invalid)
    return std::nullopt;
  return L + Field.Base;
}

SmallVector<unsigned, 4> Bedrock::eaOperandIndices(uint64_t TSFlags) {
  SmallVector<unsigned, 4> Indices;
  for (unsigned Slot = 0; Slot != 4; ++Slot) {
    unsigned Index = (TSFlags >> (5 * Slot)) & 31;
    if (Index != 31)
      Indices.push_back(Index);
  }
  return Indices;
}

SmallVector<Bedrock::PayloadSlot, 4> Bedrock::payloadSlots(uint64_t TSFlags) {
  SmallVector<PayloadSlot, 4> Slots;
  for (unsigned Slot = 0; Slot != 4; ++Slot) {
    unsigned Bits = (TSFlags >> (20 + 8 * Slot)) & 0xFF;
    if ((Bits & 31) != 31)
      Slots.push_back({Bits & 31, 1u << ((Bits >> 5) & 3), (Bits >> 7) != 0});
  }
  return Slots;
}

std::optional<unsigned> Bedrock::bodyOperand(const MCInstrDesc &Desc) {
  for (unsigned OpNo = 0; OpNo != Desc.getNumOperands(); ++OpNo)
    if (Desc.operands()[OpNo].OperandType == OPERAND_BODY)
      return OpNo;
  return std::nullopt;
}

unsigned Bedrock::eaBytes(const MCInst &MI, unsigned OpNo) {
  const BedrockEAEncoding &Selector =
      BedrockEAEncodings[MI.getOperand(OpNo + EASelector).getImm()];
  return Selector.DescriptorBytes + Selector.PayloadBits / 8;
}

unsigned Bedrock::requiredLength(const MCInst &MI, const MCInstrDesc &Desc) {
  unsigned Length = Desc.getSize();
  for (unsigned OpNo : eaOperandIndices(Desc.TSFlags))
    Length += eaBytes(MI, OpNo);
  for (const PayloadSlot &Slot : payloadSlots(Desc.TSFlags))
    Length += Slot.Bytes;
  return Length;
}
