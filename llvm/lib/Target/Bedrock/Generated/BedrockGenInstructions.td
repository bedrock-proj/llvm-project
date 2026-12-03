// Generated from the Bedrock specification. Do not edit.

class BedrockInst8<dag outs, dag ins, string asm> : BedrockInst<outs, ins, asm> {
  let Size = 1;
  field bits<8> Inst;
  field bits<8> SoftFail = 0;
}

class BedrockInst16<dag outs, dag ins, string asm> : BedrockInst<outs, ins, asm> {
  let Size = 2;
  field bits<16> Inst;
  field bits<16> SoftFail = 0;
}

class BedrockInst24<dag outs, dag ins, string asm> : BedrockInst<outs, ins, asm> {
  let Size = 3;
  field bits<24> Inst;
  field bits<24> SoftFail = 0;
}

class BedrockInst32<dag outs, dag ins, string asm> : BedrockInst<outs, ins, asm> {
  let Size = 4;
  field bits<32> Inst;
  field bits<32> SoftFail = 0;
}

class BedrockInst40<dag outs, dag ins, string asm> : BedrockInst<outs, ins, asm> {
  let Size = 5;
  field bits<40> Inst;
  field bits<40> SoftFail = 0;
}

class BedrockInst48<dag outs, dag ins, string asm> : BedrockInst<outs, ins, asm> {
  let Size = 6;
  field bits<48> Inst;
  field bits<48> SoftFail = 0;
}

def ADD_0_0_Q : BedrockInst8<(outs), (ins FixedImm8:$src, RegSPFixed:$dst), "ADD.Q $src, $dst"> {
  bits<0> src;
  bits<0> dst;
  let Inst{7-0} = 0b00001110;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let RepEligible = 1;
  let RepccEligible = 1;
}

def ADD_1_0_L : BedrockInst16<(outs), (ins RegGENERALRegs:$src, RegGENERALRegs:$dst), "ADD.L $src, $dst"> {
  bits<4> src;
  bits<4> dst;
  let Inst{15-8} = 0b10000010;
  let Inst{7-4} = src;
  let Inst{3-0} = dst;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let RepEligible = 1;
  let RepccEligible = 1;
}

def ADD_1_0_Q : BedrockInst16<(outs), (ins RegGENERALRegs:$src, RegGENERALRegs:$dst), "ADD.Q $src, $dst"> {
  bits<4> src;
  bits<4> dst;
  let Inst{15-8} = 0b10000011;
  let Inst{7-4} = src;
  let Inst{3-0} = dst;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let RepEligible = 1;
  let RepccEligible = 1;
}

def ADD_2_0_Q : BedrockInst16<(outs), (ins Imm8uW64:$src, RegSPFixed:$dst), "ADD.Q $src, $dst"> {
  bits<8> src;
  bits<0> dst;
  let Inst{15-8} = 0b10100011;
  let Inst{7-0} = src;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let RepEligible = 1;
  let RepccEligible = 1;
}

def ADD_3_0_Q : BedrockInst24<(outs), (ins Imm16sW64Payload:$src, RegSPFixed:$dst), "ADD.Q $src, $dst"> {
  bits<0> src;
  bits<0> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-0} = 0b111011110000000000;
  let EAOperands = 1048575;
  let Payloads = 522133408;
  let HasLength = 1;
  let RepEligible = 1;
  let RepccEligible = 1;
}

def ADD_3_1_Q : BedrockInst24<(outs), (ins Imm32sW64Payload:$src, RegSPFixed:$dst), "ADD.Q $src, $dst"> {
  bits<0> src;
  bits<0> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-0} = 0b111011110000000001;
  let EAOperands = 1048575;
  let Payloads = 522133440;
  let HasLength = 1;
  let RepEligible = 1;
  let RepccEligible = 1;
}

def ADD_4_0_B : BedrockInst24<(outs), (ins RegGENERALRegs:$src, EAEAW8NoIMM:$dst), "ADD.B $src, $dst"> {
  bits<4> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-11} = 0b0000100;
  let Inst{10-7} = src;
  let Inst{6-0} = dst;
  let EAOperands = 1048545;
  let Payloads = 522133279;
  let HasLength = 1;
  let RepEligible = 1;
  let RepccEligible = 1;
}

def ADD_4_0_W : BedrockInst24<(outs), (ins RegGENERALRegs:$src, EAEAW16NoIMM:$dst), "ADD.W $src, $dst"> {
  bits<4> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-11} = 0b0000101;
  let Inst{10-7} = src;
  let Inst{6-0} = dst;
  let EAOperands = 1048545;
  let Payloads = 522133279;
  let HasLength = 1;
  let RepEligible = 1;
  let RepccEligible = 1;
}

def ADD_4_0_L : BedrockInst24<(outs), (ins RegGENERALRegs:$src, EAEAW32NoIMM:$dst), "ADD.L $src, $dst"> {
  bits<4> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-11} = 0b0000110;
  let Inst{10-7} = src;
  let Inst{6-0} = dst;
  let EAOperands = 1048545;
  let Payloads = 522133279;
  let HasLength = 1;
  let RepEligible = 1;
  let RepccEligible = 1;
}

def ADD_4_0_Q : BedrockInst24<(outs), (ins RegGENERALRegs:$src, EAEAW64NoIMM:$dst), "ADD.Q $src, $dst"> {
  bits<4> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-11} = 0b0000111;
  let Inst{10-7} = src;
  let Inst{6-0} = dst;
  let EAOperands = 1048545;
  let Payloads = 522133279;
  let HasLength = 1;
  let RepEligible = 1;
  let RepccEligible = 1;
}

def ADD_5_0_B : BedrockInst24<(outs), (ins EAEAW8:$src, RegGENERALRegs:$dst), "ADD.B $src, $dst"> {
  bits<7> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-11} = 0b0100100;
  let Inst{10-7} = dst;
  let Inst{6-0} = src;
  let EAOperands = 1048544;
  let Payloads = 522133279;
  let HasLength = 1;
  let RepEligible = 1;
  let RepccEligible = 1;
}

def ADD_5_0_W : BedrockInst24<(outs), (ins EAEAW16:$src, RegGENERALRegs:$dst), "ADD.W $src, $dst"> {
  bits<7> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-11} = 0b0100101;
  let Inst{10-7} = dst;
  let Inst{6-0} = src;
  let EAOperands = 1048544;
  let Payloads = 522133279;
  let HasLength = 1;
  let RepEligible = 1;
  let RepccEligible = 1;
}

def ADD_5_0_L : BedrockInst24<(outs), (ins EAEAW32:$src, RegGENERALRegs:$dst), "ADD.L $src, $dst"> {
  bits<7> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-11} = 0b0100110;
  let Inst{10-7} = dst;
  let Inst{6-0} = src;
  let EAOperands = 1048544;
  let Payloads = 522133279;
  let HasLength = 1;
  let RepEligible = 1;
  let RepccEligible = 1;
}

def ADD_5_0_Q : BedrockInst24<(outs), (ins EAEAW64:$src, RegGENERALRegs:$dst), "ADD.Q $src, $dst"> {
  bits<7> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-11} = 0b0100111;
  let Inst{10-7} = dst;
  let Inst{6-0} = src;
  let EAOperands = 1048544;
  let Payloads = 522133279;
  let HasLength = 1;
  let RepEligible = 1;
  let RepccEligible = 1;
}

def ADD_6_0_B : BedrockInst24<(outs), (ins Imm8sW8Payload:$src, EAEAW8NoIMM:$dst), "ADD.B $src, $dst"> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-7} = 0b11100000001;
  let Inst{6-0} = dst;
  let EAOperands = 1048545;
  let Payloads = 522133376;
  let HasLength = 1;
  let RepEligible = 1;
  let RepccEligible = 1;
}

def ADD_6_0_W : BedrockInst24<(outs), (ins Imm8sW16Payload:$src, EAEAW16NoIMM:$dst), "ADD.W $src, $dst"> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-7} = 0b11100010001;
  let Inst{6-0} = dst;
  let EAOperands = 1048545;
  let Payloads = 522133376;
  let HasLength = 1;
  let RepEligible = 1;
  let RepccEligible = 1;
}

def ADD_6_0_L : BedrockInst24<(outs), (ins Imm8sW32Payload:$src, EAEAW32NoIMM:$dst), "ADD.L $src, $dst"> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-7} = 0b11100100001;
  let Inst{6-0} = dst;
  let EAOperands = 1048545;
  let Payloads = 522133376;
  let HasLength = 1;
  let RepEligible = 1;
  let RepccEligible = 1;
}

def ADD_6_0_Q : BedrockInst24<(outs), (ins Imm8sW64Payload:$src, EAEAW64NoIMM:$dst), "ADD.Q $src, $dst"> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-7} = 0b11100110001;
  let Inst{6-0} = dst;
  let EAOperands = 1048545;
  let Payloads = 522133376;
  let HasLength = 1;
  let RepEligible = 1;
  let RepccEligible = 1;
}

def ADD_7_0_W : BedrockInst24<(outs), (ins Imm16sW16Payload:$src, EAEAW16NoIMM:$dst), "ADD.W $src, $dst"> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-7} = 0b11100010010;
  let Inst{6-0} = dst;
  let EAOperands = 1048545;
  let Payloads = 522133408;
  let HasLength = 1;
  let RepEligible = 1;
  let RepccEligible = 1;
}

def ADD_7_0_L : BedrockInst24<(outs), (ins Imm16sW32Payload:$src, EAEAW32NoIMM:$dst), "ADD.L $src, $dst"> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-7} = 0b11100100010;
  let Inst{6-0} = dst;
  let EAOperands = 1048545;
  let Payloads = 522133408;
  let HasLength = 1;
  let RepEligible = 1;
  let RepccEligible = 1;
}

def ADD_7_0_Q : BedrockInst24<(outs), (ins Imm16sW64Payload:$src, EAEAW64NoIMM:$dst), "ADD.Q $src, $dst"> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-7} = 0b11100110010;
  let Inst{6-0} = dst;
  let EAOperands = 1048545;
  let Payloads = 522133408;
  let HasLength = 1;
  let RepEligible = 1;
  let RepccEligible = 1;
}

def ADD_8_0_L : BedrockInst24<(outs), (ins Imm32sW32Payload:$src, EAEAW32NoIMM:$dst), "ADD.L $src, $dst"> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-7} = 0b11100100011;
  let Inst{6-0} = dst;
  let EAOperands = 1048545;
  let Payloads = 522133440;
  let HasLength = 1;
  let RepEligible = 1;
  let RepccEligible = 1;
}

def ADD_8_0_Q : BedrockInst24<(outs), (ins Imm32sW64Payload:$src, EAEAW64NoIMM:$dst), "ADD.Q $src, $dst"> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-7} = 0b11100110011;
  let Inst{6-0} = dst;
  let EAOperands = 1048545;
  let Payloads = 522133440;
  let HasLength = 1;
  let RepEligible = 1;
  let RepccEligible = 1;
}

def ADD_9_0_Q : BedrockInst24<(outs), (ins Imm64uW64Payload:$src, EAEAW64NoIMM:$dst), "ADD.Q $src, $dst"> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-7} = 0b11101000000;
  let Inst{6-0} = dst;
  let EAOperands = 1048545;
  let Payloads = 522133344;
  let HasLength = 1;
  let RepEligible = 1;
  let RepccEligible = 1;
}

def Jcc_0_0_EQ : BedrockInst16<(outs), (ins Rel8Byte1:$target), "JEQ $target"> {
  bits<8> target;
  let Inst{15-8} = 0b10110010;
  let Inst{7-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
}

def Jcc_0_0_NE : BedrockInst16<(outs), (ins Rel8Byte1:$target), "JNE $target"> {
  bits<8> target;
  let Inst{15-8} = 0b10110011;
  let Inst{7-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
}

def Jcc_0_0_ULT : BedrockInst16<(outs), (ins Rel8Byte1:$target), "JULT $target"> {
  bits<8> target;
  let Inst{15-8} = 0b10110100;
  let Inst{7-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
}

def Jcc_0_0_UGE : BedrockInst16<(outs), (ins Rel8Byte1:$target), "JUGE $target"> {
  bits<8> target;
  let Inst{15-8} = 0b10110101;
  let Inst{7-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
}

def Jcc_0_0_MI : BedrockInst16<(outs), (ins Rel8Byte1:$target), "JMI $target"> {
  bits<8> target;
  let Inst{15-8} = 0b10110110;
  let Inst{7-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
}

def Jcc_0_0_PL : BedrockInst16<(outs), (ins Rel8Byte1:$target), "JPL $target"> {
  bits<8> target;
  let Inst{15-8} = 0b10110111;
  let Inst{7-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
}

def Jcc_0_0_VS : BedrockInst16<(outs), (ins Rel8Byte1:$target), "JVS $target"> {
  bits<8> target;
  let Inst{15-8} = 0b10111000;
  let Inst{7-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
}

def Jcc_0_0_VC : BedrockInst16<(outs), (ins Rel8Byte1:$target), "JVC $target"> {
  bits<8> target;
  let Inst{15-8} = 0b10111001;
  let Inst{7-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
}

def Jcc_0_0_ULE : BedrockInst16<(outs), (ins Rel8Byte1:$target), "JULE $target"> {
  bits<8> target;
  let Inst{15-8} = 0b10111010;
  let Inst{7-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
}

def Jcc_0_0_UGT : BedrockInst16<(outs), (ins Rel8Byte1:$target), "JUGT $target"> {
  bits<8> target;
  let Inst{15-8} = 0b10111011;
  let Inst{7-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
}

def Jcc_0_0_LT : BedrockInst16<(outs), (ins Rel8Byte1:$target), "JLT $target"> {
  bits<8> target;
  let Inst{15-8} = 0b10111100;
  let Inst{7-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
}

def Jcc_0_0_GE : BedrockInst16<(outs), (ins Rel8Byte1:$target), "JGE $target"> {
  bits<8> target;
  let Inst{15-8} = 0b10111101;
  let Inst{7-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
}

def Jcc_0_0_LE : BedrockInst16<(outs), (ins Rel8Byte1:$target), "JLE $target"> {
  bits<8> target;
  let Inst{15-8} = 0b10111110;
  let Inst{7-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
}

def Jcc_0_0_GT : BedrockInst16<(outs), (ins Rel8Byte1:$target), "JGT $target"> {
  bits<8> target;
  let Inst{15-8} = 0b10111111;
  let Inst{7-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
}

def Jcc_1_0_EQ : BedrockInst24<(outs), (ins Rel16Payload:$target), "JEQ $target"> {
  bits<0> target;
  let Inst{23-22} = 0b11;
  let Inst{17-0} = 0b111011100000100010;
  let EAOperands = 1048575;
  let Payloads = 522133408;
  let HasLength = 1;
}

def Jcc_1_0_NE : BedrockInst24<(outs), (ins Rel16Payload:$target), "JNE $target"> {
  bits<0> target;
  let Inst{23-22} = 0b11;
  let Inst{17-0} = 0b111011100000100011;
  let EAOperands = 1048575;
  let Payloads = 522133408;
  let HasLength = 1;
}

def Jcc_1_0_ULT : BedrockInst24<(outs), (ins Rel16Payload:$target), "JULT $target"> {
  bits<0> target;
  let Inst{23-22} = 0b11;
  let Inst{17-0} = 0b111011100000100100;
  let EAOperands = 1048575;
  let Payloads = 522133408;
  let HasLength = 1;
}

def Jcc_1_0_UGE : BedrockInst24<(outs), (ins Rel16Payload:$target), "JUGE $target"> {
  bits<0> target;
  let Inst{23-22} = 0b11;
  let Inst{17-0} = 0b111011100000100101;
  let EAOperands = 1048575;
  let Payloads = 522133408;
  let HasLength = 1;
}

def Jcc_1_0_MI : BedrockInst24<(outs), (ins Rel16Payload:$target), "JMI $target"> {
  bits<0> target;
  let Inst{23-22} = 0b11;
  let Inst{17-0} = 0b111011100000100110;
  let EAOperands = 1048575;
  let Payloads = 522133408;
  let HasLength = 1;
}

def Jcc_1_0_PL : BedrockInst24<(outs), (ins Rel16Payload:$target), "JPL $target"> {
  bits<0> target;
  let Inst{23-22} = 0b11;
  let Inst{17-0} = 0b111011100000100111;
  let EAOperands = 1048575;
  let Payloads = 522133408;
  let HasLength = 1;
}

def Jcc_1_0_VS : BedrockInst24<(outs), (ins Rel16Payload:$target), "JVS $target"> {
  bits<0> target;
  let Inst{23-22} = 0b11;
  let Inst{17-0} = 0b111011100000101000;
  let EAOperands = 1048575;
  let Payloads = 522133408;
  let HasLength = 1;
}

def Jcc_1_0_VC : BedrockInst24<(outs), (ins Rel16Payload:$target), "JVC $target"> {
  bits<0> target;
  let Inst{23-22} = 0b11;
  let Inst{17-0} = 0b111011100000101001;
  let EAOperands = 1048575;
  let Payloads = 522133408;
  let HasLength = 1;
}

def Jcc_1_0_ULE : BedrockInst24<(outs), (ins Rel16Payload:$target), "JULE $target"> {
  bits<0> target;
  let Inst{23-22} = 0b11;
  let Inst{17-0} = 0b111011100000101010;
  let EAOperands = 1048575;
  let Payloads = 522133408;
  let HasLength = 1;
}

def Jcc_1_0_UGT : BedrockInst24<(outs), (ins Rel16Payload:$target), "JUGT $target"> {
  bits<0> target;
  let Inst{23-22} = 0b11;
  let Inst{17-0} = 0b111011100000101011;
  let EAOperands = 1048575;
  let Payloads = 522133408;
  let HasLength = 1;
}

def Jcc_1_0_LT : BedrockInst24<(outs), (ins Rel16Payload:$target), "JLT $target"> {
  bits<0> target;
  let Inst{23-22} = 0b11;
  let Inst{17-0} = 0b111011100000101100;
  let EAOperands = 1048575;
  let Payloads = 522133408;
  let HasLength = 1;
}

def Jcc_1_0_GE : BedrockInst24<(outs), (ins Rel16Payload:$target), "JGE $target"> {
  bits<0> target;
  let Inst{23-22} = 0b11;
  let Inst{17-0} = 0b111011100000101101;
  let EAOperands = 1048575;
  let Payloads = 522133408;
  let HasLength = 1;
}

def Jcc_1_0_LE : BedrockInst24<(outs), (ins Rel16Payload:$target), "JLE $target"> {
  bits<0> target;
  let Inst{23-22} = 0b11;
  let Inst{17-0} = 0b111011100000101110;
  let EAOperands = 1048575;
  let Payloads = 522133408;
  let HasLength = 1;
}

def Jcc_1_0_GT : BedrockInst24<(outs), (ins Rel16Payload:$target), "JGT $target"> {
  bits<0> target;
  let Inst{23-22} = 0b11;
  let Inst{17-0} = 0b111011100000101111;
  let EAOperands = 1048575;
  let Payloads = 522133408;
  let HasLength = 1;
}

def Jcc_1_1_EQ : BedrockInst24<(outs), (ins Rel32Payload:$target), "JEQ $target"> {
  bits<0> target;
  let Inst{23-22} = 0b11;
  let Inst{17-0} = 0b111011100000110010;
  let EAOperands = 1048575;
  let Payloads = 522133440;
  let HasLength = 1;
}

def Jcc_1_1_NE : BedrockInst24<(outs), (ins Rel32Payload:$target), "JNE $target"> {
  bits<0> target;
  let Inst{23-22} = 0b11;
  let Inst{17-0} = 0b111011100000110011;
  let EAOperands = 1048575;
  let Payloads = 522133440;
  let HasLength = 1;
}

def Jcc_1_1_ULT : BedrockInst24<(outs), (ins Rel32Payload:$target), "JULT $target"> {
  bits<0> target;
  let Inst{23-22} = 0b11;
  let Inst{17-0} = 0b111011100000110100;
  let EAOperands = 1048575;
  let Payloads = 522133440;
  let HasLength = 1;
}

def Jcc_1_1_UGE : BedrockInst24<(outs), (ins Rel32Payload:$target), "JUGE $target"> {
  bits<0> target;
  let Inst{23-22} = 0b11;
  let Inst{17-0} = 0b111011100000110101;
  let EAOperands = 1048575;
  let Payloads = 522133440;
  let HasLength = 1;
}

def Jcc_1_1_MI : BedrockInst24<(outs), (ins Rel32Payload:$target), "JMI $target"> {
  bits<0> target;
  let Inst{23-22} = 0b11;
  let Inst{17-0} = 0b111011100000110110;
  let EAOperands = 1048575;
  let Payloads = 522133440;
  let HasLength = 1;
}

def Jcc_1_1_PL : BedrockInst24<(outs), (ins Rel32Payload:$target), "JPL $target"> {
  bits<0> target;
  let Inst{23-22} = 0b11;
  let Inst{17-0} = 0b111011100000110111;
  let EAOperands = 1048575;
  let Payloads = 522133440;
  let HasLength = 1;
}

def Jcc_1_1_VS : BedrockInst24<(outs), (ins Rel32Payload:$target), "JVS $target"> {
  bits<0> target;
  let Inst{23-22} = 0b11;
  let Inst{17-0} = 0b111011100000111000;
  let EAOperands = 1048575;
  let Payloads = 522133440;
  let HasLength = 1;
}

def Jcc_1_1_VC : BedrockInst24<(outs), (ins Rel32Payload:$target), "JVC $target"> {
  bits<0> target;
  let Inst{23-22} = 0b11;
  let Inst{17-0} = 0b111011100000111001;
  let EAOperands = 1048575;
  let Payloads = 522133440;
  let HasLength = 1;
}

def Jcc_1_1_ULE : BedrockInst24<(outs), (ins Rel32Payload:$target), "JULE $target"> {
  bits<0> target;
  let Inst{23-22} = 0b11;
  let Inst{17-0} = 0b111011100000111010;
  let EAOperands = 1048575;
  let Payloads = 522133440;
  let HasLength = 1;
}

def Jcc_1_1_UGT : BedrockInst24<(outs), (ins Rel32Payload:$target), "JUGT $target"> {
  bits<0> target;
  let Inst{23-22} = 0b11;
  let Inst{17-0} = 0b111011100000111011;
  let EAOperands = 1048575;
  let Payloads = 522133440;
  let HasLength = 1;
}

def Jcc_1_1_LT : BedrockInst24<(outs), (ins Rel32Payload:$target), "JLT $target"> {
  bits<0> target;
  let Inst{23-22} = 0b11;
  let Inst{17-0} = 0b111011100000111100;
  let EAOperands = 1048575;
  let Payloads = 522133440;
  let HasLength = 1;
}

def Jcc_1_1_GE : BedrockInst24<(outs), (ins Rel32Payload:$target), "JGE $target"> {
  bits<0> target;
  let Inst{23-22} = 0b11;
  let Inst{17-0} = 0b111011100000111101;
  let EAOperands = 1048575;
  let Payloads = 522133440;
  let HasLength = 1;
}

def Jcc_1_1_LE : BedrockInst24<(outs), (ins Rel32Payload:$target), "JLE $target"> {
  bits<0> target;
  let Inst{23-22} = 0b11;
  let Inst{17-0} = 0b111011100000111110;
  let EAOperands = 1048575;
  let Payloads = 522133440;
  let HasLength = 1;
}

def Jcc_1_1_GT : BedrockInst24<(outs), (ins Rel32Payload:$target), "JGT $target"> {
  bits<0> target;
  let Inst{23-22} = 0b11;
  let Inst{17-0} = 0b111011100000111111;
  let EAOperands = 1048575;
  let Payloads = 522133440;
  let HasLength = 1;
}

def Jcc_2_0_L_EQ : BedrockInst32<(outs), (ins EAEAW32NoIMM:$target), "JEQ.L $target"> {
  bits<7> target;
  let Inst{31-30} = 0b11;
  let Inst{25-7} = 0b1111011000100100010;
  let Inst{6-0} = target;
  let EAOperands = 1048544;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_2_0_L_NE : BedrockInst32<(outs), (ins EAEAW32NoIMM:$target), "JNE.L $target"> {
  bits<7> target;
  let Inst{31-30} = 0b11;
  let Inst{25-7} = 0b1111011000100100011;
  let Inst{6-0} = target;
  let EAOperands = 1048544;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_2_0_L_ULT : BedrockInst32<(outs), (ins EAEAW32NoIMM:$target), "JULT.L $target"> {
  bits<7> target;
  let Inst{31-30} = 0b11;
  let Inst{25-7} = 0b1111011000100100100;
  let Inst{6-0} = target;
  let EAOperands = 1048544;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_2_0_L_UGE : BedrockInst32<(outs), (ins EAEAW32NoIMM:$target), "JUGE.L $target"> {
  bits<7> target;
  let Inst{31-30} = 0b11;
  let Inst{25-7} = 0b1111011000100100101;
  let Inst{6-0} = target;
  let EAOperands = 1048544;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_2_0_L_MI : BedrockInst32<(outs), (ins EAEAW32NoIMM:$target), "JMI.L $target"> {
  bits<7> target;
  let Inst{31-30} = 0b11;
  let Inst{25-7} = 0b1111011000100100110;
  let Inst{6-0} = target;
  let EAOperands = 1048544;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_2_0_L_PL : BedrockInst32<(outs), (ins EAEAW32NoIMM:$target), "JPL.L $target"> {
  bits<7> target;
  let Inst{31-30} = 0b11;
  let Inst{25-7} = 0b1111011000100100111;
  let Inst{6-0} = target;
  let EAOperands = 1048544;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_2_0_L_VS : BedrockInst32<(outs), (ins EAEAW32NoIMM:$target), "JVS.L $target"> {
  bits<7> target;
  let Inst{31-30} = 0b11;
  let Inst{25-7} = 0b1111011000100101000;
  let Inst{6-0} = target;
  let EAOperands = 1048544;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_2_0_L_VC : BedrockInst32<(outs), (ins EAEAW32NoIMM:$target), "JVC.L $target"> {
  bits<7> target;
  let Inst{31-30} = 0b11;
  let Inst{25-7} = 0b1111011000100101001;
  let Inst{6-0} = target;
  let EAOperands = 1048544;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_2_0_L_ULE : BedrockInst32<(outs), (ins EAEAW32NoIMM:$target), "JULE.L $target"> {
  bits<7> target;
  let Inst{31-30} = 0b11;
  let Inst{25-7} = 0b1111011000100101010;
  let Inst{6-0} = target;
  let EAOperands = 1048544;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_2_0_L_UGT : BedrockInst32<(outs), (ins EAEAW32NoIMM:$target), "JUGT.L $target"> {
  bits<7> target;
  let Inst{31-30} = 0b11;
  let Inst{25-7} = 0b1111011000100101011;
  let Inst{6-0} = target;
  let EAOperands = 1048544;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_2_0_L_LT : BedrockInst32<(outs), (ins EAEAW32NoIMM:$target), "JLT.L $target"> {
  bits<7> target;
  let Inst{31-30} = 0b11;
  let Inst{25-7} = 0b1111011000100101100;
  let Inst{6-0} = target;
  let EAOperands = 1048544;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_2_0_L_GE : BedrockInst32<(outs), (ins EAEAW32NoIMM:$target), "JGE.L $target"> {
  bits<7> target;
  let Inst{31-30} = 0b11;
  let Inst{25-7} = 0b1111011000100101101;
  let Inst{6-0} = target;
  let EAOperands = 1048544;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_2_0_L_LE : BedrockInst32<(outs), (ins EAEAW32NoIMM:$target), "JLE.L $target"> {
  bits<7> target;
  let Inst{31-30} = 0b11;
  let Inst{25-7} = 0b1111011000100101110;
  let Inst{6-0} = target;
  let EAOperands = 1048544;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_2_0_L_GT : BedrockInst32<(outs), (ins EAEAW32NoIMM:$target), "JGT.L $target"> {
  bits<7> target;
  let Inst{31-30} = 0b11;
  let Inst{25-7} = 0b1111011000100101111;
  let Inst{6-0} = target;
  let EAOperands = 1048544;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_2_0_Q_EQ : BedrockInst32<(outs), (ins EAEAW64NoIMM:$target), "JEQ.Q $target"> {
  bits<7> target;
  let Inst{31-30} = 0b11;
  let Inst{25-7} = 0b1111011000100110010;
  let Inst{6-0} = target;
  let EAOperands = 1048544;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_2_0_Q_NE : BedrockInst32<(outs), (ins EAEAW64NoIMM:$target), "JNE.Q $target"> {
  bits<7> target;
  let Inst{31-30} = 0b11;
  let Inst{25-7} = 0b1111011000100110011;
  let Inst{6-0} = target;
  let EAOperands = 1048544;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_2_0_Q_ULT : BedrockInst32<(outs), (ins EAEAW64NoIMM:$target), "JULT.Q $target"> {
  bits<7> target;
  let Inst{31-30} = 0b11;
  let Inst{25-7} = 0b1111011000100110100;
  let Inst{6-0} = target;
  let EAOperands = 1048544;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_2_0_Q_UGE : BedrockInst32<(outs), (ins EAEAW64NoIMM:$target), "JUGE.Q $target"> {
  bits<7> target;
  let Inst{31-30} = 0b11;
  let Inst{25-7} = 0b1111011000100110101;
  let Inst{6-0} = target;
  let EAOperands = 1048544;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_2_0_Q_MI : BedrockInst32<(outs), (ins EAEAW64NoIMM:$target), "JMI.Q $target"> {
  bits<7> target;
  let Inst{31-30} = 0b11;
  let Inst{25-7} = 0b1111011000100110110;
  let Inst{6-0} = target;
  let EAOperands = 1048544;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_2_0_Q_PL : BedrockInst32<(outs), (ins EAEAW64NoIMM:$target), "JPL.Q $target"> {
  bits<7> target;
  let Inst{31-30} = 0b11;
  let Inst{25-7} = 0b1111011000100110111;
  let Inst{6-0} = target;
  let EAOperands = 1048544;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_2_0_Q_VS : BedrockInst32<(outs), (ins EAEAW64NoIMM:$target), "JVS.Q $target"> {
  bits<7> target;
  let Inst{31-30} = 0b11;
  let Inst{25-7} = 0b1111011000100111000;
  let Inst{6-0} = target;
  let EAOperands = 1048544;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_2_0_Q_VC : BedrockInst32<(outs), (ins EAEAW64NoIMM:$target), "JVC.Q $target"> {
  bits<7> target;
  let Inst{31-30} = 0b11;
  let Inst{25-7} = 0b1111011000100111001;
  let Inst{6-0} = target;
  let EAOperands = 1048544;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_2_0_Q_ULE : BedrockInst32<(outs), (ins EAEAW64NoIMM:$target), "JULE.Q $target"> {
  bits<7> target;
  let Inst{31-30} = 0b11;
  let Inst{25-7} = 0b1111011000100111010;
  let Inst{6-0} = target;
  let EAOperands = 1048544;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_2_0_Q_UGT : BedrockInst32<(outs), (ins EAEAW64NoIMM:$target), "JUGT.Q $target"> {
  bits<7> target;
  let Inst{31-30} = 0b11;
  let Inst{25-7} = 0b1111011000100111011;
  let Inst{6-0} = target;
  let EAOperands = 1048544;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_2_0_Q_LT : BedrockInst32<(outs), (ins EAEAW64NoIMM:$target), "JLT.Q $target"> {
  bits<7> target;
  let Inst{31-30} = 0b11;
  let Inst{25-7} = 0b1111011000100111100;
  let Inst{6-0} = target;
  let EAOperands = 1048544;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_2_0_Q_GE : BedrockInst32<(outs), (ins EAEAW64NoIMM:$target), "JGE.Q $target"> {
  bits<7> target;
  let Inst{31-30} = 0b11;
  let Inst{25-7} = 0b1111011000100111101;
  let Inst{6-0} = target;
  let EAOperands = 1048544;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_2_0_Q_LE : BedrockInst32<(outs), (ins EAEAW64NoIMM:$target), "JLE.Q $target"> {
  bits<7> target;
  let Inst{31-30} = 0b11;
  let Inst{25-7} = 0b1111011000100111110;
  let Inst{6-0} = target;
  let EAOperands = 1048544;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_2_0_Q_GT : BedrockInst32<(outs), (ins EAEAW64NoIMM:$target), "JGT.Q $target"> {
  bits<7> target;
  let Inst{31-30} = 0b11;
  let Inst{25-7} = 0b1111011000100111111;
  let Inst{6-0} = target;
  let EAOperands = 1048544;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_3_0_L_EQ : BedrockInst32<(outs), (ins RegGENERALRegs:$target), "JEQ.L $target"> {
  bits<4> target;
  let Inst{31-30} = 0b11;
  let Inst{25-4} = 0b1111011001100000100010;
  let Inst{3-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_3_0_L_NE : BedrockInst32<(outs), (ins RegGENERALRegs:$target), "JNE.L $target"> {
  bits<4> target;
  let Inst{31-30} = 0b11;
  let Inst{25-4} = 0b1111011001100000100011;
  let Inst{3-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_3_0_L_ULT : BedrockInst32<(outs), (ins RegGENERALRegs:$target), "JULT.L $target"> {
  bits<4> target;
  let Inst{31-30} = 0b11;
  let Inst{25-4} = 0b1111011001100000100100;
  let Inst{3-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_3_0_L_UGE : BedrockInst32<(outs), (ins RegGENERALRegs:$target), "JUGE.L $target"> {
  bits<4> target;
  let Inst{31-30} = 0b11;
  let Inst{25-4} = 0b1111011001100000100101;
  let Inst{3-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_3_0_L_MI : BedrockInst32<(outs), (ins RegGENERALRegs:$target), "JMI.L $target"> {
  bits<4> target;
  let Inst{31-30} = 0b11;
  let Inst{25-4} = 0b1111011001100000100110;
  let Inst{3-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_3_0_L_PL : BedrockInst32<(outs), (ins RegGENERALRegs:$target), "JPL.L $target"> {
  bits<4> target;
  let Inst{31-30} = 0b11;
  let Inst{25-4} = 0b1111011001100000100111;
  let Inst{3-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_3_0_L_VS : BedrockInst32<(outs), (ins RegGENERALRegs:$target), "JVS.L $target"> {
  bits<4> target;
  let Inst{31-30} = 0b11;
  let Inst{25-4} = 0b1111011001100000101000;
  let Inst{3-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_3_0_L_VC : BedrockInst32<(outs), (ins RegGENERALRegs:$target), "JVC.L $target"> {
  bits<4> target;
  let Inst{31-30} = 0b11;
  let Inst{25-4} = 0b1111011001100000101001;
  let Inst{3-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_3_0_L_ULE : BedrockInst32<(outs), (ins RegGENERALRegs:$target), "JULE.L $target"> {
  bits<4> target;
  let Inst{31-30} = 0b11;
  let Inst{25-4} = 0b1111011001100000101010;
  let Inst{3-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_3_0_L_UGT : BedrockInst32<(outs), (ins RegGENERALRegs:$target), "JUGT.L $target"> {
  bits<4> target;
  let Inst{31-30} = 0b11;
  let Inst{25-4} = 0b1111011001100000101011;
  let Inst{3-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_3_0_L_LT : BedrockInst32<(outs), (ins RegGENERALRegs:$target), "JLT.L $target"> {
  bits<4> target;
  let Inst{31-30} = 0b11;
  let Inst{25-4} = 0b1111011001100000101100;
  let Inst{3-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_3_0_L_GE : BedrockInst32<(outs), (ins RegGENERALRegs:$target), "JGE.L $target"> {
  bits<4> target;
  let Inst{31-30} = 0b11;
  let Inst{25-4} = 0b1111011001100000101101;
  let Inst{3-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_3_0_L_LE : BedrockInst32<(outs), (ins RegGENERALRegs:$target), "JLE.L $target"> {
  bits<4> target;
  let Inst{31-30} = 0b11;
  let Inst{25-4} = 0b1111011001100000101110;
  let Inst{3-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_3_0_L_GT : BedrockInst32<(outs), (ins RegGENERALRegs:$target), "JGT.L $target"> {
  bits<4> target;
  let Inst{31-30} = 0b11;
  let Inst{25-4} = 0b1111011001100000101111;
  let Inst{3-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_3_0_Q_EQ : BedrockInst32<(outs), (ins RegGENERALRegs:$target), "JEQ.Q $target"> {
  bits<4> target;
  let Inst{31-30} = 0b11;
  let Inst{25-4} = 0b1111011001100000110010;
  let Inst{3-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_3_0_Q_NE : BedrockInst32<(outs), (ins RegGENERALRegs:$target), "JNE.Q $target"> {
  bits<4> target;
  let Inst{31-30} = 0b11;
  let Inst{25-4} = 0b1111011001100000110011;
  let Inst{3-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_3_0_Q_ULT : BedrockInst32<(outs), (ins RegGENERALRegs:$target), "JULT.Q $target"> {
  bits<4> target;
  let Inst{31-30} = 0b11;
  let Inst{25-4} = 0b1111011001100000110100;
  let Inst{3-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_3_0_Q_UGE : BedrockInst32<(outs), (ins RegGENERALRegs:$target), "JUGE.Q $target"> {
  bits<4> target;
  let Inst{31-30} = 0b11;
  let Inst{25-4} = 0b1111011001100000110101;
  let Inst{3-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_3_0_Q_MI : BedrockInst32<(outs), (ins RegGENERALRegs:$target), "JMI.Q $target"> {
  bits<4> target;
  let Inst{31-30} = 0b11;
  let Inst{25-4} = 0b1111011001100000110110;
  let Inst{3-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_3_0_Q_PL : BedrockInst32<(outs), (ins RegGENERALRegs:$target), "JPL.Q $target"> {
  bits<4> target;
  let Inst{31-30} = 0b11;
  let Inst{25-4} = 0b1111011001100000110111;
  let Inst{3-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_3_0_Q_VS : BedrockInst32<(outs), (ins RegGENERALRegs:$target), "JVS.Q $target"> {
  bits<4> target;
  let Inst{31-30} = 0b11;
  let Inst{25-4} = 0b1111011001100000111000;
  let Inst{3-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_3_0_Q_VC : BedrockInst32<(outs), (ins RegGENERALRegs:$target), "JVC.Q $target"> {
  bits<4> target;
  let Inst{31-30} = 0b11;
  let Inst{25-4} = 0b1111011001100000111001;
  let Inst{3-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_3_0_Q_ULE : BedrockInst32<(outs), (ins RegGENERALRegs:$target), "JULE.Q $target"> {
  bits<4> target;
  let Inst{31-30} = 0b11;
  let Inst{25-4} = 0b1111011001100000111010;
  let Inst{3-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_3_0_Q_UGT : BedrockInst32<(outs), (ins RegGENERALRegs:$target), "JUGT.Q $target"> {
  bits<4> target;
  let Inst{31-30} = 0b11;
  let Inst{25-4} = 0b1111011001100000111011;
  let Inst{3-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_3_0_Q_LT : BedrockInst32<(outs), (ins RegGENERALRegs:$target), "JLT.Q $target"> {
  bits<4> target;
  let Inst{31-30} = 0b11;
  let Inst{25-4} = 0b1111011001100000111100;
  let Inst{3-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_3_0_Q_GE : BedrockInst32<(outs), (ins RegGENERALRegs:$target), "JGE.Q $target"> {
  bits<4> target;
  let Inst{31-30} = 0b11;
  let Inst{25-4} = 0b1111011001100000111101;
  let Inst{3-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_3_0_Q_LE : BedrockInst32<(outs), (ins RegGENERALRegs:$target), "JLE.Q $target"> {
  bits<4> target;
  let Inst{31-30} = 0b11;
  let Inst{25-4} = 0b1111011001100000111110;
  let Inst{3-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
}

def Jcc_3_0_Q_GT : BedrockInst32<(outs), (ins RegGENERALRegs:$target), "JGT.Q $target"> {
  bits<4> target;
  let Inst{31-30} = 0b11;
  let Inst{25-4} = 0b1111011001100000111111;
  let Inst{3-0} = target;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
}

def LDP_0_0 : BedrockInst40<(outs), (ins EAEAW64NoIMM:$memory, RegGENERALPairs:$dst), "LDP $memory, $dst"> {
  bits<7> memory;
  bits<3> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-10} = 0b111111000101010111000000;
  let Inst{9-7} = dst;
  let Inst{6-0} = memory;
  let EAOperands = 1048544;
  let Payloads = 522133279;
  let HasLength = 1;
  let Predicates = [HasLDSTP];
}

def REPcc_0_0_T : BedrockInst24<(outs), (ins RegGENERALRegs:$counter, Body:$body), "REPT $counter, $body"> {
  bits<4> counter;
  bits<0> body;
  let Inst{23-22} = 0b11;
  let Inst{17-4} = 0b11101111100000;
  let Inst{3-0} = counter;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
  let BodyRequires = 1;
}

def REPcc_0_0_EQ : BedrockInst24<(outs), (ins RegGENERALRegs:$counter, Body:$body), "REPEQ $counter, $body"> {
  bits<4> counter;
  bits<0> body;
  let Inst{23-22} = 0b11;
  let Inst{17-4} = 0b11101111100010;
  let Inst{3-0} = counter;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
  let BodyRequires = 2;
}

def REPcc_0_0_NE : BedrockInst24<(outs), (ins RegGENERALRegs:$counter, Body:$body), "REPNE $counter, $body"> {
  bits<4> counter;
  bits<0> body;
  let Inst{23-22} = 0b11;
  let Inst{17-4} = 0b11101111100011;
  let Inst{3-0} = counter;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
  let BodyRequires = 2;
}

def REPcc_0_0_ULT : BedrockInst24<(outs), (ins RegGENERALRegs:$counter, Body:$body), "REPULT $counter, $body"> {
  bits<4> counter;
  bits<0> body;
  let Inst{23-22} = 0b11;
  let Inst{17-4} = 0b11101111100100;
  let Inst{3-0} = counter;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
  let BodyRequires = 2;
}

def REPcc_0_0_UGE : BedrockInst24<(outs), (ins RegGENERALRegs:$counter, Body:$body), "REPUGE $counter, $body"> {
  bits<4> counter;
  bits<0> body;
  let Inst{23-22} = 0b11;
  let Inst{17-4} = 0b11101111100101;
  let Inst{3-0} = counter;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
  let BodyRequires = 2;
}

def REPcc_0_0_MI : BedrockInst24<(outs), (ins RegGENERALRegs:$counter, Body:$body), "REPMI $counter, $body"> {
  bits<4> counter;
  bits<0> body;
  let Inst{23-22} = 0b11;
  let Inst{17-4} = 0b11101111100110;
  let Inst{3-0} = counter;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
  let BodyRequires = 2;
}

def REPcc_0_0_PL : BedrockInst24<(outs), (ins RegGENERALRegs:$counter, Body:$body), "REPPL $counter, $body"> {
  bits<4> counter;
  bits<0> body;
  let Inst{23-22} = 0b11;
  let Inst{17-4} = 0b11101111100111;
  let Inst{3-0} = counter;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
  let BodyRequires = 2;
}

def REPcc_0_0_VS : BedrockInst24<(outs), (ins RegGENERALRegs:$counter, Body:$body), "REPVS $counter, $body"> {
  bits<4> counter;
  bits<0> body;
  let Inst{23-22} = 0b11;
  let Inst{17-4} = 0b11101111101000;
  let Inst{3-0} = counter;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
  let BodyRequires = 2;
}

def REPcc_0_0_VC : BedrockInst24<(outs), (ins RegGENERALRegs:$counter, Body:$body), "REPVC $counter, $body"> {
  bits<4> counter;
  bits<0> body;
  let Inst{23-22} = 0b11;
  let Inst{17-4} = 0b11101111101001;
  let Inst{3-0} = counter;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
  let BodyRequires = 2;
}

def REPcc_0_0_ULE : BedrockInst24<(outs), (ins RegGENERALRegs:$counter, Body:$body), "REPULE $counter, $body"> {
  bits<4> counter;
  bits<0> body;
  let Inst{23-22} = 0b11;
  let Inst{17-4} = 0b11101111101010;
  let Inst{3-0} = counter;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
  let BodyRequires = 2;
}

def REPcc_0_0_UGT : BedrockInst24<(outs), (ins RegGENERALRegs:$counter, Body:$body), "REPUGT $counter, $body"> {
  bits<4> counter;
  bits<0> body;
  let Inst{23-22} = 0b11;
  let Inst{17-4} = 0b11101111101011;
  let Inst{3-0} = counter;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
  let BodyRequires = 2;
}

def REPcc_0_0_LT : BedrockInst24<(outs), (ins RegGENERALRegs:$counter, Body:$body), "REPLT $counter, $body"> {
  bits<4> counter;
  bits<0> body;
  let Inst{23-22} = 0b11;
  let Inst{17-4} = 0b11101111101100;
  let Inst{3-0} = counter;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
  let BodyRequires = 2;
}

def REPcc_0_0_GE : BedrockInst24<(outs), (ins RegGENERALRegs:$counter, Body:$body), "REPGE $counter, $body"> {
  bits<4> counter;
  bits<0> body;
  let Inst{23-22} = 0b11;
  let Inst{17-4} = 0b11101111101101;
  let Inst{3-0} = counter;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
  let BodyRequires = 2;
}

def REPcc_0_0_LE : BedrockInst24<(outs), (ins RegGENERALRegs:$counter, Body:$body), "REPLE $counter, $body"> {
  bits<4> counter;
  bits<0> body;
  let Inst{23-22} = 0b11;
  let Inst{17-4} = 0b11101111101110;
  let Inst{3-0} = counter;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
  let BodyRequires = 2;
}

def REPcc_0_0_GT : BedrockInst24<(outs), (ins RegGENERALRegs:$counter, Body:$body), "REPGT $counter, $body"> {
  bits<4> counter;
  bits<0> body;
  let Inst{23-22} = 0b11;
  let Inst{17-4} = 0b11101111101111;
  let Inst{3-0} = counter;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
  let BodyRequires = 2;
}

def FADD_0_0_S : BedrockInst24<(outs), (ins RegFLOATRegs:$src, RegFLOATRegs:$dst), "FADD.S $src, $dst"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-8} = 0b1010000010;
  let Inst{7-4} = src;
  let Inst{3-0} = dst;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
  let RepEligible = 1;
  let Predicates = [HasFP];
}

def FADD_0_0_D : BedrockInst24<(outs), (ins RegFLOATRegs:$src, RegFLOATRegs:$dst), "FADD.D $src, $dst"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-8} = 0b1010001010;
  let Inst{7-4} = src;
  let Inst{3-0} = dst;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
  let RepEligible = 1;
  let Predicates = [HasFP];
}

def FADD_1_0_S : BedrockInst32<(outs), (ins EAFEAW32:$src, RegFLOATRegs:$dst), "FADD.S $src, $dst"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-11} = 0b111110010000010;
  let Inst{10-7} = dst;
  let Inst{6-0} = src;
  let EAOperands = 1048544;
  let Payloads = 522133279;
  let HasLength = 1;
  let RepEligible = 1;
  let Predicates = [HasFP];
}

def FADD_1_0_D : BedrockInst32<(outs), (ins EAFEAW64:$src, RegFLOATRegs:$dst), "FADD.D $src, $dst"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-11} = 0b111110010010010;
  let Inst{10-7} = dst;
  let Inst{6-0} = src;
  let EAOperands = 1048544;
  let Payloads = 522133279;
  let HasLength = 1;
  let RepEligible = 1;
  let Predicates = [HasFP];
}

def VCLZ_0_0_B : BedrockInst32<(outs), (ins RegPREDICATERegs:$govern, RegVECTORRegs:$dst), "VCLZ.B $govern, $dst"> {
  bits<4> govern;
  bits<5> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-9} = 0b11111010000010001;
  let Inst{8-5} = govern;
  let Inst{4-0} = dst;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
  let Predicates = [HasVECTOR];
}

def VCLZ_0_0_W : BedrockInst32<(outs), (ins RegPREDICATERegs:$govern, RegVECTORRegs:$dst), "VCLZ.W $govern, $dst"> {
  bits<4> govern;
  bits<5> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-9} = 0b11111010000010011;
  let Inst{8-5} = govern;
  let Inst{4-0} = dst;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
  let Predicates = [HasVECTOR];
}

def VCLZ_0_0_L : BedrockInst32<(outs), (ins RegPREDICATERegs:$govern, RegVECTORRegs:$dst), "VCLZ.L $govern, $dst"> {
  bits<4> govern;
  bits<5> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-9} = 0b11111010000010101;
  let Inst{8-5} = govern;
  let Inst{4-0} = dst;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
  let Predicates = [HasVECTOR];
}

def VCLZ_0_0_Q : BedrockInst32<(outs), (ins RegPREDICATERegs:$govern, RegVECTORRegs:$dst), "VCLZ.Q $govern, $dst"> {
  bits<4> govern;
  bits<5> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-9} = 0b11111010000010111;
  let Inst{8-5} = govern;
  let Inst{4-0} = dst;
  let EAOperands = 1048575;
  let Payloads = 522133279;
  let HasLength = 1;
  let Predicates = [HasVECTOR];
}

def VCLZ_1_0_B : BedrockInst48<(outs), (ins RegPREDICATERegs:$govern, EAVEAW8:$src, RegVECTORRegs:$dst), "VCLZ.B $govern, $src, $dst"> {
  bits<4> govern;
  bits<7> src;
  bits<5> dst;
  let Inst{47-46} = 0b11;
  let Inst{41-16} = 0b11111110000000100011000111;
  let Inst{15-12} = govern;
  let Inst{11-7} = dst;
  let Inst{6-0} = src;
  let EAOperands = 1048545;
  let Payloads = 522133279;
  let HasLength = 1;
  let Predicates = [HasVECTOR];
}

def VCLZ_1_0_W : BedrockInst48<(outs), (ins RegPREDICATERegs:$govern, EAVEAW16:$src, RegVECTORRegs:$dst), "VCLZ.W $govern, $src, $dst"> {
  bits<4> govern;
  bits<7> src;
  bits<5> dst;
  let Inst{47-46} = 0b11;
  let Inst{41-16} = 0b11111110000000100011010111;
  let Inst{15-12} = govern;
  let Inst{11-7} = dst;
  let Inst{6-0} = src;
  let EAOperands = 1048545;
  let Payloads = 522133279;
  let HasLength = 1;
  let Predicates = [HasVECTOR];
}

def VCLZ_1_0_L : BedrockInst48<(outs), (ins RegPREDICATERegs:$govern, EAVEAW32:$src, RegVECTORRegs:$dst), "VCLZ.L $govern, $src, $dst"> {
  bits<4> govern;
  bits<7> src;
  bits<5> dst;
  let Inst{47-46} = 0b11;
  let Inst{41-16} = 0b11111110000000100011100111;
  let Inst{15-12} = govern;
  let Inst{11-7} = dst;
  let Inst{6-0} = src;
  let EAOperands = 1048545;
  let Payloads = 522133279;
  let HasLength = 1;
  let Predicates = [HasVECTOR];
}

def VCLZ_1_0_Q : BedrockInst48<(outs), (ins RegPREDICATERegs:$govern, EAVEAW64:$src, RegVECTORRegs:$dst), "VCLZ.Q $govern, $src, $dst"> {
  bits<4> govern;
  bits<7> src;
  bits<5> dst;
  let Inst{47-46} = 0b11;
  let Inst{41-16} = 0b11111110000000100011110111;
  let Inst{15-12} = govern;
  let Inst{11-7} = dst;
  let Inst{6-0} = src;
  let EAOperands = 1048545;
  let Payloads = 522133279;
  let HasLength = 1;
  let Predicates = [HasVECTOR];
}

def VCLZ_2_0_B : BedrockInst48<(outs), (ins RegPREDICATERegs:$govern, RegVECTORRegs:$src, EAVEAW8:$dst), "VCLZ.B $govern, $src, $dst"> {
  bits<4> govern;
  bits<5> src;
  bits<7> dst;
  let Inst{47-46} = 0b11;
  let Inst{41-16} = 0b11111110000000100011001000;
  let Inst{15-12} = govern;
  let Inst{11-7} = src;
  let Inst{6-0} = dst;
  let EAOperands = 1048546;
  let Payloads = 522133279;
  let HasLength = 1;
  let Predicates = [HasVECTOR];
}

def VCLZ_2_0_W : BedrockInst48<(outs), (ins RegPREDICATERegs:$govern, RegVECTORRegs:$src, EAVEAW16:$dst), "VCLZ.W $govern, $src, $dst"> {
  bits<4> govern;
  bits<5> src;
  bits<7> dst;
  let Inst{47-46} = 0b11;
  let Inst{41-16} = 0b11111110000000100011011000;
  let Inst{15-12} = govern;
  let Inst{11-7} = src;
  let Inst{6-0} = dst;
  let EAOperands = 1048546;
  let Payloads = 522133279;
  let HasLength = 1;
  let Predicates = [HasVECTOR];
}

def VCLZ_2_0_L : BedrockInst48<(outs), (ins RegPREDICATERegs:$govern, RegVECTORRegs:$src, EAVEAW32:$dst), "VCLZ.L $govern, $src, $dst"> {
  bits<4> govern;
  bits<5> src;
  bits<7> dst;
  let Inst{47-46} = 0b11;
  let Inst{41-16} = 0b11111110000000100011101000;
  let Inst{15-12} = govern;
  let Inst{11-7} = src;
  let Inst{6-0} = dst;
  let EAOperands = 1048546;
  let Payloads = 522133279;
  let HasLength = 1;
  let Predicates = [HasVECTOR];
}

def VCLZ_2_0_Q : BedrockInst48<(outs), (ins RegPREDICATERegs:$govern, RegVECTORRegs:$src, EAVEAW64:$dst), "VCLZ.Q $govern, $src, $dst"> {
  bits<4> govern;
  bits<5> src;
  bits<7> dst;
  let Inst{47-46} = 0b11;
  let Inst{41-16} = 0b11111110000000100011111000;
  let Inst{15-12} = govern;
  let Inst{11-7} = src;
  let Inst{6-0} = dst;
  let EAOperands = 1048546;
  let Payloads = 522133279;
  let HasLength = 1;
  let Predicates = [HasVECTOR];
}

def : MnemonicAlias<"JC", "JULT">;

def : MnemonicAlias<"JC.L", "JULT.L">;

def : MnemonicAlias<"JC.Q", "JULT.Q">;

def : MnemonicAlias<"JN", "JMI">;

def : MnemonicAlias<"JN.L", "JMI.L">;

def : MnemonicAlias<"JN.Q", "JMI.Q">;

def : MnemonicAlias<"JNC", "JUGE">;

def : MnemonicAlias<"JNC.L", "JUGE.L">;

def : MnemonicAlias<"JNC.Q", "JUGE.Q">;

def : MnemonicAlias<"JNN", "JPL">;

def : MnemonicAlias<"JNN.L", "JPL.L">;

def : MnemonicAlias<"JNN.Q", "JPL.Q">;

def : MnemonicAlias<"JNV", "JVC">;

def : MnemonicAlias<"JNV.L", "JVC.L">;

def : MnemonicAlias<"JNV.Q", "JVC.Q">;

def : MnemonicAlias<"JNZ", "JNE">;

def : MnemonicAlias<"JNZ.L", "JNE.L">;

def : MnemonicAlias<"JNZ.Q", "JNE.Q">;

def : MnemonicAlias<"JV", "JVS">;

def : MnemonicAlias<"JV.L", "JVS.L">;

def : MnemonicAlias<"JV.Q", "JVS.Q">;

def : MnemonicAlias<"JZ", "JEQ">;

def : MnemonicAlias<"JZ.L", "JEQ.L">;

def : MnemonicAlias<"JZ.Q", "JEQ.Q">;

def : MnemonicAlias<"REP", "REPT">;

def : MnemonicAlias<"REPC", "REPULT">;

def : MnemonicAlias<"REPN", "REPMI">;

def : MnemonicAlias<"REPNC", "REPUGE">;

def : MnemonicAlias<"REPNN", "REPPL">;

def : MnemonicAlias<"REPNV", "REPVC">;

def : MnemonicAlias<"REPNZ", "REPNE">;

def : MnemonicAlias<"REPV", "REPVS">;

def : MnemonicAlias<"REPZ", "REPEQ">;

def : BedrockDecoderTable<1, [{DecoderTableBedrock8}]>;

def : BedrockDecoderTable<2, [{DecoderTableBedrock16}]>;

def : BedrockDecoderTable<3, [{DecoderTableBedrock24}]>;

def : BedrockDecoderTable<4, [{DecoderTableBedrock32}]>;

def : BedrockDecoderTable<5, [{DecoderTableBedrock40}]>;

def : BedrockDecoderTable<6, [{DecoderTableBedrock48}]>;
