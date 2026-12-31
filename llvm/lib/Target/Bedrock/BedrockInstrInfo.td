//===-- BedrockInstrInfo.td - Bedrock instructions ---------*- tablegen -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// BedrockGenInstrInfo.td defines the instructions. This file has what code
// generation adds: the nodes, the pseudo instructions and the patterns.
//
//===----------------------------------------------------------------------===//

include "BedrockInstrFormats.td"
include "BedrockOperands.td"
include "BedrockGenInstrInfo.td"

//===----------------------------------------------------------------------===//
// Nodes.
//===----------------------------------------------------------------------===//

def SDT_BedrockSymbol : SDTypeProfile<1, 1, [SDTCisVT<0, i64>,
                                             SDTCisSameAs<0, 1>]>;
def SDT_BedrockCompare : SDTypeProfile<0, 2, [SDTCisInt<0>,
                                              SDTCisSameAs<0, 1>]>;
def SDT_BedrockWithCarry : SDTypeProfile<1, 2, [SDTCisVT<0, i64>,
                                                SDTCisSameAs<0, 1>,
                                                SDTCisSameAs<0, 2>]>;

// The address of a symbol: its value, or its distance from PC.
def BedrockABS32 : SDNode<"BedrockISD::ABS32", SDT_BedrockSymbol>;
def BedrockABS64 : SDNode<"BedrockISD::ABS64", SDT_BedrockSymbol>;
def BedrockPCREL : SDNode<"BedrockISD::PCREL", SDT_BedrockSymbol>;
// SP plus a constant, inside a call sequence.
def BedrockSPOffset : SDNode<"BedrockISD::SP_OFFSET", SDT_BedrockSymbol>;

// The linear address of an offset in GS0, which is a symbol or a register.
def BedrockTLSOffset : SDNode<"BedrockISD::TLS_OFFSET", SDT_BedrockSymbol>;
def BedrockTLSAddress : SDNode<"BedrockISD::TLS_ADDRESS", SDT_BedrockSymbol>;
def BedrockTLSDescCall
    : SDNode<"BedrockISD::TLSDESC_CALL", SDTypeProfile<0, 1, [SDTCisVT<0, i64>]>,
             [SDNPHasChain, SDNPInGlue, SDNPOutGlue]>;

// Every use of FLAGS is glued to what sets it.
def BedrockCMP : SDNode<"BedrockISD::CMP", SDT_BedrockCompare, [SDNPOutGlue]>;
def SDT_BedrockFloatCompare : SDTypeProfile<0, 2, [SDTCisFP<0>,
                                                   SDTCisSameAs<0, 1>]>;
def BedrockPlainFQCMP
    : SDNode<"BedrockISD::FQCMP", SDT_BedrockFloatCompare, [SDNPOutGlue]>;
def BedrockStrictFQCMP
    : SDNode<"BedrockISD::STRICT_FQCMP", SDT_BedrockFloatCompare,
             [SDNPHasChain, SDNPOutGlue]>;
def BedrockFQCMP : PatFrags<(ops node:$lhs, node:$rhs),
                            [(BedrockStrictFQCMP node:$lhs, node:$rhs),
                             (BedrockPlainFQCMP node:$lhs, node:$rhs)]>;
// Only code that has access to the flags asks for a signaling comparison.
def BedrockFCMP
    : SDNode<"BedrockISD::STRICT_FCMP", SDT_BedrockFloatCompare,
             [SDNPHasChain, SDNPOutGlue]>;
def BedrockSETCC
    : SDNode<"BedrockISD::SETCC",
             SDTypeProfile<1, 1, [SDTCisInt<0>, SDTCisVT<1, i32>]>,
             [SDNPInGlue]>;
def BedrockSELECT
    : SDNode<"BedrockISD::SELECT",
             SDTypeProfile<1, 3, [SDTCisSameAs<0, 1>, SDTCisSameAs<0, 2>,
                                  SDTCisVT<3, i32>]>,
             [SDNPInGlue]>;
def BedrockBRCC
    : SDNode<"BedrockISD::BRCC",
             SDTypeProfile<0, 2, [SDTCisVT<0, OtherVT>, SDTCisVT<1, i32>]>,
             [SDNPHasChain, SDNPInGlue]>;
def BedrockADC : SDNode<"BedrockISD::ADC", SDT_BedrockWithCarry,
                        [SDNPInGlue, SDNPOutGlue]>;
def BedrockSBB : SDNode<"BedrockISD::SBB", SDT_BedrockWithCarry,
                        [SDNPInGlue, SDNPOutGlue]>;

// The low half of two registers, shifted right by a constant.
def BedrockEXTRACT
    : SDNode<"BedrockISD::EXTRACT",
             SDTypeProfile<1, 3, [SDTCisInt<0>, SDTCisSameAs<0, 1>,
                                  SDTCisSameAs<0, 2>, SDTCisVT<3, i64>]>>;

def SDT_BedrockCall : SDTypeProfile<0, -1, [SDTCisVT<0, i64>]>;
def BedrockCall : SDNode<"BedrockISD::CALL", SDT_BedrockCall,
                         [SDNPHasChain, SDNPOptInGlue, SDNPOutGlue,
                          SDNPVariadic]>;
def BedrockTailCall : SDNode<"BedrockISD::TAIL_CALL", SDT_BedrockCall,
                             [SDNPHasChain, SDNPOptInGlue, SDNPVariadic]>;
def BedrockRet : SDNode<"BedrockISD::RET", SDTNone,
                        [SDNPHasChain, SDNPOptInGlue, SDNPVariadic]>;

// REP of a move that steps its addresses. The operands are the count, the
// destination and the source or the value. The results are what is left in the
// registers of the count and of the addresses.
def BedrockREP_COPY
    : SDNode<"BedrockISD::REP_COPY",
             SDTypeProfile<3, 3, [SDTCisVT<0, i64>, SDTCisVT<1, i64>,
                                  SDTCisVT<2, i64>, SDTCisVT<3, i64>,
                                  SDTCisVT<4, i64>, SDTCisVT<5, i64>]>,
             [SDNPHasChain, SDNPMayLoad, SDNPMayStore]>;
def BedrockREP_FILL
    : SDNode<"BedrockISD::REP_FILL",
             SDTypeProfile<2, 3, [SDTCisVT<0, i64>, SDTCisVT<1, i64>,
                                  SDTCisVT<2, i64>, SDTCisVT<3, i64>,
                                  SDTCisVT<4, i32>]>,
             [SDNPHasChain, SDNPMayStore]>;

def parity : SDNode<"ISD::PARITY", SDTIntUnaryOp>;

def callseq_start
    : SDNode<"ISD::CALLSEQ_START",
             SDCallSeqStart<[SDTCisVT<0, i64>, SDTCisVT<1, i64>]>,
             [SDNPHasChain, SDNPOutGlue]>;
def callseq_end
    : SDNode<"ISD::CALLSEQ_END",
             SDCallSeqEnd<[SDTCisVT<0, i64>, SDTCisVT<1, i64>]>,
             [SDNPHasChain, SDNPOptInGlue, SDNPOutGlue]>;

//===----------------------------------------------------------------------===//
// Pseudo instructions.
//===----------------------------------------------------------------------===//

let Defs = [SP], Uses = [SP], hasSideEffects = 1 in {
def ADJCALLSTACKDOWN
    : BedrockPseudo<(outs), (ins i64imm:$amount, i64imm:$before),
                    [(callseq_start timm:$amount, timm:$before)]>;
def ADJCALLSTACKUP
    : BedrockPseudo<(outs), (ins i64imm:$amount, i64imm:$callee),
                    [(callseq_end timm:$amount, timm:$callee)]>;
}

// POPP of a pair by its number. It defines the two registers implicitly.
let mayLoad = 1, hasSideEffects = 0, Defs = [SP], Uses = [SP] in {
def RESTORE_PAIR : BedrockPseudo<(outs), (ins i64imm:$pair)>;
// FPOPP, in the same way.
def RESTORE_FPAIR : BedrockPseudo<(outs), (ins i64imm:$pair)>;
// PPOPP, in the same way.
def RESTORE_PPAIR : BedrockPseudo<(outs), (ins i64imm:$pair)>;
}

// No instruction accesses a whole vector register without a predicate, so these
// set the scratch predicate first.
let hasSideEffects = 0, Defs = [P7] in {
let mayStore = 1 in
def SPILL_VR : BedrockPseudo<(outs), (ins VR:$src, mem_VBYTES:$dst)>;
let mayLoad = 1 in
def RELOAD_VR : BedrockPseudo<(outs VR:$dst), (ins mem_VBYTES:$src)>;
// A tuple is interleaved in its slot.
foreach T = [["Pair", "2"], ["Trio", "3"], ["Quad", "4"]] in {
defvar Class = !cast<RegisterClass>("VR"#T[0]);
defvar Memory = !cast<EAOperand>("mem_"#T[1]#"VBYTES");
let mayStore = 1 in
def SPILL_VR#T[0] : BedrockPseudo<(outs), (ins Class:$src, Memory:$dst)>;
let mayLoad = 1 in
def RELOAD_VR#T[0] : BedrockPseudo<(outs Class:$dst), (ins Memory:$src)>;
}
}

// A jump to a function that returns to the caller of this one.
let isCall = 1, isReturn = 1, isTerminator = 1, isBarrier = 1, Uses = [SP] in {
def TAIL_rel : BedrockPseudo<(outs), (ins i64imm:$target)>;
def TAIL_reg : BedrockPseudo<(outs), (ins TailGPR64:$target)>;
}

// A call of the resolver of a TLS descriptor, which gives an offset in R0.
let isCall = 1, hasSideEffects = 1, Uses = [SP],
    Defs = [SP, R0, R1, R2, R3, R4, R5, R6, R7, FLAGS, F0, F1, F2, F3, F4, F5,
            F6, F7, FFLAGS, V0, V1, V2, V3, V4, V5, V6, V7, V8, V9, V10, V11,
            V12, V13, V14, V15, P0, P1, P2, P3, P4, P5, P6, P7] in
def TLSDESC_CALL : BedrockPseudo<(outs), (ins i64imm:$symbol),
                                 [(BedrockTLSDescCall tglobaltlsaddr:$symbol)]>;

// A repeated move of bytes.
let Constraints = "$count_out = $count, $dst_out = $dst", mayStore = 1 in {
let Constraints = "$count_out = $count, $dst_out = $dst, $src_out = $src",
    mayLoad = 1 in
def REP_COPY
    : BedrockPseudo<(outs GPR64:$count_out, GPR64:$dst_out, GPR64:$src_out),
                    (ins GPR64:$count, GPR64:$dst, GPR64:$src),
                    [(set i64:$count_out, i64:$dst_out, i64:$src_out,
                          (BedrockREP_COPY i64:$count, i64:$dst, i64:$src))]>;
def REP_FILL
    : BedrockPseudo<(outs GPR64:$count_out, GPR64:$dst_out),
                    (ins GPR64:$count, GPR64:$dst, GPR64:$value),
                    [(set i64:$count_out, i64:$dst_out,
                          (BedrockREP_FILL i64:$count, i64:$dst, i32:$value))]>;
let AddedComplexity = 10 in
def REP_CLEAR
    : BedrockPseudo<(outs GPR64:$count_out, GPR64:$dst_out),
                    (ins GPR64:$count, GPR64:$dst),
                    [(set i64:$count_out, i64:$dst_out,
                          (BedrockREP_FILL i64:$count, i64:$dst, (i32 0)))]>;
}

// A segment register by its selector.
let hasSideEffects = 1 in {
def RDSEG_selector
    : BedrockPseudo<(outs GPR64:$dst), (ins i32imm:$selector),
                    [(set i64:$dst, (int_bedrock_read_segment_register
                                        timm:$selector))]>;
let mayLoad = 1, mayStore = 1 in
def WRSEG_selector
    : BedrockPseudo<(outs), (ins i32imm:$selector, GPR64:$src),
                    [(int_bedrock_write_segment_register timm:$selector,
                                                         i64:$src)]>;
}

//===----------------------------------------------------------------------===//
// Leaves.
//===----------------------------------------------------------------------===//

// An EA, where the index counts accesses of the size.
foreach Bytes = [1, 2, 4, 8] in
  def addr_#Bytes : ComplexPattern<i64, 5, "selectEA<"#Bytes#">", [], [], 9>;

// The operand of an instruction for a constant of any type.
def payload : SDNodeXForm<imm, [{
  return CurDAG->getSignedTargetConstant(N->getSExtValue(), SDLoc(N), MVT::i64);
}]>;
class PayloadOf<int width> : SDNodeXForm<imm, [{
  return CurDAG->getSignedTargetConstant(
      SignExtend64<}]#width#[{>(N->getZExtValue()), SDLoc(N), MVT::i64);
}]>;
class UnsignedPayloadOf<int width> : SDNodeXForm<imm, [{
  return CurDAG->getTargetConstant(
      N->getZExtValue() & maskTrailingOnes<uint64_t>(}]#width#[{), SDLoc(N),
      MVT::i64);
}]>;
foreach Width = [8, 16, 32] in {
  def payload_#Width : PayloadOf<Width>;
  def unsigned_payload_#Width : UnsignedPayloadOf<Width>;
}
def unsigned_payload : UnsignedPayloadOf<64>;
def selector : SDNodeXForm<timm, [{
  return CurDAG->getTargetConstant(N->getZExtValue(), SDLoc(N), MVT::i64);
}]>;

// A constant whose low width bits are the sign extension of size bits.
class SImm<ValueType vt, int size, int width>
    : PatLeaf<(vt imm), [{
  return isInt<}]#size#[{>(SignExtend64<}]#width#[{>(N->getZExtValue()));
}]>;
// A constant whose low width bits are the zero extension of size bits.
class UImm<ValueType vt, int size, int width>
    : PatLeaf<(vt imm), [{
  return isUInt<}]#size#[{>(N->getZExtValue() &
                            maskTrailingOnes<uint64_t>(}]#width#[{));
}]>;

// The types that registers hold, and the instructions for them.
class IntType<ValueType vt, string letter, int width, ComplexPattern addr,
              list<int> imms> {
  ValueType VT = vt;
  string Letter = letter;
  int Width = width;
  ComplexPattern Addr = addr;
  // The sizes of the immediates that can hold a value.
  list<int> Imms = imms;
}
def TypeL : IntType<i32, "L", 32, addr_4, [8, 16, 32]>;
def TypeQ : IntType<i64, "Q", 64, addr_8, [8, 16, 32, 64]>;
defvar IntTypes = [TypeL, TypeQ];

// Prefer the smallest immediate.
class ImmPriority<int size> {
  int Value = !cond(!eq(size, 8): 4, !eq(size, 16): 3, !eq(size, 32): 2,
                    true: 1);
}

//===----------------------------------------------------------------------===//
// Constants and addresses.
//===----------------------------------------------------------------------===//

// The high half of a register that holds an i32 has any value.
foreach T = IntTypes in {
  foreach Bits = T.Imms in
    let AddedComplexity = !mul(ImmPriority<Bits>.Value, 2) in
    def : Pat<(SImm<T.VT, Bits, T.Width>:$imm),
              (!cast<Instruction>("MOV_simm_reg_I"#Bits) (payload $imm))>;
  // The shortest form of all holds an unsigned byte in the instruction itself.
  let AddedComplexity = 9 in
  def : Pat<(UImm<T.VT, 8, T.Width>:$imm),
            (MOV_imm8_reg (unsigned_payload $imm))>;
  foreach Bits = [16, 32] in
    let AddedComplexity = !sub(!mul(ImmPriority<Bits>.Value, 2), 1) in
    def : Pat<(UImm<T.VT, Bits, T.Width>:$imm),
              (!cast<Instruction>("MOV_uimm_reg_I"#Bits)
                  (unsigned_payload $imm))>;
}

let AddedComplexity = 10 in {
def : Pat<(i32 0), (CLR_reg_q)>;
def : Pat<(i64 0), (CLR_reg_q)>;
}

foreach Symbol = [tglobaladdr, texternalsym, tblockaddress, tconstpool,
                  tjumptable] in {
  def : Pat<(BedrockABS32 Symbol:$symbol), (MOV_simm_reg_I32 Symbol:$symbol)>;
  def : Pat<(BedrockABS64 Symbol:$symbol), (MOV_simm_reg_I64 Symbol:$symbol)>;
}

def : Pat<(BedrockTLSOffset tglobaltlsaddr:$symbol),
          (SEGLEA_ea_reg_Q GS0, (i64 zero_reg), (i64 zero_reg), (i32 0),
                           tglobaltlsaddr:$symbol)>;
def : Pat<(BedrockTLSAddress i64:$offset),
          (SEGLEA_ea_reg_Q GS0, GPR64:$offset, (i64 zero_reg), (i32 0),
                           (i64 0))>;

//===----------------------------------------------------------------------===//
// Conversions.
//===----------------------------------------------------------------------===//

def : Pat<(i32 (trunc i64:$src)), (COPY_TO_REGCLASS GPR64:$src, GPR64)>;
def : Pat<(i64 (anyext i32:$src)), (COPY_TO_REGCLASS GPR64:$src, GPR64)>;
def : Pat<(i64 (zext i32:$src)), (MOV_reg_reg_L GPR64:$src)>;
def : Pat<(i64 (sext i32:$src)), (EXTSQ_reg_reg_l GPR64:$src)>;

foreach VT = [i32, i64] in {
  def : Pat<(VT (sext_inreg VT:$src, i8)), (EXTSQ_reg_reg_B GPR64:$src)>;
  def : Pat<(VT (sext_inreg VT:$src, i16)), (EXTSQ_reg_reg_W GPR64:$src)>;
  let AddedComplexity = 10 in {
  def : Pat<(VT (and VT:$src, 0xff)), (MOV_reg_reg_bw_B GPR64:$src)>;
  def : Pat<(VT (and VT:$src, 0xffff)), (MOV_reg_reg_bw_W GPR64:$src)>;
  }
}
def : Pat<(sext_inreg i64:$src, i32), (EXTSQ_reg_reg_l GPR64:$src)>;
let AddedComplexity = 10 in
def : Pat<(and i64:$src, 0xffffffff), (MOV_reg_reg_L GPR64:$src)>;

//===----------------------------------------------------------------------===//
// Memory.
//===----------------------------------------------------------------------===//

class LoadPat<ValueType vt, PatFrags load, ComplexPattern addr,
              Instruction inst>
    : Pat<(vt (load addr:$ea)), (inst addr:$ea)>;

foreach VT = [i32, i64] in {
  def : LoadPat<VT, extloadi8, addr_1, MOV_ea_reg_B>;
  def : LoadPat<VT, zextloadi8, addr_1, MOV_ea_reg_B>;
  def : LoadPat<VT, sextloadi8, addr_1, EXTSQ_ea_reg_B>;
  def : LoadPat<VT, extloadi16, addr_2, MOV_ea_reg_W>;
  def : LoadPat<VT, zextloadi16, addr_2, MOV_ea_reg_W>;
  def : LoadPat<VT, sextloadi16, addr_2, EXTSQ_ea_reg_W>;
  def : LoadPat<VT, atomic_load_azext_8, addr_1, MOV_ea_reg_B>;
  def : LoadPat<VT, atomic_load_sext_8, addr_1, EXTSQ_ea_reg_B>;
  def : LoadPat<VT, atomic_load_azext_16, addr_2, MOV_ea_reg_W>;
  def : LoadPat<VT, atomic_load_sext_16, addr_2, EXTSQ_ea_reg_W>;
}
def : LoadPat<i32, load, addr_4, MOV_ea_reg_L>;
def : LoadPat<i64, load, addr_8, MOV_ea_reg_Q>;
def : LoadPat<i64, extloadi32, addr_4, MOV_ea_reg_L>;
def : LoadPat<i64, zextloadi32, addr_4, MOV_ea_reg_L>;
def : LoadPat<i64, sextloadi32, addr_4, EXTSQ_ea_reg_L>;
def : LoadPat<i32, atomic_load_nonext_32, addr_4, MOV_ea_reg_L>;
def : LoadPat<i64, atomic_load_azext_32, addr_4, MOV_ea_reg_L>;
def : LoadPat<i64, atomic_load_sext_32, addr_4, EXTSQ_ea_reg_L>;
def : LoadPat<i64, atomic_load_nonext_64, addr_8, MOV_ea_reg_Q>;

multiclass StorePats<ValueType vt, PatFrags store, ComplexPattern addr,
                     string letter, int width, list<int> imms> {
  def : Pat<(store vt:$src, addr:$ea),
            (!cast<Instruction>("MOV_reg_ea_"#letter) GPR64:$src, addr:$ea)>;
  // An immediate of 64 bits and an EA can be too long for one instruction.
  foreach Bits = imms in {
    let AddedComplexity = !sub(!mul(ImmPriority<Bits>.Value, 2), 1) in
    def : Pat<(store UImm<vt, Bits, width>:$src, addr:$ea),
              (!cast<Instruction>("MOV_uimm_ea_"#letter#"_I"#Bits)
                  (!cast<SDNodeXForm>("unsigned_payload"
                                      #!if(!eq(width, 64), "", "_"#width))
                      $src),
                  addr:$ea)>;
    let AddedComplexity = !mul(ImmPriority<Bits>.Value, 2) in
    def : Pat<(store SImm<vt, Bits, width>:$src, addr:$ea),
              (!cast<Instruction>("MOV_simm_ea_"#letter#"_I"#Bits)
                  (!cast<SDNodeXForm>("payload"#!if(!eq(width, 64), "",
                                                    "_"#width)) $src),
                  addr:$ea)>;
  }
  let AddedComplexity = 10 in
  def : Pat<(store (vt 0), addr:$ea),
            (!cast<Instruction>("CLR_ea_"#letter) addr:$ea)>;
}

foreach VT = [i32, i64] in {
  defm : StorePats<VT, truncstorei8, addr_1, "B", 8, [8]>;
  defm : StorePats<VT, truncstorei16, addr_2, "W", 16, [8, 16]>;
}
defm : StorePats<i32, store, addr_4, "L", 32, [8, 16, 32]>;
defm : StorePats<i64, truncstorei32, addr_4, "L", 32, [8, 16, 32]>;
defm : StorePats<i64, store, addr_8, "Q", 64, [8, 16, 32]>;

// MOVNT stores a register only.
def nontemporaltruncstorei8
    : PatFrag<(ops node:$value, node:$ptr), (truncstorei8 node:$value, node:$ptr),
              [{ return cast<StoreSDNode>(N)->isNonTemporal(); }]>;
def nontemporaltruncstorei16
    : PatFrag<(ops node:$value, node:$ptr),
              (truncstorei16 node:$value, node:$ptr),
              [{ return cast<StoreSDNode>(N)->isNonTemporal(); }]>;
def nontemporaltruncstorei32
    : PatFrag<(ops node:$value, node:$ptr),
              (truncstorei32 node:$value, node:$ptr),
              [{ return cast<StoreSDNode>(N)->isNonTemporal(); }]>;
let AddedComplexity = 100 in {
foreach VT = [i32, i64] in {
  def : Pat<(nontemporaltruncstorei8 VT:$value, addr_1:$ea),
            (MOVNT_reg_ea_B GPR64:$value, addr_1:$ea)>;
  def : Pat<(nontemporaltruncstorei16 VT:$value, addr_2:$ea),
            (MOVNT_reg_ea_W GPR64:$value, addr_2:$ea)>;
}
def : Pat<(nontemporaltruncstorei32 i64:$value, addr_4:$ea),
          (MOVNT_reg_ea_L GPR64:$value, addr_4:$ea)>;
def : Pat<(nontemporalstore i32:$value, addr_4:$ea),
          (MOVNT_reg_ea_L GPR64:$value, addr_4:$ea)>;
def : Pat<(nontemporalstore i64:$value, addr_8:$ea),
          (MOVNT_reg_ea_Q GPR64:$value, addr_8:$ea)>;
}

defm : StorePats<i32, atomic_store_8, addr_1, "B", 8, [8]>;
defm : StorePats<i32, atomic_store_16, addr_2, "W", 16, [8, 16]>;
defm : StorePats<i32, atomic_store_32, addr_4, "L", 32, [8, 16, 32]>;
defm : StorePats<i64, atomic_store_64, addr_8, "Q", 64, [8, 16, 32]>;

//===----------------------------------------------------------------------===//
// Arithmetic.
//===----------------------------------------------------------------------===//

// dst = dst op src, where src can also be an immediate or in memory.
multiclass BinaryRegPats<SDPatternOperator op, string name> {
  foreach T = IntTypes in
    def : Pat<(T.VT (op T.VT:$lhs, T.VT:$rhs)),
              (!cast<Instruction>(name#"_reg_reg_"#T.Letter)
                  GPR64:$rhs, GPR64:$lhs)>;
}
multiclass BinaryLoadPats<SDPatternOperator op, string name> {
  foreach T = IntTypes in
    def : Pat<(T.VT (op T.VT:$lhs, (T.VT (load T.Addr:$rhs)))),
              (!cast<Instruction>(name#"_ea_reg_"#T.Letter)
                  T.Addr:$rhs, GPR64:$lhs)>;
}
multiclass BinaryImmPats<SDPatternOperator op, string name> {
  foreach T = IntTypes in
    foreach Bits = T.Imms in
      let AddedComplexity = ImmPriority<Bits>.Value in
      def : Pat<(T.VT (op T.VT:$lhs, SImm<T.VT, Bits, T.Width>:$rhs)),
                (!cast<Instruction>(name#"_imm_reg_"#T.Letter#"_I"#Bits)
                    (payload $rhs), GPR64:$lhs)>;
}
multiclass BinaryPats<SDPatternOperator op, string name>
    : BinaryRegPats<op, name>, BinaryLoadPats<op, name>,
      BinaryImmPats<op, name>;

// LEA adds a constant. BedrockDAGToDAGISel selects it.
defm : BinaryRegPats<add, "ADD">;
defm : BinaryLoadPats<add, "ADD">;
defm : BinaryRegPats<sub, "SUB">;
defm : BinaryLoadPats<sub, "SUB">;
defm : BinaryPats<and, "AND">;
defm : BinaryPats<or, "OR">;
defm : BinaryPats<xor, "XOR">;
defm : BinaryPats<mul, "MUL">;
defm : BinaryPats<sdiv, "DIVS">;
defm : BinaryPats<udiv, "DIVU">;
defm : BinaryPats<srem, "MODS">;
defm : BinaryPats<urem, "MODU">;
defm : BinaryPats<smin, "MINS">;
defm : BinaryPats<umin, "MINU">;
defm : BinaryPats<smax, "MAXS">;
defm : BinaryPats<umax, "MAXU">;
defm : BinaryRegPats<clmul, "CLMUL">;

def : Pat<(mulhs i64:$lhs, i64:$rhs), (MULHS_reg_reg GPR64:$rhs, GPR64:$lhs)>;
def : Pat<(mulhu i64:$lhs, i64:$rhs), (MULHU_reg_reg GPR64:$rhs, GPR64:$lhs)>;
def : Pat<(clmulh i64:$lhs, i64:$rhs),
          (CLMULH_reg_reg GPR64:$rhs, GPR64:$lhs)>;

def : Pat<(BedrockADC i64:$lhs, i64:$rhs),
          (ADC_reg_reg_Q GPR64:$rhs, GPR64:$lhs)>;
def : Pat<(BedrockSBB i64:$lhs, i64:$rhs),
          (SBB_reg_reg_Q GPR64:$rhs, GPR64:$lhs)>;

foreach T = IntTypes in {
  def : Pat<(sdivrem T.VT:$lhs, T.VT:$rhs),
            (!cast<Instruction>("DIVMODS_regs_"#T.Letter)
                GPR64:$rhs, GPR64:$lhs)>;
  def : Pat<(udivrem T.VT:$lhs, T.VT:$rhs),
            (!cast<Instruction>("DIVMODU_regs_"#T.Letter)
                GPR64:$rhs, GPR64:$lhs)>;

  let AddedComplexity = 30 in {
  def : Pat<(T.VT (add T.VT:$src, 1)),
            (!cast<Instruction>("INC_reg_"#T.Letter) GPR64:$src)>;
  def : Pat<(T.VT (add T.VT:$src, -1)),
            (!cast<Instruction>("DEC_reg_"#T.Letter) GPR64:$src)>;
  }
  let AddedComplexity = 10 in {
  def : Pat<(T.VT (sub 0, T.VT:$src)),
            (!cast<Instruction>("NEG_reg_"#T.Letter) GPR64:$src)>;
  def : Pat<(T.VT (xor T.VT:$src, -1)),
            (!cast<Instruction>("NOT_reg_"#T.Letter) GPR64:$src)>;
  def : Pat<(T.VT (and T.VT:$lhs, (xor T.VT:$rhs, -1))),
            (!cast<Instruction>("BIC_reg_reg_"#T.Letter)
                GPR64:$rhs, GPR64:$lhs)>;
  }
}

multiclass UnaryPats<SDPatternOperator op, string name> {
  foreach T = IntTypes in
    def : Pat<(T.VT (op T.VT:$src)),
              (!cast<Instruction>(name#"_"#T.Letter) GPR64:$src)>;
}
defm : UnaryPats<abs, "ABS_reg">;
defm : UnaryPats<bswap, "REVBYTE_reg">;
defm : UnaryPats<bitreverse, "REVBIT_reg">;
defm : UnaryPats<ctlz, "CLZ_reg_reg">;
defm : UnaryPats<cttz, "CTZ_reg_reg">;
defm : UnaryPats<ctpop, "POPCNT_reg_reg">;
defm : UnaryPats<parity, "PARITY_reg_reg">;

foreach T = IntTypes in {
  def : Pat<(T.VT (ctlz (T.VT (load T.Addr:$src)))),
            (!cast<Instruction>("CLZ_ea_reg_"#T.Letter) T.Addr:$src)>;
  def : Pat<(T.VT (cttz (T.VT (load T.Addr:$src)))),
            (!cast<Instruction>("CTZ_ea_reg_"#T.Letter) T.Addr:$src)>;
  def : Pat<(T.VT (ctpop (T.VT (load T.Addr:$src)))),
            (!cast<Instruction>("POPCNT_ea_reg_"#T.Letter) T.Addr:$src)>;
}

//===----------------------------------------------------------------------===//
// Operations on a value in memory, and copies from memory to memory.
//===----------------------------------------------------------------------===//

// A load of the bits, where what is above them does not matter.
class LoadBits<ValueType memory>
    : PatFrag<(ops node:$ptr), (unindexedload node:$ptr)> {
  let IsLoad = 1;
  let MemoryVT = memory;
}
def load_bits_8 : LoadBits<i8>;
def load_bits_16 : LoadBits<i16>;
def load_bits_32 : LoadBits<i32>;
def load_bits_64 : LoadBits<i64>;

// The number num in the low width bits.
class LowBits<ValueType vt, int width, int num> : PatLeaf<(vt imm), [{
  return SignExtend64<}]#width#[{>(N->getZExtValue()) == }]#num#[{;
}]>;

// The values of type vt whose low width bits an instruction reads and writes.
multiclass MemoryPats<ValueType vt, PatFrags store, PatFrag load,
                      ComplexPattern addr, string letter, int width,
                      list<int> imms> {
  def : Pat<(store (vt (load addr:$src)), addr:$dst),
            (!cast<Instruction>("MOV_ea_ea_"#letter) addr:$src, addr:$dst)>;

  foreach op = [add, sub, and, or, xor] in {
    defvar Name = !toupper(!cast<string>(op));
    def : Pat<(store (vt (op (vt (load addr:$ea)), vt:$src)), addr:$ea),
              (!cast<Instruction>(Name#"_reg_ea_"#letter)
                  GPR64:$src, addr:$ea)>;
    foreach Bits = imms in
      let AddedComplexity = ImmPriority<Bits>.Value in
      def : Pat<(store (vt (op (vt (load addr:$ea)),
                               SImm<vt, Bits, width>:$imm)), addr:$ea),
                (!cast<Instruction>(Name#"_imm"#Bits#"_ea_"#letter)
                    (!cast<SDNodeXForm>("payload"#!if(!eq(width, 64), "",
                                                      "_"#width)) $imm),
                    addr:$ea)>;
  }

  let AddedComplexity = 30 in {
  def : Pat<(store (vt (add (vt (load addr:$ea)), LowBits<vt, width, 1>)),
                   addr:$ea),
            (!cast<Instruction>("INC_ea_"#letter) addr:$ea)>;
  def : Pat<(store (vt (add (vt (load addr:$ea)), LowBits<vt, width, -1>)),
                   addr:$ea),
            (!cast<Instruction>("DEC_ea_"#letter) addr:$ea)>;
  def : Pat<(store (vt (sub 0, (vt (load addr:$ea)))), addr:$ea),
            (!cast<Instruction>("NEG_ea_"#letter) addr:$ea)>;
  def : Pat<(store (vt (xor (vt (load addr:$ea)), LowBits<vt, width, -1>)),
                   addr:$ea),
            (!cast<Instruction>("NOT_ea_"#letter) addr:$ea)>;
  }
}

foreach VT = [i32, i64] in {
  defm : MemoryPats<VT, truncstorei8, load_bits_8, addr_1, "B", 8, [8]>;
  defm : MemoryPats<VT, truncstorei16, load_bits_16, addr_2, "W", 16, [8, 16]>;
}
defm : MemoryPats<i32, store, load_bits_32, addr_4, "L", 32, [8, 16, 32]>;
defm : MemoryPats<i64, truncstorei32, load_bits_32, addr_4, "L", 32,
                  [8, 16, 32]>;
defm : MemoryPats<i64, store, load_bits_64, addr_8, "Q", 64, [8, 16, 32]>;

//===----------------------------------------------------------------------===//
// Shifts.
//===----------------------------------------------------------------------===//

multiclass ShiftPats<SDPatternOperator op, string name> {
  foreach T = IntTypes in
    def : Pat<(T.VT (op T.VT:$src, i32:$amount)),
              (!cast<Instruction>(name#"_reg_reg_"#T.Letter)
                  GPR64:$amount, GPR64:$src)>;
}
defm : ShiftPats<shl, "SHL">;
defm : ShiftPats<srl, "SHR">;
defm : ShiftPats<sra, "SAR">;
defm : ShiftPats<rotl, "ROL">;
defm : ShiftPats<rotr, "ROR">;

foreach T = IntTypes in {
  defvar Amount = PatLeaf<(i32 imm), [{
    return N->getZExtValue() < }]#T.Width#[{;
  }]>;
  let AddedComplexity = 10 in {
  foreach S = [["shl", "SHL"], ["srl", "SHR"], ["sra", "SAR"], ["rotl", "ROL"],
               ["rotr", "ROR"]] in {
    defvar Op = !cast<SDNode>(S[0]);
    def : Pat<(T.VT (Op T.VT:$src, Amount:$amount)),
              (!cast<Instruction>(S[1]#"_imm_reg_"#T.Letter)
                  (payload $amount), GPR64:$src)>;
    def : Pat<(store (T.VT (Op (T.VT (load T.Addr:$ea)), Amount:$amount)),
                     T.Addr:$ea),
              (!cast<Instruction>(S[1]#"_imm_ea_"#T.Letter)
                  (payload $amount), T.Addr:$ea)>;
  }
  }
  let AddedComplexity = 20 in {
  def : Pat<(T.VT (shl T.VT:$src, (i32 1))),
            (!cast<Instruction>("ADD_reg_reg_"#T.Letter)
                GPR64:$src, GPR64:$src)>;
  }
  def : Pat<(T.VT (BedrockEXTRACT T.VT:$high, T.VT:$low, timm:$count)),
            (!cast<Instruction>("EXTRACT_regs_"#T.Letter)
                GPR64:$high, GPR64:$low, timm:$count)>;
}

//===----------------------------------------------------------------------===//
// Comparisons.
//===----------------------------------------------------------------------===//

// Two extended values compare as the narrow values do, for a condition that is
// signed as the extension is, or that only asks if they are equal.
def BedrockCMPUnsigned
    : PatFrag<(ops node:$lhs, node:$rhs), (BedrockCMP node:$lhs, node:$rhs),
              [{ return isUsedForCondition(N, /*IsSigned=*/false); }]>;
def BedrockCMPSigned
    : PatFrag<(ops node:$lhs, node:$rhs), (BedrockCMP node:$lhs, node:$rhs),
              [{ return isUsedForCondition(N, /*IsSigned=*/true); }]>;

// A constant that is the zero extension of width bits, and those bits are the
// sign extension of size bits.
class ZExtImm<ValueType vt, int size, int width> : PatLeaf<(vt imm), [{
  return isUInt<}]#width#[{>(N->getZExtValue()) &&
         isInt<}]#size#[{>(SignExtend64<}]#width#[{>(N->getZExtValue()));
}]>;

multiclass NarrowComparePats<ValueType vt, int vtwidth, PatFrags zextload,
                             PatFrags sextload, ComplexPattern addr,
                             string letter, int width, list<int> imms> {
  def : Pat<(BedrockCMPUnsigned (vt (zextload addr:$lhs)),
                                (vt (zextload addr:$rhs))),
            (!cast<Instruction>("CMP_ea_ea_"#letter) addr:$rhs, addr:$lhs)>;
  def : Pat<(BedrockCMPSigned (vt (sextload addr:$lhs)),
                              (vt (sextload addr:$rhs))),
            (!cast<Instruction>("CMP_ea_ea_"#letter) addr:$rhs, addr:$lhs)>;
  foreach Bits = imms in
    let AddedComplexity = !add(10, ImmPriority<Bits>.Value) in {
    def : Pat<(BedrockCMPUnsigned (vt (zextload addr:$lhs)),
                                  ZExtImm<vt, Bits, width>:$rhs),
              (!cast<Instruction>("CMP_imm_ea_"#letter#"_I"#Bits)
                  (!cast<SDNodeXForm>("payload_"#width) $rhs), addr:$lhs)>;
    def : Pat<(BedrockCMPUnsigned (vt (and (vt (zextload addr:$lhs)),
                                           ZExtImm<vt, Bits, width>:$rhs)),
                                  (vt 0)),
              (!cast<Instruction>("TEST_imm_ea_"#letter#"_I"#Bits)
                  (!cast<SDNodeXForm>("payload_"#width) $rhs), addr:$lhs)>;
    def : Pat<(BedrockCMPSigned (vt (sextload addr:$lhs)),
                                SImm<vt, Bits, vtwidth>:$rhs),
              (!cast<Instruction>("CMP_imm_ea_"#letter#"_I"#Bits)
                  (payload $rhs), addr:$lhs)>;
    }
}

// A condition and its opposite differ in the lowest bit.
def opposite_condition : SDNodeXForm<timm, [{
  return CurDAG->getTargetConstant(N->getZExtValue() ^ 1, SDLoc(N),
                                   N->getValueType(0));
}]>;

foreach T = IntTypes in {
  def : Pat<(BedrockCMP T.VT:$lhs, T.VT:$rhs),
            (!cast<Instruction>("CMP_reg_reg_"#T.Letter)
                GPR64:$rhs, GPR64:$lhs)>;
  def : Pat<(BedrockCMP T.VT:$lhs, (T.VT (load T.Addr:$rhs))),
            (!cast<Instruction>("CMP_ea_reg_"#T.Letter)
                T.Addr:$rhs, GPR64:$lhs)>;
  foreach Bits = T.Imms in
    let AddedComplexity = ImmPriority<Bits>.Value in
    def : Pat<(BedrockCMP T.VT:$lhs, SImm<T.VT, Bits, T.Width>:$rhs),
              (!cast<Instruction>("CMP_imm_reg_"#T.Letter#"_I"#Bits)
                  (payload $rhs), GPR64:$lhs)>;
  // TEST clears C and V, as a comparison with zero does.
  let AddedComplexity = 10 in {
  def : Pat<(BedrockCMP T.VT:$src, (T.VT 0)),
            (!cast<Instruction>("TEST_reg_reg_"#T.Letter)
                GPR64:$src, GPR64:$src)>;
  def : Pat<(BedrockCMP (T.VT (and T.VT:$lhs, T.VT:$rhs)), (T.VT 0)),
            (!cast<Instruction>("TEST_reg_reg_"#T.Letter)
                GPR64:$rhs, GPR64:$lhs)>;
  foreach Bits = T.Imms in
    let AddedComplexity = !add(10, ImmPriority<Bits>.Value) in
    def : Pat<(BedrockCMP (T.VT (and T.VT:$lhs,
                                     SImm<T.VT, Bits, T.Width>:$rhs)),
                          (T.VT 0)),
              (!cast<Instruction>("TEST_imm_reg_"#T.Letter#"_I"#Bits)
                  (payload $rhs), GPR64:$lhs)>;
  }

  // The left side in memory, or both.
  def : Pat<(BedrockCMP (T.VT (load T.Addr:$lhs)), T.VT:$rhs),
            (!cast<Instruction>("CMP_reg_ea_"#T.Letter)
                GPR64:$rhs, T.Addr:$lhs)>;
  def : Pat<(BedrockCMP (T.VT (load T.Addr:$lhs)), (T.VT (load T.Addr:$rhs))),
            (!cast<Instruction>("CMP_ea_ea_"#T.Letter)
                T.Addr:$rhs, T.Addr:$lhs)>;
  def : Pat<(BedrockCMP (T.VT (and T.VT:$lhs, (T.VT (load T.Addr:$rhs)))),
                        (T.VT 0)),
            (!cast<Instruction>("TEST_ea_reg_"#T.Letter)
                T.Addr:$rhs, GPR64:$lhs)>;
  foreach Bits = [8, 16, 32] in
    let AddedComplexity = ImmPriority<Bits>.Value in
    def : Pat<(BedrockCMP (T.VT (load T.Addr:$lhs)),
                          SImm<T.VT, Bits, T.Width>:$rhs),
              (!cast<Instruction>("CMP_imm_ea_"#T.Letter#"_I"#Bits)
                  (payload $rhs), T.Addr:$lhs)>;

  foreach Bits = [8, 16, 32] in
    let AddedComplexity = !add(10, ImmPriority<Bits>.Value) in
    def : Pat<(BedrockCMP (T.VT (and (T.VT (load T.Addr:$lhs)),
                                     SImm<T.VT, Bits, T.Width>:$rhs)),
                          (T.VT 0)),
              (!cast<Instruction>("TEST_imm_ea_"#T.Letter#"_I"#Bits)
                  (payload $rhs), T.Addr:$lhs)>;

  defm : NarrowComparePats<T.VT, T.Width, zextloadi8, sextloadi8, addr_1, "B",
                           8, [8]>;
  defm : NarrowComparePats<T.VT, T.Width, zextloadi16, sextloadi16, addr_2,
                           "W", 16, [8, 16]>;

  def : Pat<(T.VT (BedrockSETCC timm:$cc)), (SETcc_reg timm:$cc)>;
  def : Pat<(T.VT (BedrockSELECT T.VT:$true, T.VT:$false, timm:$cc)),
            (MOVcc_reg_reg_Q timm:$cc, GPR64:$true, GPR64:$false)>;
  foreach Bits = [8, 16, 32] in {
    defvar Priority = !mul(ImmPriority<Bits>.Value, 2);
    let AddedComplexity = Priority in {
    def : Pat<(T.VT (BedrockSELECT SImm<T.VT, Bits, T.Width>:$true, T.VT:$false,
                                   timm:$cc)),
              (!cast<Instruction>("MOVcc_simm_reg_I"#Bits)
                  timm:$cc, (payload $true), GPR64:$false)>;
    def : Pat<(T.VT (BedrockSELECT T.VT:$true, SImm<T.VT, Bits, T.Width>:$false,
                                   timm:$cc)),
              (!cast<Instruction>("MOVcc_simm_reg_I"#Bits)
                  (opposite_condition $cc), (payload $false), GPR64:$true)>;
    }
    let AddedComplexity = !sub(Priority, 1) in {
    def : Pat<(T.VT (BedrockSELECT UImm<T.VT, Bits, T.Width>:$true, T.VT:$false,
                                   timm:$cc)),
              (!cast<Instruction>("MOVcc_uimm_reg_I"#Bits)
                  timm:$cc, (unsigned_payload $true), GPR64:$false)>;
    def : Pat<(T.VT (BedrockSELECT T.VT:$true, UImm<T.VT, Bits, T.Width>:$false,
                                   timm:$cc)),
              (!cast<Instruction>("MOVcc_uimm_reg_I"#Bits)
                  (opposite_condition $cc), (unsigned_payload $false),
                  GPR64:$true)>;
    }
  }
}

//===----------------------------------------------------------------------===//
// Floating point.
//===----------------------------------------------------------------------===//

// A constant that a payload of so many bits gives to an operation of the type.
class FImm<ValueType vt, int size> : PatLeaf<(vt fpimm), [{
  APInt Value = N->getValueAPF().bitcastToAPInt();
  return BedrockMC::narrowFloat(Value.getZExtValue(), Value.getBitWidth(),
                                }]#size#[{).has_value();
}]>;
class FloatPayloadOf<int size> : SDNodeXForm<fpimm, [{
  APInt Value = N->getValueAPF().bitcastToAPInt();
  return CurDAG->getSignedTargetConstant(
      SignExtend64<}]#size#[{>(*BedrockMC::narrowFloat(
          Value.getZExtValue(), Value.getBitWidth(), }]#size#[{)),
      SDLoc(N), MVT::i64);
}]>;
foreach Bits = [16, 32, 64] in
  def float_payload_#Bits : FloatPayloadOf<Bits>;

def fpimm_pos_zero : PatLeaf<(fpimm), [{ return N->getValueAPF().isPosZero(); }]>;
def fpimm_any_zero : PatLeaf<(fpimm), [{ return N->isZero(); }]>;

class FloatType<ValueType vt, ValueType bitsVT, string letter,
                ComplexPattern addr, list<int> imms> {
  ValueType VT = vt;
  // The integer type of its bits.
  ValueType BitsVT = bitsVT;
  // The size in the name of an instruction, and in the name of a form.
  string Letter = letter;
  string Lower = !tolower(letter);
  ComplexPattern Addr = addr;
  list<int> Imms = imms;
}
def TypeS : FloatType<f32, i32, "S", addr_4, [16, 32]>;
def TypeD : FloatType<f64, i64, "D", addr_8, [16, 32, 64]>;
defvar FloatTypes = [TypeS, TypeD];

// dst = dst op src, where src can also be an immediate, in memory or in a
// general register.
multiclass FloatBinaryPats<SDPatternOperator op, string name> {
  foreach T = FloatTypes in {
    def : Pat<(T.VT (op T.VT:$lhs, T.VT:$rhs)),
              (!cast<Instruction>(name#"_reg_reg_"#T.Letter)
                  FPR64:$rhs, FPR64:$lhs)>;
    def : Pat<(T.VT (op T.VT:$lhs, (T.VT (load T.Addr:$rhs)))),
              (!cast<Instruction>(name#"_ea_reg_"#T.Letter)
                  T.Addr:$rhs, FPR64:$lhs)>;
    def : Pat<(T.VT (op T.VT:$lhs, (T.VT (bitconvert T.BitsVT:$rhs)))),
              (!cast<Instruction>(name#"_general_reg_"#T.Letter)
                  GPR64:$rhs, FPR64:$lhs)>;
    foreach Bits = T.Imms in
      let AddedComplexity = ImmPriority<Bits>.Value in
      def : Pat<(T.VT (op T.VT:$lhs, FImm<T.VT, Bits>:$rhs)),
                (!cast<Instruction>(name#"_"#T.Lower#"_imm_reg_I"#Bits)
                    (!cast<SDNodeXForm>("float_payload_"#Bits) $rhs),
                    FPR64:$lhs)>;
  }
}
defm : FloatBinaryPats<any_fadd, "FADD">;
defm : FloatBinaryPats<any_fsub, "FSUB">;
defm : FloatBinaryPats<any_fmul, "FMUL">;
defm : FloatBinaryPats<any_fdiv, "FDIV">;
defm : FloatBinaryPats<any_frem, "FMOD">;
// If one operand is a NaN, the result is the other one.
defm : FloatBinaryPats<any_fminnum, "FMIN">;
defm : FloatBinaryPats<any_fmaxnum, "FMAX">;
defm : FloatBinaryPats<fminimumnum, "FMIN">;
defm : FloatBinaryPats<fmaximumnum, "FMAX">;

multiclass FloatUnaryPats<SDPatternOperator op, string name> {
  foreach T = FloatTypes in {
    def : Pat<(T.VT (op T.VT:$src)),
              (!cast<Instruction>(name#"_reg_reg_"#T.Letter) FPR64:$src)>;
    def : Pat<(T.VT (op (T.VT (load T.Addr:$src)))),
              (!cast<Instruction>(name#"_ea_reg_"#T.Letter) T.Addr:$src)>;
    def : Pat<(T.VT (op (T.VT (bitconvert T.BitsVT:$src)))),
              (!cast<Instruction>(name#"_general_reg_"#T.Letter)
                  GPR64:$src)>;
    def : Pat<(store (T.VT (op T.VT:$src)), T.Addr:$dst),
              (!cast<Instruction>(name#"_reg_ea_"#T.Letter)
                  FPR64:$src, T.Addr:$dst)>;
  }
}
defm : FloatUnaryPats<fneg, "FNEG">;
defm : FloatUnaryPats<fabs, "FABS">;
defm : FloatUnaryPats<any_fsqrt, "FSQRT">;
defm : FloatUnaryPats<any_ffloor, "FFLOOR">;
defm : FloatUnaryPats<any_fceil, "FCEIL">;
defm : FloatUnaryPats<any_ftrunc, "FTRUNC">;
defm : FloatUnaryPats<any_froundeven, "FROUND">;
defm : FloatUnaryPats<any_frint, "FINT">;

// The product is exact. One of its factors can be an immediate, in memory or in
// a general register.
multiclass FloatFusedPats<PatFrag op, string name> {
  foreach T = FloatTypes in {
    def : Pat<(T.VT (op T.VT:$lhs, T.VT:$rhs, T.VT:$sum)),
              (!cast<Instruction>(name#"_regs_"#T.Letter)
                  FPR64:$lhs, FPR64:$rhs, FPR64:$sum)>;
    def : Pat<(T.VT (op T.VT:$lhs, (T.VT (load T.Addr:$rhs)), T.VT:$sum)),
              (!cast<Instruction>(name#"_reg_ea_reg_"#T.Letter)
                  FPR64:$lhs, T.Addr:$rhs, FPR64:$sum)>;
    def : Pat<(T.VT (op T.VT:$lhs, (T.VT (bitconvert T.BitsVT:$rhs)),
                        T.VT:$sum)),
              (!cast<Instruction>(name#"_reg_general_reg_"#T.Letter)
                  FPR64:$lhs, GPR64:$rhs, FPR64:$sum)>;
    foreach Bits = T.Imms in
      let AddedComplexity = ImmPriority<Bits>.Value in
      def : Pat<(T.VT (op T.VT:$lhs, FImm<T.VT, Bits>:$rhs, T.VT:$sum)),
                (!cast<Instruction>(name#"_"#T.Lower#"_reg_imm_reg_I"#Bits)
                    FPR64:$lhs,
                    (!cast<SDNodeXForm>("float_payload_"#Bits) $rhs),
                    FPR64:$sum)>;
  }
}
def fmadd : PatFrag<(ops node:$lhs, node:$rhs, node:$sum),
                    (any_fma node:$lhs, node:$rhs, node:$sum)>;
def fmsub : PatFrag<(ops node:$lhs, node:$rhs, node:$sum),
                    (any_fma node:$lhs, node:$rhs, (fneg node:$sum))>;
def fnmadd : PatFrag<(ops node:$lhs, node:$rhs, node:$sum),
                     (any_fma (fneg node:$lhs), node:$rhs, (fneg node:$sum))>;
def fnmsub : PatFrag<(ops node:$lhs, node:$rhs, node:$sum),
                     (any_fma (fneg node:$lhs), node:$rhs, node:$sum)>;
defm : FloatFusedPats<fmadd, "FMADD">;
defm : FloatFusedPats<fmsub, "FMSUB">;
defm : FloatFusedPats<fnmadd, "FNMADD">;
defm : FloatFusedPats<fnmsub, "FNMSUB">;

foreach T = FloatTypes in {
  def : Pat<(T.VT (load T.Addr:$ea)),
            (!cast<Instruction>("FMOV_ea_reg_"#T.Letter) T.Addr:$ea)>;
  def : Pat<(store T.VT:$src, T.Addr:$ea),
            (!cast<Instruction>("FMOV_reg_ea_"#T.Letter)
                FPR64:$src, T.Addr:$ea)>;
  // The bits of a value move between the registers unchanged.
  def : Pat<(T.VT (bitconvert T.BitsVT:$src)),
            (!cast<Instruction>("FMOV_general_reg_"#T.Letter) GPR64:$src)>;
  def : Pat<(T.BitsVT (bitconvert T.VT:$src)),
            (!cast<Instruction>("FMOV_reg_general_"#T.Letter) FPR64:$src)>;
  let AddedComplexity = 10 in
  def : Pat<(T.VT fpimm_pos_zero), (FCLR_reg)>;
  def : Pat<(T.VT (fcopysign T.VT:$magnitude, T.VT:$sign)),
            (!cast<Instruction>("FCOPYSIGN_regs_"#T.Letter)
                FPR64:$sign, FPR64:$magnitude)>;

  foreach Compare = ["FCMP", "FQCMP"] in {
  defvar Node = !cast<SDPatternOperator>("Bedrock"#Compare);
  def : Pat<(Node T.VT:$lhs, T.VT:$rhs),
            (!cast<Instruction>(Compare#"_reg_reg_"#T.Letter)
                FPR64:$lhs, FPR64:$rhs)>;
  def : Pat<(Node T.VT:$lhs, (T.VT (load T.Addr:$rhs))),
            (!cast<Instruction>(Compare#"_ea_reg_"#T.Letter)
                FPR64:$lhs, T.Addr:$rhs)>;
  def : Pat<(Node T.VT:$lhs, (T.VT (bitconvert T.BitsVT:$rhs))),
            (!cast<Instruction>(Compare#"_general_reg_"#T.Letter)
                FPR64:$lhs, GPR64:$rhs)>;
  }
  // FTEST is a quiet comparison with zero, whose sign does not matter.
  let AddedComplexity = 10 in {
  def : Pat<(BedrockFQCMP T.VT:$src, (T.VT fpimm_any_zero)),
            (!cast<Instruction>("FTEST_reg_"#T.Letter) FPR64:$src)>;
  def : Pat<(BedrockFQCMP (T.VT (load T.Addr:$src)), (T.VT fpimm_any_zero)),
            (!cast<Instruction>("FTEST_ea_"#T.Letter) T.Addr:$src)>;
  def : Pat<(BedrockFQCMP (T.VT (bitconvert T.BitsVT:$src)),
                          (T.VT fpimm_any_zero)),
            (!cast<Instruction>("FTEST_general_"#T.Letter) GPR64:$src)>;
  }

  def : Pat<(T.VT (BedrockSELECT T.VT:$true, T.VT:$false, timm:$cc)),
            (FMOVcc_reg_reg timm:$cc, FPR64:$true, FPR64:$false)>;
  defvar SelectBits = !cast<Instruction>("FMOVcc_general_reg_"#T.Letter);
  def : Pat<(T.VT (BedrockSELECT (T.VT (bitconvert T.BitsVT:$true)),
                                 T.VT:$false, timm:$cc)),
            (SelectBits timm:$cc, GPR64:$true, FPR64:$false)>;
  def : Pat<(T.VT (BedrockSELECT T.VT:$true,
                                 (T.VT (bitconvert T.BitsVT:$false)),
                                 timm:$cc)),
            (SelectBits (opposite_condition $cc), GPR64:$false,
                        FPR64:$true)>;

  foreach Bits = T.Imms in {
    defvar Payload = !cast<SDNodeXForm>("float_payload_"#Bits);
    let AddedComplexity = ImmPriority<Bits>.Value in {
    def : Pat<(T.VT FImm<T.VT, Bits>:$imm),
              (!cast<Instruction>("FMOV_"#T.Lower#"_imm_reg_I"#Bits)
                  (Payload $imm))>;
    foreach Compare = ["FCMP", "FQCMP"] in
    def : Pat<(!cast<SDPatternOperator>("Bedrock"#Compare)
                   T.VT:$lhs, FImm<T.VT, Bits>:$rhs),
              (!cast<Instruction>(Compare#"_"#T.Lower#"_imm_reg_I"#Bits)
                  FPR64:$lhs, (Payload $rhs))>;
    defvar Select = !cast<Instruction>("FMOVcc_"#T.Lower#"_imm_reg_I"#Bits);
    def : Pat<(T.VT (BedrockSELECT FImm<T.VT, Bits>:$true, T.VT:$false,
                                   timm:$cc)),
              (Select timm:$cc, (Payload $true), FPR64:$false)>;
    def : Pat<(T.VT (BedrockSELECT T.VT:$true, FImm<T.VT, Bits>:$false,
                                   timm:$cc)),
              (Select (opposite_condition $cc), (Payload $false),
                      FPR64:$true)>;
    }
  }

  // A conversion to an integer rounds toward zero and saturates. NaN gives 0.
  foreach I = IntTypes in {
    defvar Signed =
        !cast<Instruction>("FCVT"#I.Letter#"_"#T.Lower#"_reg_reg");
    defvar Unsigned =
        !cast<Instruction>("FCVTU"#I.Letter#"_"#T.Lower#"_reg_reg");
    def : Pat<(I.VT (any_fp_to_sint T.VT:$src)), (Signed FPR64:$src)>;
    def : Pat<(I.VT (any_fp_to_uint T.VT:$src)), (Unsigned FPR64:$src)>;
    def : Pat<(I.VT (fp_to_sint_sat T.VT:$src, I.VT)), (Signed FPR64:$src)>;
    def : Pat<(I.VT (fp_to_uint_sat T.VT:$src, I.VT)), (Unsigned FPR64:$src)>;

    def : Pat<(T.VT (any_sint_to_fp I.VT:$src)),
              (!cast<Instruction>("FCVT"#T.Letter#"_int_reg_reg_"#I.Letter)
                  GPR64:$src)>;
    def : Pat<(T.VT (any_uint_to_fp I.VT:$src)),
              (!cast<Instruction>("FCVTU"#T.Letter#"_reg_reg_"#I.Letter)
                  GPR64:$src)>;
    def : Pat<(T.VT (any_sint_to_fp (I.VT (load I.Addr:$src)))),
              (!cast<Instruction>("FCVT"#T.Letter#"_int_ea_reg_"#I.Letter)
                  I.Addr:$src)>;
    def : Pat<(T.VT (any_uint_to_fp (I.VT (load I.Addr:$src)))),
              (!cast<Instruction>("FCVTU"#T.Letter#"_ea_reg_"#I.Letter)
                  I.Addr:$src)>;
    foreach Bytes = [1, 2] in {
      defvar Narrow = !if(!eq(Bytes, 1), "B", "W");
      defvar Bits = !mul(Bytes, 8);
      defvar Addr = !cast<ComplexPattern>("addr_"#Bytes);
      def : Pat<(T.VT (any_sint_to_fp
                          (I.VT (!cast<PatFrag>("sextloadi"#Bits)
                                    Addr:$src)))),
                (!cast<Instruction>("FCVT"#T.Letter#"_int_ea_reg_"#Narrow)
                    Addr:$src)>;
      foreach Convert = [any_sint_to_fp, any_uint_to_fp] in
        def : Pat<(T.VT (Convert (I.VT (!cast<PatFrag>("zextloadi"#Bits)
                                           Addr:$src)))),
                  (!cast<Instruction>("FCVTU"#T.Letter#"_ea_reg_"#Narrow)
                      Addr:$src)>;
    }
    def : Pat<(store (I.VT (any_fp_to_sint T.VT:$src)), I.Addr:$dst),
              (!cast<Instruction>("FCVT"#I.Letter#"_"#T.Lower#"_reg_ea")
                  FPR64:$src, I.Addr:$dst)>;
    def : Pat<(store (I.VT (any_fp_to_uint T.VT:$src)), I.Addr:$dst),
              (!cast<Instruction>("FCVTU"#I.Letter#"_"#T.Lower#"_reg_ea")
                  FPR64:$src, I.Addr:$dst)>;
  }
}

def : Pat<(f64 (any_fpextend f32:$src)), (FCVTD_s_reg_reg FPR64:$src)>;
def : Pat<(f64 (any_fpextend (f32 (load addr_4:$src)))),
          (FCVTD_s_ea_reg addr_4:$src)>;
def : Pat<(f64 (any_fpextend (f32 (bitconvert i32:$src)))),
          (FCVTD_s_general_reg GPR64:$src)>;
def : Pat<(f32 (any_fpround f64:$src)), (FCVTS_d_reg_reg FPR64:$src)>;
def : Pat<(f32 (any_fpround (f64 (load addr_8:$src)))),
          (FCVTS_d_ea_reg addr_8:$src)>;
def : Pat<(f32 (any_fpround (f64 (bitconvert i64:$src)))),
          (FCVTS_d_general_reg GPR64:$src)>;
def : Pat<(store (f64 (any_fpextend f32:$src)), addr_8:$dst),
          (FCVTD_s_reg_ea FPR64:$src, addr_8:$dst)>;
def : Pat<(store (f32 (any_fpround f64:$src)), addr_4:$dst),
          (FCVTS_d_reg_ea FPR64:$src, addr_4:$dst)>;
def : Pat<(f64 (fcopysign f64:$magnitude, f32:$sign)),
          (FCOPYSIGN_regs_D (FCVTD_s_reg_reg FPR64:$sign), FPR64:$magnitude)>;
def : Pat<(f32 (fcopysign f32:$magnitude, f64:$sign)),
          (FCOPYSIGN_regs_S (FCVTS_d_reg_reg FPR64:$sign), FPR64:$magnitude)>;

//===----------------------------------------------------------------------===//
// Branches and returns.
//===----------------------------------------------------------------------===//

def : Pat<(br bb:$target), (JMP_rel_I16 bb:$target)>;
def : Pat<(BedrockBRCC bb:$target, timm:$cc), (Jcc_rel_I16 timm:$cc, bb:$target)>;
def : Pat<(brind i64:$target), (JMP_reg_Q GPR64:$target)>;
def : Pat<(BedrockRet), (RET_ret)>;

//===----------------------------------------------------------------------===//
// The state of the processor.
//===----------------------------------------------------------------------===//

def : Pat<(i64 (readsteadycounter)), (RDTIME_reg)>;
// 1 is the counter ID of CYCLE.
def : Pat<(i64 (readcyclecounter)), (RDPMC_imm16_reg 1)>;

def : Pat<(trap), (ILLEGAL_illegal)>;
def : Pat<(debugtrap), (BKPT_bkpt)>;

// AFENCE is the only fence that orders a read before a write, which every C
// memory order of a fence needs.
def : Pat<(atomic_fence (timm), (timm)), (AFENCE_none)>;

// The intrinsics of one instruction, by their operands.
foreach I = [["breakpoint", "BKPT_bkpt"],
             ["relax", "RELAX_relax"],
             ["yield", "YIELD_yield"],
             ["speculation_fence", "SPECFENCE_none"],
             ["read_fence", "RFENCE_none"],
             ["write_fence", "WFENCE_none"],
             ["address_fence", "AFENCE_none"],
             ["invalidate_tlb", "INVTLB_none"],
             ["timer_cancel", "TCANCEL_tcancel"],
             ["halt", "HALT_halt"],
             ["reset", "RESET_reset"],
             ["read_time", "RDTIME_reg"],
             ["read_status", "RDSTATUS_reg"],
             ["read_code_segment", "RDSEG_cs"],
             ["read_fstatus", "RDFSTATUS_reg"],
             ["read_fflags", "RDFFLAGS_reg"]] in
  def : Pat<(!cast<Intrinsic>("int_bedrock_"#I[0])), (!cast<Instruction>(I[1]))>;
foreach I = [["cpuid", "CPUID_reg"],
             ["write_status", "WRSTATUS_reg"],
             ["write_fstatus", "WRFSTATUS_reg"],
             ["write_fflags", "WRFFLAGS_reg"],
             ["invalidate_page", "INVPAGE_reg"],
             ["switch_page_table", "SWPT_reg"]] in
  def : Pat<(!cast<Intrinsic>("int_bedrock_"#I[0]) i64:$src),
            (!cast<Instruction>(I[1]) GPR64:$src)>;
foreach I = [["wake", "WAKE_ea"],
             ["flush_dcache_block", "FLSHDCACHE_ea"],
             ["invalidate_dcache_block", "INVDCACHE_ea"],
             ["invalidate_icache_block", "INVICACHE_ea"],
             ["writeback_dcache_block", "WRBKDCACHE_ea"],
             ["sync_cache_block", "SYNCCACHE_ea"]] in
  def : Pat<(!cast<Intrinsic>("int_bedrock_"#I[0]) addr_1:$ea),
            (!cast<Instruction>(I[1]) addr_1:$ea)>;
foreach I = [["rdpmc", "RDPMC_imm16_reg"], ["trace", "TRACE_imm16"],
             ["invalidate_asid", "INVASID_imm16"],
             ["read_control_register", "RDCR_selector_reg"]] in
  def : Pat<(!cast<Intrinsic>("int_bedrock_"#I[0]) timm:$number),
            (!cast<Instruction>(I[1]) (selector $number))>;
def : Pat<(int_bedrock_write_control_register timm:$reg, i64:$src),
          (WRCR_reg_selector GPR64:$src, (selector $reg))>;
def : Pat<(int_bedrock_switch_page_table_asid i64:$table, i64:$asid),
          (SWPTA_reg_reg GPR64:$table, GPR64:$asid)>;
def : Pat<(int_bedrock_timer_arm i64:$deadline, i64:$identity),
          (TARM_reg_reg GPR64:$deadline, GPR64:$identity)>;

foreach Size = [["8", "B", "1"], ["16", "W", "2"], ["32", "L", "4"],
                ["64", "Q", "8"]] in {
  defvar Address = !cast<ComplexPattern>("addr_"#Size[2]);
  def : Pat<(!cast<Intrinsic>("int_bedrock_wait_u"#Size[0]) Address:$ea,
                                                            i64:$expected),
            (!cast<Instruction>("WAIT_reg_ea_"#Size[1]) GPR64:$expected,
                                                        Address:$ea)>;
  def : Pat<(!cast<Intrinsic>("int_bedrock_clmul_u"#Size[0]) i64:$lhs,
                                                             i64:$rhs),
            (!cast<Instruction>("CLMUL_reg_reg_"#Size[1])
                GPR64:$rhs, GPR64:$lhs)>;
  foreach Crc = [["crc32", "CRC32"], ["crc32c", "CRC32C"]] in
    def : Pat<(!cast<Intrinsic>("int_bedrock_"#Crc[0]#"_u"#Size[0]) i64:$crc,
                                                                  i64:$data),
              (!cast<Instruction>(Crc[1]#"_reg_reg_"#Size[1])
                  GPR64:$data, GPR64:$crc)>;
}
def : Pat<(int_bedrock_clmulh_u64 i64:$lhs, i64:$rhs),
          (CLMULH_reg_reg GPR64:$rhs, GPR64:$lhs)>;

foreach Format = [["f32", "S"], ["f64", "D"]] in {
  defvar VT = !cast<ValueType>(Format[0]);
  def : Pat<(i64 (!cast<Intrinsic>("int_bedrock_fclass_"#Format[0]) VT:$src)),
            (!cast<Instruction>("FCLASS_reg_reg_"#Format[1]) FPR64:$src)>;
  foreach Name = ["facosa", "fasina", "fatana", "fatanha", "fcosa", "fcosha",
                  "fetoxa", "fetoxm1a", "flog10a", "flog2a", "flogna", "flognp1a",
                  "fsina", "fsinha", "ftana", "ftanha", "ftentoxa", "ftwotoxa"] in
    def : Pat<(VT (!cast<Intrinsic>("int_bedrock_"#Name#"_"#Format[0])
                  VT:$src)),
              (!cast<Instruction>(!toupper(Name)#"_reg_reg_"#Format[1])
                  FPR64:$src)>;
  def : Pat<(!cast<Intrinsic>("int_bedrock_fsincosa_"#Format[0]) VT:$src),
            (!cast<Instruction>("FSINCOSA_regs_"#Format[1]) FPR64:$src)>;
}

// A query, and the Z that it sets.
let Defs = [FLAGS], hasSideEffects = 1, mayLoad = 1, mayStore = 1 in {
def VTOP_VALID
    : BedrockPseudo<(outs GPR64:$dst, GPR64:$valid), (ins GPR64:$src),
                    [(set i64:$dst, i64:$valid,
                          (int_bedrock_virtual_to_physical i64:$src))]>;
def PTQUERY_VALID
    : BedrockPseudo<(outs GPR64:$dst, GPR64:$valid),
                    (ins i32imm:$level, GPR64:$address),
                    [(set i64:$dst, i64:$valid,
                          (int_bedrock_page_table_query timm:$level,
                                                        i64:$address))]>;
}

include "BedrockInstrVector.td"
