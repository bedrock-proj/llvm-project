//===-- BedrockClasses.td - Classes of the generated records -*- tablegen -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// The Bedrock specification generates the records in Generated/ from its
// declarations. These classes give each record its TableGen shape and name the
// C++ methods that encode, decode, parse and print its operands.
//
//===----------------------------------------------------------------------===//

//===----------------------------------------------------------------------===//
// Registers
//===----------------------------------------------------------------------===//

class BedrockReg<string name, bits<16> encoding> : Register<name> {
  let Namespace = "Bedrock";
  let HWEncoding = encoding;
}

class BedrockRegClass<list<ValueType> types, dag regs>
    : RegisterClass<"Bedrock", types, 64, regs>;

// A register pair, which a field selects by its pair index: its two registers
// are its first and second sub-registers.
class BedrockPairReg<string name, bits<16> encoding, list<Register> regs,
                     list<SubRegIndex> indices>
    : RegisterWithSubRegs<name, regs> {
  let Namespace = "Bedrock";
  let HWEncoding = encoding;
  let SubRegIndices = indices;
  let CoveredBySubRegs = 1;
}

//===----------------------------------------------------------------------===//
// Instructions
//===----------------------------------------------------------------------===//

// The generated subclass of each opcode header length adds Inst: the framing
// and the opcode bits of the opcode space, with the highest bit the first bit
// of byte 0. Its Size is the length of the opcode header, which the decoder
// tables group the instructions by, not the encoded length. The code emitter
// adds the EA descriptors, the payloads and the length field.
//
// TSFlags holds the payload order (manual, Encoding chapter, Payload Order):
// EAOperands is the MCInst operand index of each EA operand in declaration
// order, five bits each with 31 for none; Payloads is each other payload in
// declaration order, eight bits each: the MCInst operand index in bits 4-0
// with 31 for none, log2 of its bytes in bits 6-5 and whether it is signed in
// bit 7. HasLength is whether the opcode space has a length field.
// RepEligible and RepccEligible are whether the instruction can be a body of
// REP and of REPcc; BodyRequires is what a body of this instruction needs:
// 0 no body, 1 REP eligible, 2 REPcc eligible (Repeated Scalar Execution
// chapter, Repeat Eligibility).
class BedrockInst<dag outs, dag ins, string asm> : Instruction {
  let Namespace = "Bedrock";
  bits<20> EAOperands = 0xFFFFF;
  bits<32> Payloads = 0x1F1F1F1F;
  bit HasLength = 0;
  bit RepEligible = 0;
  bit RepccEligible = 0;
  bits<2> BodyRequires = 0;
  let TSFlags{19-0} = EAOperands;
  let TSFlags{51-20} = Payloads;
  let TSFlags{52} = HasLength;
  let TSFlags{53} = RepEligible;
  let TSFlags{54} = RepccEligible;
  let TSFlags{56-55} = BodyRequires;
  let OutOperandList = outs;
  let InOperandList = ins;
  let AsmString = asm;
  let DecoderNamespace = "Bedrock";
  let hasSideEffects = 1;
}

//===----------------------------------------------------------------------===//
// Operands
//===----------------------------------------------------------------------===//

// A register that a field of the opcode header selects.
class BedrockRegOperand<BedrockRegClass rc> : RegisterOperand<rc> {
  let DecoderMethod = "decodeRegister<Bedrock::" # !cast<string>(rc) #
                      "RegClassID>";
}

// A register that the form fixes; it has no bits.
class BedrockFixedRegOperand<BedrockRegClass rc, BedrockReg reg>
    : RegisterOperand<rc> {
  let DecoderMethod = "decodeFixedRegister<Bedrock::" # !cast<string>(reg) #
                      ">";
}

// A value that the form fixes; it has no bits.
class BedrockFixedImmAsmOperand<string name, int value> : AsmOperandClass {
  let Name = name;
  let PredicateMethod = "isFixedImmediate<" # value # ">";
  let RenderMethod = "addImmOperands";
}

class BedrockFixedImmOperand<string name, int value> : Operand<i64> {
  let ParserMatchClass = BedrockFixedImmAsmOperand<name, value>;
  let DecoderMethod = "decodeFixedImmediate<" # value # ">";
  let OperandNamespace = "Bedrock";
  let OperandType = "OPERAND_FIXED";
}

// An immediate of numBits bits in a field or a payload. Its value is the value
// at width bits, which the numBits bits give with zero or sign extension; a
// width of 0 is the integer that the bits give. allowed numbers the set of
// BedrockAllowedValues that the bits take, or is 0 when they take every value.
class BedrockImmAsmOperand<string name, int numBits, bit signed, int width,
                           int allowed>
    : AsmOperandClass {
  let Name = name;
  let PredicateMethod = "isImmediate<" # numBits # ", " # signed # ", " #
                        width # ", " # allowed # ">";
  let RenderMethod = "addImmOperands";
  let DiagnosticType = "Immediate";
}

class BedrockImmOperand<string name, int numBits, bit signed, int width,
                        bit payload, int allowed> : Operand<i64> {
  let ParserMatchClass =
      BedrockImmAsmOperand<name, numBits, signed, width, allowed>;
  let DecoderMethod = !if(payload, "decodePayloadImmediate", "decodeImmediate")
                      # "<" # numBits # ", " # signed # ", " # allowed # ">";
  let OperandNamespace = "Bedrock";
  let OperandType = !if(payload, "OPERAND_PAYLOAD", "OPERAND_IMMEDIATE");
}

// The body of a repeat: the instruction that follows, written as an
// instruction statement in parentheses. It has no bits; the code emitter
// writes it after the record and the disassembler reads it there.
def BedrockBodyAsmOperand : AsmOperandClass {
  let Name = "Body";
  let PredicateMethod = "isBody";
  let RenderMethod = "addBodyOperands";
}

class BedrockBodyOperand : Operand<i64> {
  let ParserMatchClass = BedrockBodyAsmOperand;
  let DecoderMethod = "decodeBody";
  let PrintMethod = "printBody";
  let OperandNamespace = "Bedrock";
  let OperandType = "OPERAND_BODY";
}

// A displacement from the address of the instruction to a target; the assembly
// operand is the target address. In a field it is the header byte at
// byteOffset; the code emitter writes a fixup for it.
class BedrockRelAsmOperand<string name> : AsmOperandClass {
  let Name = name;
  let PredicateMethod = "isRelative";
  let RenderMethod = "addImmOperands";
}

class BedrockRelOperand<string name, int numBits, bit payload, int byteOffset>
    : Operand<i64> {
  let ParserMatchClass = BedrockRelAsmOperand<name>;
  let OperandType = "OPERAND_PCREL";
  let EncoderMethod = "encodeRelative<" # byteOffset # ">";
  let DecoderMethod = !if(payload, "decodePayloadImmediate", "decodeImmediate")
                      # "<" # numBits # ", 1, 0>";
  let PrintMethod = "printRelative";
}

// An effective address: the compact selector in the opcode header, then the
// descriptor and the payload that it selects. kind names a row of
// BedrockEAOperandKindTable. The sub-operands are the BedrockEAEncodings row
// of the selector, the row of the descriptor or -1, the segment, base and
// index registers, and the displacement, address or immediate.
class BedrockEAAsmOperand<string kind> : AsmOperandClass {
  let Name = kind;
  let PredicateMethod = "isEA<Bedrock::" # kind # ">";
  let RenderMethod = "addEAOperands<Bedrock::" # kind # ">";
  let DiagnosticType = "EA";
}

class BedrockEAOperand<string kind> : Operand<i64> {
  let MIOperandInfo = (ops i64imm, i64imm, i64imm, i64imm, i64imm, i64imm);
  let ParserMatchClass = BedrockEAAsmOperand<kind>;
  let EncoderMethod = "encodeEA";
  let DecoderMethod = "decodeEA<Bedrock::" # kind # ">";
  let PrintMethod = "printEA<Bedrock::" # kind # ">";
  let OperandNamespace = "Bedrock";
  let OperandType = "OPERAND_EA";
}

//===----------------------------------------------------------------------===//
// Tables
//===----------------------------------------------------------------------===//

// The opcode spaces: the framingBits bits of the framing in the high bits of
// byte 0, the fixed ones of which are framingMask and framing; when hasClass,
// the class values classLo through classHi that the class field after the
// framing takes; and the length of the opcode header.
class BedrockOpcodeSpace<string name, bits<8> framingBits,
                         bits<8> framingMask, bits<8> framing, bit hasClass,
                         bits<8> classBits, bits<8> classLo, bits<8> classHi,
                         bits<8> headerBytes> {
  string Name = name;
  bits<8> FramingBits = framingBits;
  bits<8> FramingMask = framingMask;
  bits<8> Framing = framing;
  bit HasClass = hasClass;
  bits<8> ClassBits = classBits;
  bits<8> ClassLo = classLo;
  bits<8> ClassHi = classHi;
  bits<8> HeaderBytes = headerBytes;
}

def BedrockOpcodeSpaces : GenericTable {
  let FilterClass = "BedrockOpcodeSpace";
  let Fields = ["Name", "FramingBits", "FramingMask", "Framing", "HasClass",
                "ClassBits", "ClassLo", "ClassHi", "HeaderBytes"];
}

// The decoder table of the instructions whose opcode header has headerBytes
// bytes.
class BedrockDecoderTable<bits<8> headerBytes, code table> {
  bits<8> HeaderBytes = headerBytes;
  code Table = table;
}

def BedrockDecoderTables : GenericTable {
  let FilterClass = "BedrockDecoderTable";
  let Fields = ["HeaderBytes", "Table"];
  let PrimaryKey = ["HeaderBytes"];
  let PrimaryKeyName = "lookupDecoderTable";
}

// The length field of the extended framings: its lowest bit in byte 0, its
// width, the encoded length at field value 0, and the value it never has.
class BedrockLengthField<bits<8> lo, bits<8> numBits, bits<8> base,
                         bits<8> invalid> {
  bits<8> Lo = lo;
  bits<8> Bits = numBits;
  bits<8> Base = base;
  bits<8> Invalid = invalid;
}

def BedrockLengthFields : GenericTable {
  let FilterClass = "BedrockLengthField";
  let Fields = ["Lo", "Bits", "Base", "Invalid"];
}

// The values from start through end are in the set that set numbers: the
// field or payload bits that decode takes for an operand.
class BedrockAllowedValue<bits<16> set, bits<64> start, bits<64> end> {
  bits<16> Set = set;
  bits<64> Start = start;
  bits<64> End = end;
}

def BedrockAllowedValues : GenericTable {
  let FilterClass = "BedrockAllowedValue";
  let Fields = ["Set", "Start", "End"];
}

// A relation between two operands of an instruction (Restrictions). An
// overlap (sum 0): the registers of the operands at MCInst operand indices
// first and second do not overlap, or decode raises INVALID_OPERAND_RELATION.
// A sum (sum 1): the unsigned immediates at first and second add to less than
// limit, the bits of the operation size, or decode raises
// RESERVED_INSTRUCTION_ENCODING. An index counts each EA operand as its six
// sub-operands.
class BedrockOperandRelation<Instruction inst, bit sum, bits<8> first,
                             bits<8> second, bits<8> limit> {
  Instruction Inst = inst;
  bit Sum = sum;
  bits<8> First = first;
  bits<8> Second = second;
  bits<8> Limit = limit;
}

def BedrockOperandRelations : GenericTable {
  let FilterClass = "BedrockOperandRelation";
  let Fields = ["Inst", "Sum", "First", "Second", "Limit"];
  let PrimaryKey = ["Inst"];
  let PrimaryKeyName = "lookupOperandRelations";
  let PrimaryKeyReturnRange = true;
}

// What an EA encoding gives: a memory address, an immediate, a floating-point
// immediate, an escape to an extended descriptor, or an extended address.
class BedrockEAFormKind<int value> {
  int Value = value;
}

def BedrockEAFormKinds : GenericEnum {
  let FilterClass = "BedrockEAFormKind";
  let ValueField = "Value";
}

def EAMemory : BedrockEAFormKind<0>;
def EAImmediate : BedrockEAFormKind<1>;
def EAFloatImmediate : BedrockEAFormKind<2>;
def EAEscape : BedrockEAFormKind<3>;
def EAExtended : BedrockEAFormKind<4>;

// How an EA updates a register.
class BedrockEAUpdate<int value> {
  int Value = value;
}

def BedrockEAUpdates : GenericEnum {
  let FilterClass = "BedrockEAUpdate";
  let ValueField = "Value";
}

def EANoUpdate : BedrockEAUpdate<0>;
def EAPostIncrement : BedrockEAUpdate<1>;
def EAPreDecrement : BedrockEAUpdate<2>;

// One encoding of an EA form in a profile. A compact encoding matches the
// bits-bit selector; an extended form matches its bits-bit descriptor. A
// register field is its lowest bit, its width (0 when the encoding has none)
// and the register class whose encodings it holds.
class BedrockEAEncoding<string profile, string form, bits<8> formIndex,
                        BedrockEAFormKind kind, bits<8> numBits,
                        bits<16> mask, bits<16> value,
                        bits<8> descriptorBytes, bits<8> payloadBits,
                        bit payloadSigned, bits<8> segmentLo,
                        bits<8> segmentBits, code segmentClass,
                        bits<8> baseLo, bits<8> baseBits, code baseClass,
                        code fixedBase, BedrockEAUpdate baseUpdate,
                        bits<8> indexLo, bits<8> indexBits, code indexClass,
                        BedrockEAUpdate indexUpdate> {
  string Profile = profile;
  string Form = form;
  bits<8> FormIndex = formIndex;
  BedrockEAFormKind Kind = kind;
  bits<8> Bits = numBits;
  bits<16> Mask = mask;
  bits<16> Value = value;
  bits<8> DescriptorBytes = descriptorBytes;
  bits<8> PayloadBits = payloadBits;
  bit PayloadSigned = payloadSigned;
  bits<8> SegmentLo = segmentLo;
  bits<8> SegmentBits = segmentBits;
  code SegmentClass = segmentClass;
  bits<8> BaseLo = baseLo;
  bits<8> BaseBits = baseBits;
  code BaseClass = baseClass;
  code FixedBase = fixedBase;
  BedrockEAUpdate BaseUpdate = baseUpdate;
  bits<8> IndexLo = indexLo;
  bits<8> IndexBits = indexBits;
  code IndexClass = indexClass;
  BedrockEAUpdate IndexUpdate = indexUpdate;
}

def BedrockEAEncodings : GenericTable {
  let FilterClass = "BedrockEAEncoding";
  let Fields = ["Profile", "Form", "FormIndex", "Kind", "Bits", "Mask",
                "Value", "DescriptorBytes", "PayloadBits", "PayloadSigned",
                "SegmentLo", "SegmentBits", "SegmentClass", "BaseLo",
                "BaseBits", "BaseClass", "FixedBase", "BaseUpdate", "IndexLo",
                "IndexBits", "IndexClass", "IndexUpdate"];
  string TypeOf_Kind = "BedrockEAFormKinds";
  string TypeOf_BaseUpdate = "BedrockEAUpdates";
  string TypeOf_IndexUpdate = "BedrockEAUpdates";
}

// The EA operands of the instructions: the enum value of the kind, the
// profile, the forms of the profile that the operand takes (bit i for form
// index i), and the width in bits of the operand's value.
// width is the interpretation width in bits. A width that the implementation
// gives is 0, and scale names the register group whose width it is; a line
// writes that name as the scale of an index (U-282).
class BedrockEAOperandKind<bits<8> index, string profile, bits<64> forms,
                           bits<8> width, string scale> {
  bits<8> Index = index;
  string Profile = profile;
  bits<64> Forms = forms;
  bits<8> Width = width;
  string Scale = scale;
}

def BedrockEAOperandKinds : GenericEnum {
  let FilterClass = "BedrockEAOperandKind";
  let ValueField = "Index";
}

def BedrockEAOperandKindTable : GenericTable {
  let FilterClass = "BedrockEAOperandKind";
  let Fields = ["Index", "Profile", "Forms", "Width", "Scale"];
  let PrimaryKey = ["Index"];
  let PrimaryKeyName = "lookupEAOperandKind";
}
