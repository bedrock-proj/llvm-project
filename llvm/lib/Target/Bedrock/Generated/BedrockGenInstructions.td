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
}

def ADD_1_0_L : BedrockInst16<(outs), (ins RegGENERALRegs:$src, RegGENERALRegs:$dst), "ADD.L $src, $dst"> {
  bits<4> src;
  bits<4> dst;
  let Inst{15-8} = 0b10000010;
  let Inst{7-4} = src;
  let Inst{3-0} = dst;
  let EAOperands = 1048575;
  let Payloads = 522133279;
}

def ADD_1_0_Q : BedrockInst16<(outs), (ins RegGENERALRegs:$src, RegGENERALRegs:$dst), "ADD.Q $src, $dst"> {
  bits<4> src;
  bits<4> dst;
  let Inst{15-8} = 0b10000011;
  let Inst{7-4} = src;
  let Inst{3-0} = dst;
  let EAOperands = 1048575;
  let Payloads = 522133279;
}

def ADD_2_0_Q : BedrockInst16<(outs), (ins Imm8uW64:$src, RegSPFixed:$dst), "ADD.Q $src, $dst"> {
  bits<8> src;
  bits<0> dst;
  let Inst{15-8} = 0b10100011;
  let Inst{7-0} = src;
  let EAOperands = 1048575;
  let Payloads = 522133279;
}

def ADD_3_0_Q : BedrockInst24<(outs), (ins Imm16sW64Payload:$src, RegSPFixed:$dst), "ADD.Q $src, $dst"> {
  bits<0> src;
  bits<0> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-0} = 0b111011110000000000;
  let EAOperands = 1048575;
  let Payloads = 522133408;
  let HasLength = 1;
}

def ADD_3_1_Q : BedrockInst24<(outs), (ins Imm32sW64Payload:$src, RegSPFixed:$dst), "ADD.Q $src, $dst"> {
  bits<0> src;
  bits<0> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-0} = 0b111011110000000001;
  let EAOperands = 1048575;
  let Payloads = 522133440;
  let HasLength = 1;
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
}

def : BedrockDecoderTable<1, [{DecoderTableBedrock8}]>;

def : BedrockDecoderTable<2, [{DecoderTableBedrock16}]>;

def : BedrockDecoderTable<3, [{DecoderTableBedrock24}]>;
