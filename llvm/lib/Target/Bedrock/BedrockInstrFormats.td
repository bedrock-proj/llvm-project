//===-- BedrockInstrFormats.td - Bedrock instruction classes -*- tablegen -*-=//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

defvar RepeatBody_none = 0;
defvar RepeatBody_REP = 1;
defvar RepeatBody_REPcc = 2;

// One more than the bit of the extension in the program properties.
defvar Extension_none = 0;
defvar Extension_FP = 1;
defvar Extension_FPTRANSA = 2;
defvar Extension_VECTOR = 3;
defvar Extension_VECTORFP = 4;
defvar Extension_WAIT = 5;
defvar Extension_CFI = 6;

defvar ResultSize_none = 0;
defvar ResultSize_B = 1;
defvar ResultSize_W = 2;
defvar ResultSize_L = 3;

// An instruction of BedrockGenInstrInfo.td. Inst holds the header, most
// significant byte first. What follows it is not in Inst: the descriptors of the
// EAs, the payloads of the EAs, and the payloads of the instruction.
class BedrockForm<string instruction, int headerBytes, dag outs, dag ins,
                  string asm, string constraints> : Instruction {
  let Namespace = "Bedrock";
  let OutOperandList = outs;
  let InOperandList = ins;
  let AsmString = asm;
  let Constraints = constraints;
  let Pattern = [];

  let Size = headerBytes;
  let DecoderNamespace = "Header"#headerBytes;
  field bits<48> Inst;

  // No access can move over these. They order accesses, change what an address
  // means, act on caches, or let other code run. They have side effects, which
  // is enough to order accesses, so a node with or without memory matches them.
  bit OrdersMemory = !ne(!size(!filter(
      Name, ["RFENCE", "WFENCE", "AFENCE", "SPECFENCE", "WAKE", "WRCR", "WRSEG",
             "WRSTATUS", "SWPT", "SWPTA", "INVTLB", "INVPAGE", "INVASID", "VTOP",
             "PTQUERY", "FLSHDCACHE", "INVDCACHE", "INVICACHE", "WRBKDCACHE",
             "SYNCCACHE", "BKPT", "HALT", "RESET", "TARM", "TCANCEL"],
      !eq(Name, instruction))), 0);
  let mayLoad = !if(OrdersMemory, ?, 0);
  let mayStore = !if(OrdersMemory, ?, 0);
  // The environment of floating-point operations is no memory either.
  let hasSideEffects = !or(!eq(instruction, "RDSEG"), !eq(instruction, "WAIT"),
                           !eq(instruction, "RDFSTATUS"),
                           !eq(instruction, "RDFFLAGS"),
                           !eq(instruction, "WRFSTATUS"),
                           !eq(instruction, "WRFFLAGS"));

  // The MCInst operand where each EA starts, and the MCInst operand and the
  // size of each payload. 15 is none.
  bits<4> EALow = 15;
  bits<4> EAHigh = 15;
  bits<4> Payload0 = 15;
  bits<4> Payload0Bytes = 0;
  bits<4> Payload1 = 15;
  bits<4> Payload1Bytes = 0;

  // If the header holds the length. A shorter opcode has no payload, and an
  // extended opcode of 2 bytes always has one.
  bit IsExtended = !or(!gt(headerBytes, 2), !ne(Payload0Bytes, 0));

  // The repeats that the instruction can be the body of.
  bits<2> RepeatBody = RepeatBody_none;

  // The extension that has the instruction.
  bits<3> Extension = Extension_none;

  // The size, below Q, of a result that zero-extends to its register. Some
  // instructions extend another way, or have the size of their source.
  bit ZeroExtendsResult =
      !ne(!find(" ABS ADC ADD AND BFEXTS BFEXTU BFINS BIC CLMUL CLS CLZ "
                "CMPXCHG CTS CTZ DEC DIVMODS DIVMODU DIVS DIVU EXTRACT FETCHADD "
                "FETCHAND FETCHANDN FETCHMAXS FETCHMAXU FETCHMINS FETCHMINU "
                "FETCHOR FETCHSUB FETCHXCHG FETCHXOR INC LEA MADD MAXS MAXU "
                "MINS MINU MODS MODU MOV MOVACQ MOVUC MSUB MUL NEG NOT OR "
                "PARITY POPCNT REVBIT REVBYTE ROL ROR SAR SBB SEGLEA SHL SHR "
                "SUB XCHG XOR ", " "#instruction#" "), -1);
  bits<2> ResultSize = !cond(
      !not(ZeroExtendsResult): ResultSize_none,
      !ne(!find(NAME#"_", "_B_"), -1): ResultSize_B,
      !ne(!find(NAME#"_", "_W_"), -1): ResultSize_W,
      !ne(!find(NAME#"_", "_L_"), -1): ResultSize_L,
      true: ResultSize_none);

  // Keep these in step with BedrockII in MCTargetDesc/BedrockBaseInfo.h.
  let TSFlags{3-0} = EALow;
  let TSFlags{7-4} = EAHigh;
  let TSFlags{11-8} = Payload0;
  let TSFlags{15-12} = Payload0Bytes;
  let TSFlags{19-16} = Payload1;
  let TSFlags{23-20} = Payload1Bytes;
  let TSFlags{25-24} = RepeatBody;
  let TSFlags{27-26} = ResultSize;
  let TSFlags{28} = IsExtended;
  let TSFlags{31-29} = Extension;

  string Form = NAME;
  let isCommutable =
      !and(!ne(!find(Form, "_reg_reg"), -1),
           !ne(!find(" ADD ADC AND OR XOR MUL MULHU MULHS CLMUL CLMULH "
                     "MAXS MAXU MINS MINU FADD FMUL FMIN FMAX PAND POR PXOR ",
                     " "#instruction#" "), -1));

  // The forms of an instruction whose operands can be in memory differ in these.
  // BTEST and the like are not here: a register gives them the number of a bit
  // in memory that can be outside of the value.
  bit HasMemoryForm =
      !ne(!find(" ADC ADD AND CLZ CLS CMP CTS CTZ DIVS DIVU EXTSQ EXTSL EXTSW "
                "FABS FADD FCMP FCVTD FCVTS FCVTUD FCVTUS FDIV FMAX FMIN FMUL "
                "FNEG FQCMP FSQRT FSUB MAXS MAXU MINS MINU MODS MODU MUL OR "
                "POPCNT ROL ROR SAR SBB SHL SHR SUB TEST XOR ",
                " "#instruction#" "), -1);
  string FormOperands = !cond(
      !not(HasMemoryForm): "",
      !ne(!find(Form, "_reg_reg"), -1): "reg_reg",
      !ne(!find(Form, "_ea_reg"), -1): "ea_reg",
      !ne(!find(Form, "_reg_ea"), -1): "reg_ea",
      true: "");
  string FormFamily =
      !if(!empty(FormOperands), "", !subst("_"#FormOperands, "_*", Form));

  // A constant or an address can be made again where it is used.
  let isReMaterializable =
      !or(!ne(!find(Form, "CLR_reg"), -1), !ne(!find(Form, "PFALSE_reg"), -1),
          !ne(!find(Form, "MOV_simm_reg"), -1),
          !ne(!find(Form, "MOV_uimm_reg"), -1), !ne(!find(Form, "MOV_imm8_reg"), -1),
          !ne(!find(Form, "FMOV_s_imm_reg"), -1),
          !ne(!find(Form, "FMOV_d_imm_reg"), -1),
          !ne(!find(Form, "LEA_ea_reg"), -1));
  let isAsCheapAsAMove =
      !or(!ne(!find(Form, "CLR_reg"), -1), !ne(!find(Form, "PFALSE_reg"), -1),
          !ne(!find(Form, "MOV_simm_reg"), -1),
          !ne(!find(Form, "MOV_uimm_reg"), -1), !ne(!find(Form, "MOV_imm8_reg"), -1));
}

// An instruction that only code generation has.
class BedrockPseudo<dag outs, dag ins, list<dag> pattern = []> : Instruction {
  let Namespace = "Bedrock";
  let OutOperandList = outs;
  let InOperandList = ins;
  let Pattern = pattern;
  let isPseudo = 1;
  let isCodeGenOnly = 1;
  let mayLoad = 0;
  let mayStore = 0;
  let hasSideEffects = 0;
}

// The form that has the source, or the other operand, in memory.
def getSourceInMemory : InstrMapping {
  let FilterClass = "BedrockForm";
  let RowFields = ["FormFamily"];
  let ColFields = ["FormOperands"];
  let KeyCol = ["reg_reg"];
  let ValueCols = [["ea_reg"]];
}
def getDestinationInMemory : InstrMapping {
  let FilterClass = "BedrockForm";
  let RowFields = ["FormFamily"];
  let ColFields = ["FormOperands"];
  let KeyCol = ["reg_reg"];
  let ValueCols = [["reg_ea"]];
}
