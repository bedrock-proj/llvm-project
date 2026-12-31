//===-- BedrockOperands.td - Bedrock operands --------------*- tablegen -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// The operands that the instructions in BedrockGenInstrInfo.td name.
//
//===----------------------------------------------------------------------===//

//===----------------------------------------------------------------------===//
// Memory. The name ends in the scale of the index, the bytes of the access. VLEN
// gives VBYTES and PBYTES, the bytes of a vector and of a packed predicate.
//===----------------------------------------------------------------------===//

class EAAsmOperand<string scale, string value> : AsmOperandClass {
  let Name = "EA"#scale;
  let PredicateMethod = "isEA<"#value#">";
  let RenderMethod = "addEAOperands";
}

class EAOperand<string scale, string value = scale> : Operand<i64> {
  // The order of BedrockII::EAOperand. A register can be NoRegister.
  let MIOperandInfo = (ops SREG:$segment, EABase:$base, GPR64:$index,
                           i32imm:$update, i64imm:$disp);
  let OperandNamespace = "BedrockII";
  let OperandType = "OPERAND_EA_"#scale;
  let ParserMatchClass = EAAsmOperand<scale, value>;
  let PrintMethod = "printEA<"#value#">";
  let EncoderMethod = "getEAField";
  let DecoderMethod = "decodeEAField";
}

foreach Bytes = [1, 2, 4, 8, 16] in
  def mem_#Bytes : EAOperand<!cast<string>(Bytes)>;
def mem_VBYTES : EAOperand<"VBYTES", "BedrockII::VBYTES">;
// The bytes of a tuple of vectors.
foreach Count = [2, 3, 4] in
  def mem_#Count#VBYTES : EAOperand<"VBYTES"#Count, "BedrockII::VBYTES"#Count>;
def mem_PBYTES : EAOperand<"PBYTES", "BedrockII::PBYTES">;

//===----------------------------------------------------------------------===//
// Immediates.
//===----------------------------------------------------------------------===//

// A class whose operands are all in the classes Supers, which makes the matcher
// try it before them.
class ImmAsmOperand<string name, string predicate,
                    list<AsmOperandClass> supers = []> : AsmOperandClass {
  let Name = name;
  let PredicateMethod = predicate;
  let RenderMethod = "addImmOperands";
  let SuperClasses = supers;
}

// An immediate of a payload: Bytes wide in the payload, for an operation on
// Width bits.
class PayloadImm<int width, ImmAsmOperand asm> : Operand<i64> {
  let ParserMatchClass = asm;
  let PrintMethod = "printImm<"#width#">";
  let DecoderMethod = "decodePayload";
}

// The matcher tries the payloads from the shortest, and the signed one of a size
// first.
defvar OperationWidths = [8, 16, 32, 64];
// The matcher orders only classes that have the same root.
def AsmPayloadImm : ImmAsmOperand<"PayloadImm", "isImm">;
foreach Width = OperationWidths in
  def AsmImmI64W#Width :
      ImmAsmOperand<"ImmI64W"#Width, "isPayloadImm<64, "#Width#">",
                    [AsmPayloadImm]>;
foreach Bits = [32, 16, 8] in {
  def AsmUImmI#Bits :
      ImmAsmOperand<"UImmI"#Bits, "isPayloadUImm<"#Bits#">",
                    !foreach(Width, OperationWidths,
                             !cast<ImmAsmOperand>("AsmImmI"#!mul(Bits, 2)#"W"
                                                  #Width))>;
  foreach Width = OperationWidths in
    def AsmImmI#Bits#W#Width :
        ImmAsmOperand<"ImmI"#Bits#"W"#Width,
                      "isPayloadImm<"#Bits#", "#Width#">",
                      [!cast<ImmAsmOperand>("AsmUImmI"#Bits)]>;
}

foreach Width = OperationWidths in {
  foreach Bits = [8, 16, 32, 64] in
    def imm_i#Bits#_w#Width :
        PayloadImm<Width, !cast<ImmAsmOperand>("AsmImmI"#Bits#"W"#Width)>;
}

// The displacement of an element address, which writes its sign after the scale.
foreach Bits = [8, 16, 32, 64] in
  def elem_disp_i#Bits : Operand<i64> {
    let ParserMatchClass = !cast<ImmAsmOperand>("AsmImmI"#Bits#"W64");
    let OperandNamespace = "BedrockII";
    let OperandType = "OPERAND_ELEMENT_DISPLACEMENT";
    let PrintMethod = "printElementDisplacement";
    let DecoderMethod = "decodePayload";
  }

// An unsigned immediate of a payload.
foreach Bits = [8, 16, 32] in
  def uimm_i#Bits : Operand<i64> {
    let ParserMatchClass = !cast<ImmAsmOperand>("AsmUImmI"#Bits);
    let PrintMethod = "printUImm<"#Bits#">";
    let DecoderMethod = "decodePayload";
  }

// An unsigned immediate in the opcode. The matcher tries it before the classes
// Supers, whose payloads make the instruction longer.
// A floating-point immediate, which the MCInst holds as the bits of the payload.
// The payload has a format of the instruction or a narrower one.
class AsmFImm<int payload, string size, int width, list<AsmOperandClass> supers>
    : AsmOperandClass {
  let Name = "FImmI"#payload#!toupper(size);
  let PredicateMethod = "isFloatPayload<"#payload#", "#width#">";
  let RenderMethod = "addFloatPayloadOperands<"#payload#", "#width#">";
  let SuperClasses = supers;
}
def AsmFImmI64D : AsmFImm<64, "d", 64, []>;
def AsmFImmI32D : AsmFImm<32, "d", 64, [AsmFImmI64D]>;
def AsmFImmI16D : AsmFImm<16, "d", 64, [AsmFImmI32D]>;
def AsmFImmI32S : AsmFImm<32, "s", 32, []>;
def AsmFImmI16S : AsmFImm<16, "s", 32, [AsmFImmI32S]>;

class FImmOperand<string payload, string size, int width> : Operand<i64> {
  let ParserMatchClass = !cast<AsmOperandClass>("AsmFImm"#payload#size);
  let PrintMethod = "printFloatImm<"#width#">";
  let DecoderMethod = "decodePayload";
}
foreach Bits = [16, 32, 64] in
  def fimm_i#Bits#_d : FImmOperand<"I"#Bits, "D", 64>;
foreach Bits = [16, 32] in
  def fimm_i#Bits#_s : FImmOperand<"I"#Bits, "S", 32>;

class FieldImm<int width, int least, string suffix,
               list<AsmOperandClass> supers = []> : Operand<i64> {
  let ParserMatchClass =
      ImmAsmOperand<"UImm"#width#suffix, "isUImm<"#width#", "#least#">",
                    supers>;
  let PrintMethod = "printImm<64>";
  let DecoderMethod = "decodeUImm<"#least#">";
}

foreach Bits = [4, 6, 7] in
  def uimm#Bits : FieldImm<Bits, 0, "">;
def uimm8 : FieldImm<8, 0, "",
                     !foreach(Width, OperationWidths,
                              !cast<ImmAsmOperand>("AsmImmI8W"#Width))>;
def uimm8_nonzero : FieldImm<8, 1, "Nonzero", [AsmUImmI8]>;

// The page-table level of PTQUERY, 1 to 4.
def page_level : Operand<i64> {
  let ParserMatchClass = ImmAsmOperand<"PageLevel", "isPageLevel">;
  let PrintMethod = "printImm<64>";
  let DecoderMethod = "decodePageLevel";
}

def selector16 : Operand<i64> {
  let ParserMatchClass = ImmAsmOperand<"Selector16", "isUImm<16, 0>">;
  let PrintMethod = "printImm<64>";
  let DecoderMethod = "decodeUImm<0>";
}

//===----------------------------------------------------------------------===//
// Branch targets, relative to the first byte of the instruction.
//===----------------------------------------------------------------------===//

def AsmRelI32 : ImmAsmOperand<"RelI32", "isRel<32>">;
def AsmRelI16 : ImmAsmOperand<"RelI16", "isRel<16>", [AsmRelI32]>;
def AsmRelI8 : ImmAsmOperand<"RelI8", "isRel<8>", [AsmRelI16]>;
def AsmRelF19 : ImmAsmOperand<"RelF19", "isRelField<19>", [AsmRelI32]>;
def AsmRelF8 : ImmAsmOperand<"RelF8", "isRelField<8>", [AsmRelI16]>;

class RelOperand<ImmAsmOperand asm> : Operand<OtherVT> {
  let OperandType = "OPERAND_PCREL";
  let ParserMatchClass = asm;
  let PrintMethod = "printRel";
  let DecoderMethod = "decodePayload";
}

def rel_i8 : RelOperand<AsmRelI8>;
def rel_i16 : RelOperand<AsmRelI16>;
def rel_i32 : RelOperand<AsmRelI32>;
// The target is in the opcode.
def rel_f8 : RelOperand<AsmRelF8> {
  let DecoderMethod = "decodeRelField<8>";
}
def rel_f19 : RelOperand<AsmRelF19> {
  let DecoderMethod = "decodeRelField<19>";
}

//===----------------------------------------------------------------------===//
// Conditions, memory orders and register pairs.
//===----------------------------------------------------------------------===//

class CondAsmOperand<string mask> : AsmOperandClass {
  let Name = "Cond"#mask;
  let PredicateMethod = "isCond<0x"#mask#">";
  let RenderMethod = "addCondOperands";
}

// A condition whose number is in the 16-bit mask.
class CondOperand<string mask> : Operand<i32> {
  let ParserMatchClass = CondAsmOperand<mask>;
  let PrintMethod = "printCond";
  let DecoderMethod = "decodeCond<0x"#mask#">";
}

foreach Mask = ["ffff", "fffc", "fffd"] in
  def cc_#Mask : CondOperand<Mask>;

// EQ or NE, which one bit selects.
def cc_eq_ne : CondOperand<"000c"> {
  let DecoderMethod = "decodeEqualCond";
}

// A floating-point condition: a bit for each relation of two values.
def cc_float : CondOperand<"ffff"> {
  let PrintMethod = "printFloatCond";
}

def OrderAsmOperand : AsmOperandClass {
  let Name = "Order";
}

def order : Operand<i32> {
  let ParserMatchClass = OrderAsmOperand;
  let PrintMethod = "printOrder";
  let DecoderMethod = "decodeOrder";
}

def GPRPairAsmOperand : AsmOperandClass {
  let Name = "GPRPair";
}

// The registers of PAIRn are R(2n) and R(2n + 1).
def GPRPairOp : Operand<i64> {
  let ParserMatchClass = GPRPairAsmOperand;
  let PrintMethod = "printGPRPair";
  let DecoderMethod = "decodeUImm<0>";
}

def FPRPairAsmOperand : AsmOperandClass {
  let Name = "FPRPair";
}

// The registers of FPAIRn are F(2n) and F(2n + 1).
def FPRPairOp : Operand<i64> {
  let ParserMatchClass = FPRPairAsmOperand;
  let PrintMethod = "printFPRPair";
  let DecoderMethod = "decodeUImm<0>";
}

// The field of a tuple of vectors has the number of the tuple.
class VRTupleOperand<RegisterClass tuple, int step> : RegisterOperand<tuple> {
  let EncoderMethod = "getTupleField<"#step#">";
}
def VRPairOp : VRTupleOperand<VRPair, 2>;
def VRTrioOp : VRTupleOperand<VRTrio, 4>;
def VRQuadOp : VRTupleOperand<VRQuad, 4>;

def PRPairAsmOperand : AsmOperandClass {
  let Name = "PRPair";
}

// The registers of PPAIRn are P(2n) and P(2n + 1).
def PRPairOp : Operand<i64> {
  let ParserMatchClass = PRPairAsmOperand;
  let PrintMethod = "printPRPair";
  let DecoderMethod = "decodeUImm<0>";
}

// The instruction that a REPcc repeats. It is an MCInst, and it has an encoding of its
// own after the one of the REPcc.
def RepeatBodyAsmOperand : AsmOperandClass {
  let Name = "RepeatBody";
}

def repeat_body : Operand<untyped> {
  let ParserMatchClass = RepeatBodyAsmOperand;
  let PrintMethod = "printRepeatBody";
  let DecoderMethod = "decodePayload";
}
