// Generated from the typed Sail model of the ISA. Do not edit.

def ABS_ea_B : BedrockForm<"ABS", 3, (outs), (ins mem_1:$dst),
    "abs.b\t$dst", ""> {
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b00;
  let Inst{10-7} = 0b0000;
  let Inst{6-0} = dst{6-0};
  let EALow = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ABS_ea_W : BedrockForm<"ABS", 3, (outs), (ins mem_2:$dst),
    "abs.w\t$dst", ""> {
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b01;
  let Inst{10-7} = 0b0000;
  let Inst{6-0} = dst{6-0};
  let EALow = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ABS_ea_L : BedrockForm<"ABS", 3, (outs), (ins mem_4:$dst),
    "abs.l\t$dst", ""> {
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b10;
  let Inst{10-7} = 0b0000;
  let Inst{6-0} = dst{6-0};
  let EALow = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ABS_ea_Q : BedrockForm<"ABS", 3, (outs), (ins mem_8:$dst),
    "abs.q\t$dst", ""> {
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b11;
  let Inst{10-7} = 0b0000;
  let Inst{6-0} = dst{6-0};
  let EALow = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ABS_reg_L : BedrockForm<"ABS", 2, (outs GPR64:$dst), (ins GPR64:$dst_in),
    "abs.l\t$dst", "$dst = $dst_in"> {
  bits<4> dst;
  let Inst{15-9} = 0b1010100;
  let Inst{8} = 0b0;
  let Inst{7-4} = 0b0100;
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def ABS_reg_Q : BedrockForm<"ABS", 2, (outs GPR64:$dst), (ins GPR64:$dst_in),
    "abs.q\t$dst", "$dst = $dst_in"> {
  bits<4> dst;
  let Inst{15-9} = 0b1010100;
  let Inst{8} = 0b1;
  let Inst{7-4} = 0b0100;
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def ADC_ea_reg_B : BedrockForm<"ADC", 4, (outs GPR64:$dst), (ins mem_1:$src, GPR64:$dst_in),
    "adc.b\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001000;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b100;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ADC_ea_reg_W : BedrockForm<"ADC", 4, (outs GPR64:$dst), (ins mem_2:$src, GPR64:$dst_in),
    "adc.w\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001000;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b100;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ADC_ea_reg_L : BedrockForm<"ADC", 4, (outs GPR64:$dst), (ins mem_4:$src, GPR64:$dst_in),
    "adc.l\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001000;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b100;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ADC_ea_reg_Q : BedrockForm<"ADC", 4, (outs GPR64:$dst), (ins mem_8:$src, GPR64:$dst_in),
    "adc.q\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001000;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b100;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ADC_imm_reg_B_I8 : BedrockForm<"ADC", 5, (outs GPR64:$dst), (ins imm_i8_w8:$src, GPR64:$dst_in),
    "adc.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100100110;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def ADC_imm_reg_B_I16 : BedrockForm<"ADC", 5, (outs GPR64:$dst), (ins imm_i16_w8:$src, GPR64:$dst_in),
    "adc.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100100110;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def ADC_imm_reg_B_I32 : BedrockForm<"ADC", 5, (outs GPR64:$dst), (ins imm_i32_w8:$src, GPR64:$dst_in),
    "adc.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100100110;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def ADC_imm_reg_B_I64 : BedrockForm<"ADC", 5, (outs GPR64:$dst), (ins imm_i64_w8:$src, GPR64:$dst_in),
    "adc.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100100110;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def ADC_imm_reg_W_I8 : BedrockForm<"ADC", 5, (outs GPR64:$dst), (ins imm_i8_w16:$src, GPR64:$dst_in),
    "adc.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100100110;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def ADC_imm_reg_W_I16 : BedrockForm<"ADC", 5, (outs GPR64:$dst), (ins imm_i16_w16:$src, GPR64:$dst_in),
    "adc.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100100110;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def ADC_imm_reg_W_I32 : BedrockForm<"ADC", 5, (outs GPR64:$dst), (ins imm_i32_w16:$src, GPR64:$dst_in),
    "adc.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100100110;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def ADC_imm_reg_W_I64 : BedrockForm<"ADC", 5, (outs GPR64:$dst), (ins imm_i64_w16:$src, GPR64:$dst_in),
    "adc.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100100110;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def ADC_imm_reg_L_I8 : BedrockForm<"ADC", 5, (outs GPR64:$dst), (ins imm_i8_w32:$src, GPR64:$dst_in),
    "adc.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100100110;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def ADC_imm_reg_L_I16 : BedrockForm<"ADC", 5, (outs GPR64:$dst), (ins imm_i16_w32:$src, GPR64:$dst_in),
    "adc.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100100110;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def ADC_imm_reg_L_I32 : BedrockForm<"ADC", 5, (outs GPR64:$dst), (ins imm_i32_w32:$src, GPR64:$dst_in),
    "adc.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100100110;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def ADC_imm_reg_L_I64 : BedrockForm<"ADC", 5, (outs GPR64:$dst), (ins imm_i64_w32:$src, GPR64:$dst_in),
    "adc.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100100110;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def ADC_imm_reg_Q_I8 : BedrockForm<"ADC", 5, (outs GPR64:$dst), (ins imm_i8_w64:$src, GPR64:$dst_in),
    "adc.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100100110;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def ADC_imm_reg_Q_I16 : BedrockForm<"ADC", 5, (outs GPR64:$dst), (ins imm_i16_w64:$src, GPR64:$dst_in),
    "adc.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100100110;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def ADC_imm_reg_Q_I32 : BedrockForm<"ADC", 5, (outs GPR64:$dst), (ins imm_i32_w64:$src, GPR64:$dst_in),
    "adc.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100100110;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def ADC_imm_reg_Q_I64 : BedrockForm<"ADC", 5, (outs GPR64:$dst), (ins imm_i64_w64:$src, GPR64:$dst_in),
    "adc.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100100110;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def ADC_reg_ea_B : BedrockForm<"ADC", 4, (outs), (ins GPR64:$src, mem_1:$dst),
    "adc.b\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001100;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b100;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ADC_reg_ea_W : BedrockForm<"ADC", 4, (outs), (ins GPR64:$src, mem_2:$dst),
    "adc.w\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001100;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b100;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ADC_reg_ea_L : BedrockForm<"ADC", 4, (outs), (ins GPR64:$src, mem_4:$dst),
    "adc.l\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001100;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b100;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ADC_reg_ea_Q : BedrockForm<"ADC", 4, (outs), (ins GPR64:$src, mem_8:$dst),
    "adc.q\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001100;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b100;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ADC_reg_reg_B : BedrockForm<"ADC", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "adc.b\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10000;
  let Inst{12-11} = 0b00;
  let Inst{10-8} = 0b100;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def ADC_reg_reg_W : BedrockForm<"ADC", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "adc.w\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10000;
  let Inst{12-11} = 0b01;
  let Inst{10-8} = 0b100;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def ADC_reg_reg_L : BedrockForm<"ADC", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "adc.l\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10000;
  let Inst{12-11} = 0b10;
  let Inst{10-8} = 0b100;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def ADC_reg_reg_Q : BedrockForm<"ADC", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "adc.q\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10000;
  let Inst{12-11} = 0b11;
  let Inst{10-8} = 0b100;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_ea_reg_B : BedrockForm<"ADD", 3, (outs GPR64:$dst), (ins mem_1:$src, GPR64:$dst_in),
    "add.b\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b01001;
  let Inst{12-11} = 0b00;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_ea_reg_W : BedrockForm<"ADD", 3, (outs GPR64:$dst), (ins mem_2:$src, GPR64:$dst_in),
    "add.w\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b01001;
  let Inst{12-11} = 0b01;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_ea_reg_L : BedrockForm<"ADD", 3, (outs GPR64:$dst), (ins mem_4:$src, GPR64:$dst_in),
    "add.l\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b01001;
  let Inst{12-11} = 0b10;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_ea_reg_Q : BedrockForm<"ADD", 3, (outs GPR64:$dst), (ins mem_8:$src, GPR64:$dst_in),
    "add.q\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b01001;
  let Inst{12-11} = 0b11;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_imm16_ea_W : BedrockForm<"ADD", 3, (outs), (ins imm_i16_w16:$src, mem_2:$dst),
    "add.w\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b01;
  let Inst{10-7} = 0b0010;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_imm16_ea_L : BedrockForm<"ADD", 3, (outs), (ins imm_i16_w32:$src, mem_4:$dst),
    "add.l\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b10;
  let Inst{10-7} = 0b0010;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_imm16_ea_Q : BedrockForm<"ADD", 3, (outs), (ins imm_i16_w64:$src, mem_8:$dst),
    "add.q\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b11;
  let Inst{10-7} = 0b0010;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_imm32_ea_L : BedrockForm<"ADD", 3, (outs), (ins imm_i32_w32:$src, mem_4:$dst),
    "add.l\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-12} = 0b111001;
  let Inst{11} = 0b0;
  let Inst{10-7} = 0b0011;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_imm32_ea_Q : BedrockForm<"ADD", 3, (outs), (ins imm_i32_w64:$src, mem_8:$dst),
    "add.q\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-12} = 0b111001;
  let Inst{11} = 0b1;
  let Inst{10-7} = 0b0011;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_imm64_ea : BedrockForm<"ADD", 3, (outs), (ins imm_i64_w64:$src, mem_8:$dst),
    "add.q\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-7} = 0b11101000000;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 8;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_imm8_ea_B : BedrockForm<"ADD", 3, (outs), (ins imm_i8_w8:$src, mem_1:$dst),
    "add.b\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b00;
  let Inst{10-7} = 0b0001;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_imm8_ea_W : BedrockForm<"ADD", 3, (outs), (ins imm_i8_w16:$src, mem_2:$dst),
    "add.w\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b01;
  let Inst{10-7} = 0b0001;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_imm8_ea_L : BedrockForm<"ADD", 3, (outs), (ins imm_i8_w32:$src, mem_4:$dst),
    "add.l\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b10;
  let Inst{10-7} = 0b0001;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_imm8_ea_Q : BedrockForm<"ADD", 3, (outs), (ins imm_i8_w64:$src, mem_8:$dst),
    "add.q\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b11;
  let Inst{10-7} = 0b0001;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_imm_reg_B_I8 : BedrockForm<"ADD", 5, (outs GPR64:$dst), (ins imm_i8_w8:$src, GPR64:$dst_in),
    "add.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100100111;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_imm_reg_B_I16 : BedrockForm<"ADD", 5, (outs GPR64:$dst), (ins imm_i16_w8:$src, GPR64:$dst_in),
    "add.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100100111;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_imm_reg_B_I32 : BedrockForm<"ADD", 5, (outs GPR64:$dst), (ins imm_i32_w8:$src, GPR64:$dst_in),
    "add.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100100111;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_imm_reg_B_I64 : BedrockForm<"ADD", 5, (outs GPR64:$dst), (ins imm_i64_w8:$src, GPR64:$dst_in),
    "add.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100100111;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_imm_reg_W_I8 : BedrockForm<"ADD", 5, (outs GPR64:$dst), (ins imm_i8_w16:$src, GPR64:$dst_in),
    "add.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100100111;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_imm_reg_W_I16 : BedrockForm<"ADD", 5, (outs GPR64:$dst), (ins imm_i16_w16:$src, GPR64:$dst_in),
    "add.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100100111;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_imm_reg_W_I32 : BedrockForm<"ADD", 5, (outs GPR64:$dst), (ins imm_i32_w16:$src, GPR64:$dst_in),
    "add.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100100111;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_imm_reg_W_I64 : BedrockForm<"ADD", 5, (outs GPR64:$dst), (ins imm_i64_w16:$src, GPR64:$dst_in),
    "add.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100100111;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_imm_reg_L_I8 : BedrockForm<"ADD", 5, (outs GPR64:$dst), (ins imm_i8_w32:$src, GPR64:$dst_in),
    "add.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100100111;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_imm_reg_L_I16 : BedrockForm<"ADD", 5, (outs GPR64:$dst), (ins imm_i16_w32:$src, GPR64:$dst_in),
    "add.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100100111;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_imm_reg_L_I32 : BedrockForm<"ADD", 5, (outs GPR64:$dst), (ins imm_i32_w32:$src, GPR64:$dst_in),
    "add.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100100111;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_imm_reg_L_I64 : BedrockForm<"ADD", 5, (outs GPR64:$dst), (ins imm_i64_w32:$src, GPR64:$dst_in),
    "add.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100100111;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_imm_reg_Q_I8 : BedrockForm<"ADD", 5, (outs GPR64:$dst), (ins imm_i8_w64:$src, GPR64:$dst_in),
    "add.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100100111;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_imm_reg_Q_I16 : BedrockForm<"ADD", 5, (outs GPR64:$dst), (ins imm_i16_w64:$src, GPR64:$dst_in),
    "add.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100100111;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_imm_reg_Q_I32 : BedrockForm<"ADD", 5, (outs GPR64:$dst), (ins imm_i32_w64:$src, GPR64:$dst_in),
    "add.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100100111;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_imm_reg_Q_I64 : BedrockForm<"ADD", 5, (outs GPR64:$dst), (ins imm_i64_w64:$src, GPR64:$dst_in),
    "add.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100100111;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_reg_ea_B : BedrockForm<"ADD", 3, (outs), (ins GPR64:$src, mem_1:$dst),
    "add.b\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b00001;
  let Inst{12-11} = 0b00;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_reg_ea_W : BedrockForm<"ADD", 3, (outs), (ins GPR64:$src, mem_2:$dst),
    "add.w\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b00001;
  let Inst{12-11} = 0b01;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_reg_ea_L : BedrockForm<"ADD", 3, (outs), (ins GPR64:$src, mem_4:$dst),
    "add.l\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b00001;
  let Inst{12-11} = 0b10;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_reg_ea_Q : BedrockForm<"ADD", 3, (outs), (ins GPR64:$src, mem_8:$dst),
    "add.q\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b00001;
  let Inst{12-11} = 0b11;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_reg_reg_L : BedrockForm<"ADD", 2, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "add.l\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{15-9} = 0b1000001;
  let Inst{8} = 0b0;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_reg_reg_Q : BedrockForm<"ADD", 2, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "add.q\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{15-9} = 0b1000001;
  let Inst{8} = 0b1;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_sp_imm_I16 : BedrockForm<"ADD", 3, (outs), (ins imm_i16_w64:$src),
    "add.q\t$src, sp", ""> {
  bits<0> src;
  let Inst{23-22} = 0b11;
  let Inst{17-1} = 0b11101111000000000;
  let Inst{0} = 0b0;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let Defs = [SP];
  let Uses = [SP];
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_sp_imm_I32 : BedrockForm<"ADD", 3, (outs), (ins imm_i32_w64:$src),
    "add.q\t$src, sp", ""> {
  bits<0> src;
  let Inst{23-22} = 0b11;
  let Inst{17-1} = 0b11101111000000000;
  let Inst{0} = 0b1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let Defs = [SP];
  let Uses = [SP];
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_sp_imm8 : BedrockForm<"ADD", 2, (outs), (ins uimm8:$src),
    "add.q\t$src, sp", ""> {
  bits<8> src;
  let Inst{15-8} = 0b10100011;
  let Inst{7-0} = src{7-0};
  let Defs = [SP];
  let Uses = [SP];
  let RepeatBody = RepeatBody_REPcc;
}

def ADD_sp_inc8 : BedrockForm<"ADD", 1, (outs), (ins),
    "add.q\t8, sp", ""> {
  let Inst{7-0} = 0b00001110;
  let Defs = [SP];
  let Uses = [SP];
  let RepeatBody = RepeatBody_REPcc;
}

def AFENCE_none : BedrockForm<"AFENCE", 1, (outs), (ins),
    "afence", ""> {
  let Inst{7-0} = 0b00001100;
  let hasSideEffects = 1;
}

def AND_ea_reg_B : BedrockForm<"AND", 3, (outs GPR64:$dst), (ins mem_1:$src, GPR64:$dst_in),
    "and.b\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b01100;
  let Inst{12-11} = 0b00;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def AND_ea_reg_W : BedrockForm<"AND", 3, (outs GPR64:$dst), (ins mem_2:$src, GPR64:$dst_in),
    "and.w\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b01100;
  let Inst{12-11} = 0b01;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def AND_ea_reg_L : BedrockForm<"AND", 3, (outs GPR64:$dst), (ins mem_4:$src, GPR64:$dst_in),
    "and.l\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b01100;
  let Inst{12-11} = 0b10;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def AND_ea_reg_Q : BedrockForm<"AND", 3, (outs GPR64:$dst), (ins mem_8:$src, GPR64:$dst_in),
    "and.q\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b01100;
  let Inst{12-11} = 0b11;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def AND_imm16_ea_W : BedrockForm<"AND", 3, (outs), (ins imm_i16_w16:$src, mem_2:$dst),
    "and.w\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b01;
  let Inst{10-7} = 0b0101;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def AND_imm16_ea_L : BedrockForm<"AND", 3, (outs), (ins imm_i16_w32:$src, mem_4:$dst),
    "and.l\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b10;
  let Inst{10-7} = 0b0101;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def AND_imm16_ea_Q : BedrockForm<"AND", 3, (outs), (ins imm_i16_w64:$src, mem_8:$dst),
    "and.q\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b11;
  let Inst{10-7} = 0b0101;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def AND_imm32_ea_L : BedrockForm<"AND", 3, (outs), (ins imm_i32_w32:$src, mem_4:$dst),
    "and.l\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-12} = 0b111001;
  let Inst{11} = 0b0;
  let Inst{10-7} = 0b0110;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def AND_imm32_ea_Q : BedrockForm<"AND", 3, (outs), (ins imm_i32_w64:$src, mem_8:$dst),
    "and.q\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-12} = 0b111001;
  let Inst{11} = 0b1;
  let Inst{10-7} = 0b0110;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def AND_imm64_ea : BedrockForm<"AND", 3, (outs), (ins imm_i64_w64:$src, mem_8:$dst),
    "and.q\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-7} = 0b11101000001;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 8;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def AND_imm8_ea_B : BedrockForm<"AND", 3, (outs), (ins imm_i8_w8:$src, mem_1:$dst),
    "and.b\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b00;
  let Inst{10-7} = 0b0100;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def AND_imm8_ea_W : BedrockForm<"AND", 3, (outs), (ins imm_i8_w16:$src, mem_2:$dst),
    "and.w\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b01;
  let Inst{10-7} = 0b0100;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def AND_imm8_ea_L : BedrockForm<"AND", 3, (outs), (ins imm_i8_w32:$src, mem_4:$dst),
    "and.l\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b10;
  let Inst{10-7} = 0b0100;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def AND_imm8_ea_Q : BedrockForm<"AND", 3, (outs), (ins imm_i8_w64:$src, mem_8:$dst),
    "and.q\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b11;
  let Inst{10-7} = 0b0100;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def AND_imm_reg_B_I8 : BedrockForm<"AND", 5, (outs GPR64:$dst), (ins imm_i8_w8:$src, GPR64:$dst_in),
    "and.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101000;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def AND_imm_reg_B_I16 : BedrockForm<"AND", 5, (outs GPR64:$dst), (ins imm_i16_w8:$src, GPR64:$dst_in),
    "and.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101000;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def AND_imm_reg_B_I32 : BedrockForm<"AND", 5, (outs GPR64:$dst), (ins imm_i32_w8:$src, GPR64:$dst_in),
    "and.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101000;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def AND_imm_reg_B_I64 : BedrockForm<"AND", 5, (outs GPR64:$dst), (ins imm_i64_w8:$src, GPR64:$dst_in),
    "and.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101000;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def AND_imm_reg_W_I8 : BedrockForm<"AND", 5, (outs GPR64:$dst), (ins imm_i8_w16:$src, GPR64:$dst_in),
    "and.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101000;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def AND_imm_reg_W_I16 : BedrockForm<"AND", 5, (outs GPR64:$dst), (ins imm_i16_w16:$src, GPR64:$dst_in),
    "and.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101000;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def AND_imm_reg_W_I32 : BedrockForm<"AND", 5, (outs GPR64:$dst), (ins imm_i32_w16:$src, GPR64:$dst_in),
    "and.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101000;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def AND_imm_reg_W_I64 : BedrockForm<"AND", 5, (outs GPR64:$dst), (ins imm_i64_w16:$src, GPR64:$dst_in),
    "and.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101000;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def AND_imm_reg_L_I8 : BedrockForm<"AND", 5, (outs GPR64:$dst), (ins imm_i8_w32:$src, GPR64:$dst_in),
    "and.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101000;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def AND_imm_reg_L_I16 : BedrockForm<"AND", 5, (outs GPR64:$dst), (ins imm_i16_w32:$src, GPR64:$dst_in),
    "and.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101000;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def AND_imm_reg_L_I32 : BedrockForm<"AND", 5, (outs GPR64:$dst), (ins imm_i32_w32:$src, GPR64:$dst_in),
    "and.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101000;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def AND_imm_reg_L_I64 : BedrockForm<"AND", 5, (outs GPR64:$dst), (ins imm_i64_w32:$src, GPR64:$dst_in),
    "and.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101000;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def AND_imm_reg_Q_I8 : BedrockForm<"AND", 5, (outs GPR64:$dst), (ins imm_i8_w64:$src, GPR64:$dst_in),
    "and.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101000;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def AND_imm_reg_Q_I16 : BedrockForm<"AND", 5, (outs GPR64:$dst), (ins imm_i16_w64:$src, GPR64:$dst_in),
    "and.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101000;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def AND_imm_reg_Q_I32 : BedrockForm<"AND", 5, (outs GPR64:$dst), (ins imm_i32_w64:$src, GPR64:$dst_in),
    "and.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101000;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def AND_imm_reg_Q_I64 : BedrockForm<"AND", 5, (outs GPR64:$dst), (ins imm_i64_w64:$src, GPR64:$dst_in),
    "and.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101000;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def AND_reg_ea_B : BedrockForm<"AND", 3, (outs), (ins GPR64:$src, mem_1:$dst),
    "and.b\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b00100;
  let Inst{12-11} = 0b00;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def AND_reg_ea_W : BedrockForm<"AND", 3, (outs), (ins GPR64:$src, mem_2:$dst),
    "and.w\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b00100;
  let Inst{12-11} = 0b01;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def AND_reg_ea_L : BedrockForm<"AND", 3, (outs), (ins GPR64:$src, mem_4:$dst),
    "and.l\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b00100;
  let Inst{12-11} = 0b10;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def AND_reg_ea_Q : BedrockForm<"AND", 3, (outs), (ins GPR64:$src, mem_8:$dst),
    "and.q\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b00100;
  let Inst{12-11} = 0b11;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def AND_reg_reg_L : BedrockForm<"AND", 2, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "and.l\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{15-9} = 0b1000100;
  let Inst{8} = 0b0;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def AND_reg_reg_Q : BedrockForm<"AND", 2, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "and.q\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{15-9} = 0b1000100;
  let Inst{8} = 0b1;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def BCHG_imm_ea : BedrockForm<"BCHG", 4, (outs), (ins uimm6:$bit_operand, mem_8:$dst),
    "bchg\t$bit_operand, $dst", ""> {
  bits<6> bit_operand;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-13} = 0b1111011100000;
  let Inst{12-7} = bit_operand{5-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BCHG_imm_reg : BedrockForm<"BCHG", 4, (outs GPR64:$dst), (ins uimm6:$bit_operand, GPR64:$dst_in),
    "bchg\t$bit_operand, $dst", "$dst = $dst_in"> {
  bits<6> bit_operand;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-10} = 0b1111011001101000;
  let Inst{9-6} = dst{3-0};
  let Inst{5-0} = bit_operand{5-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BCHG_reg_ea : BedrockForm<"BCHG", 4, (outs), (ins GPR64:$bit_operand, mem_8:$dst),
    "bchg\t$bit_operand, $dst", ""> {
  bits<4> bit_operand;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-11} = 0b111100110000000;
  let Inst{10-7} = bit_operand{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BCHG_reg_reg : BedrockForm<"BCHG", 3, (outs GPR64:$dst), (ins GPR64:$bit_operand, GPR64:$dst_in),
    "bchg\t$bit_operand, $dst", "$dst = $dst_in"> {
  bits<4> bit_operand;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-8} = 0b1000000000;
  let Inst{7-4} = bit_operand{3-0};
  let Inst{3-0} = dst{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BCLR_imm_ea : BedrockForm<"BCLR", 4, (outs), (ins uimm6:$bit_operand, mem_8:$dst),
    "bclr\t$bit_operand, $dst", ""> {
  bits<6> bit_operand;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-13} = 0b1111011100001;
  let Inst{12-7} = bit_operand{5-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BCLR_imm_reg : BedrockForm<"BCLR", 4, (outs GPR64:$dst), (ins uimm6:$bit_operand, GPR64:$dst_in),
    "bclr\t$bit_operand, $dst", "$dst = $dst_in"> {
  bits<6> bit_operand;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-10} = 0b1111011001101001;
  let Inst{9-6} = dst{3-0};
  let Inst{5-0} = bit_operand{5-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BCLR_reg_ea : BedrockForm<"BCLR", 4, (outs), (ins GPR64:$bit_operand, mem_8:$dst),
    "bclr\t$bit_operand, $dst", ""> {
  bits<4> bit_operand;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-11} = 0b111100110000001;
  let Inst{10-7} = bit_operand{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BCLR_reg_reg : BedrockForm<"BCLR", 3, (outs GPR64:$dst), (ins GPR64:$bit_operand, GPR64:$dst_in),
    "bclr\t$bit_operand, $dst", "$dst = $dst_in"> {
  bits<4> bit_operand;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-8} = 0b1000000001;
  let Inst{7-4} = bit_operand{3-0};
  let Inst{3-0} = dst{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BFEXTS_regs_B : BedrockForm<"BFEXTS", 5, (outs GPR64:$dst), (ins uimm6:$lsb, uimm6:$width, GPR64:$src),
    "bfexts.b\t$lsb, $width, $src, $dst", ""> {
  bits<6> lsb;
  bits<6> width;
  bits<4> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-22} = 0b111111000011;
  let Inst{21-20} = 0b00;
  let Inst{19-14} = lsb{5-0};
  let Inst{13-8} = width{5-0};
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def BFEXTS_regs_W : BedrockForm<"BFEXTS", 5, (outs GPR64:$dst), (ins uimm6:$lsb, uimm6:$width, GPR64:$src),
    "bfexts.w\t$lsb, $width, $src, $dst", ""> {
  bits<6> lsb;
  bits<6> width;
  bits<4> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-22} = 0b111111000011;
  let Inst{21-20} = 0b01;
  let Inst{19-14} = lsb{5-0};
  let Inst{13-8} = width{5-0};
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def BFEXTS_regs_L : BedrockForm<"BFEXTS", 5, (outs GPR64:$dst), (ins uimm6:$lsb, uimm6:$width, GPR64:$src),
    "bfexts.l\t$lsb, $width, $src, $dst", ""> {
  bits<6> lsb;
  bits<6> width;
  bits<4> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-22} = 0b111111000011;
  let Inst{21-20} = 0b10;
  let Inst{19-14} = lsb{5-0};
  let Inst{13-8} = width{5-0};
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def BFEXTS_regs_Q : BedrockForm<"BFEXTS", 5, (outs GPR64:$dst), (ins uimm6:$lsb, uimm6:$width, GPR64:$src),
    "bfexts.q\t$lsb, $width, $src, $dst", ""> {
  bits<6> lsb;
  bits<6> width;
  bits<4> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-22} = 0b111111000011;
  let Inst{21-20} = 0b11;
  let Inst{19-14} = lsb{5-0};
  let Inst{13-8} = width{5-0};
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def BFEXTU_regs_B : BedrockForm<"BFEXTU", 5, (outs GPR64:$dst), (ins uimm6:$lsb, uimm6:$width, GPR64:$src),
    "bfextu.b\t$lsb, $width, $src, $dst", ""> {
  bits<6> lsb;
  bits<6> width;
  bits<4> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-22} = 0b111111000010;
  let Inst{21-20} = 0b00;
  let Inst{19-14} = lsb{5-0};
  let Inst{13-8} = width{5-0};
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def BFEXTU_regs_W : BedrockForm<"BFEXTU", 5, (outs GPR64:$dst), (ins uimm6:$lsb, uimm6:$width, GPR64:$src),
    "bfextu.w\t$lsb, $width, $src, $dst", ""> {
  bits<6> lsb;
  bits<6> width;
  bits<4> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-22} = 0b111111000010;
  let Inst{21-20} = 0b01;
  let Inst{19-14} = lsb{5-0};
  let Inst{13-8} = width{5-0};
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def BFEXTU_regs_L : BedrockForm<"BFEXTU", 5, (outs GPR64:$dst), (ins uimm6:$lsb, uimm6:$width, GPR64:$src),
    "bfextu.l\t$lsb, $width, $src, $dst", ""> {
  bits<6> lsb;
  bits<6> width;
  bits<4> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-22} = 0b111111000010;
  let Inst{21-20} = 0b10;
  let Inst{19-14} = lsb{5-0};
  let Inst{13-8} = width{5-0};
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def BFEXTU_regs_Q : BedrockForm<"BFEXTU", 5, (outs GPR64:$dst), (ins uimm6:$lsb, uimm6:$width, GPR64:$src),
    "bfextu.q\t$lsb, $width, $src, $dst", ""> {
  bits<6> lsb;
  bits<6> width;
  bits<4> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-22} = 0b111111000010;
  let Inst{21-20} = 0b11;
  let Inst{19-14} = lsb{5-0};
  let Inst{13-8} = width{5-0};
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def BFINS_regs_B : BedrockForm<"BFINS", 5, (outs GPR64:$dst), (ins uimm6:$lsb, uimm6:$width, GPR64:$src, GPR64:$dst_in),
    "bfins.b\t$lsb, $width, $src, $dst", "$dst = $dst_in"> {
  bits<6> lsb;
  bits<6> width;
  bits<4> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-22} = 0b111111000110;
  let Inst{21-20} = 0b00;
  let Inst{19-14} = lsb{5-0};
  let Inst{13-8} = width{5-0};
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def BFINS_regs_W : BedrockForm<"BFINS", 5, (outs GPR64:$dst), (ins uimm6:$lsb, uimm6:$width, GPR64:$src, GPR64:$dst_in),
    "bfins.w\t$lsb, $width, $src, $dst", "$dst = $dst_in"> {
  bits<6> lsb;
  bits<6> width;
  bits<4> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-22} = 0b111111000110;
  let Inst{21-20} = 0b01;
  let Inst{19-14} = lsb{5-0};
  let Inst{13-8} = width{5-0};
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def BFINS_regs_L : BedrockForm<"BFINS", 5, (outs GPR64:$dst), (ins uimm6:$lsb, uimm6:$width, GPR64:$src, GPR64:$dst_in),
    "bfins.l\t$lsb, $width, $src, $dst", "$dst = $dst_in"> {
  bits<6> lsb;
  bits<6> width;
  bits<4> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-22} = 0b111111000110;
  let Inst{21-20} = 0b10;
  let Inst{19-14} = lsb{5-0};
  let Inst{13-8} = width{5-0};
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def BFINS_regs_Q : BedrockForm<"BFINS", 5, (outs GPR64:$dst), (ins uimm6:$lsb, uimm6:$width, GPR64:$src, GPR64:$dst_in),
    "bfins.q\t$lsb, $width, $src, $dst", "$dst = $dst_in"> {
  bits<6> lsb;
  bits<6> width;
  bits<4> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-22} = 0b111111000110;
  let Inst{21-20} = 0b11;
  let Inst{19-14} = lsb{5-0};
  let Inst{13-8} = width{5-0};
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def BIC_reg_reg_B : BedrockForm<"BIC", 5, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "bic.b\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-16} = 0b111111000101010011;
  let Inst{15-14} = 0b00;
  let Inst{13-8} = 0b000000;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def BIC_reg_reg_W : BedrockForm<"BIC", 5, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "bic.w\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-16} = 0b111111000101010011;
  let Inst{15-14} = 0b01;
  let Inst{13-8} = 0b000000;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def BIC_reg_reg_L : BedrockForm<"BIC", 5, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "bic.l\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-16} = 0b111111000101010011;
  let Inst{15-14} = 0b10;
  let Inst{13-8} = 0b000000;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def BIC_reg_reg_Q : BedrockForm<"BIC", 5, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "bic.q\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-16} = 0b111111000101010011;
  let Inst{15-14} = 0b11;
  let Inst{13-8} = 0b000000;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def BKPT_bkpt : BedrockForm<"BKPT", 1, (outs), (ins),
    "bkpt", ""> {
  let Inst{7-0} = 0b00000111;
  let hasSideEffects = 1;
}

def BNDSII_reg_reg_ea_B : BedrockForm<"BNDSII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, mem_1:$value),
    "bndsii.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<7> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010000;
  let Inst{19-18} = 0b00;
  let Inst{17-15} = 0b000;
  let Inst{14-11} = lo{3-0};
  let Inst{10-7} = hi{3-0};
  let Inst{6-0} = value{6-0};
  let EALow = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSII_reg_reg_ea_W : BedrockForm<"BNDSII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, mem_2:$value),
    "bndsii.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<7> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010000;
  let Inst{19-18} = 0b01;
  let Inst{17-15} = 0b000;
  let Inst{14-11} = lo{3-0};
  let Inst{10-7} = hi{3-0};
  let Inst{6-0} = value{6-0};
  let EALow = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSII_reg_reg_ea_L : BedrockForm<"BNDSII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, mem_4:$value),
    "bndsii.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<7> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010000;
  let Inst{19-18} = 0b10;
  let Inst{17-15} = 0b000;
  let Inst{14-11} = lo{3-0};
  let Inst{10-7} = hi{3-0};
  let Inst{6-0} = value{6-0};
  let EALow = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSII_reg_reg_ea_Q : BedrockForm<"BNDSII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, mem_8:$value),
    "bndsii.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<7> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010000;
  let Inst{19-18} = 0b11;
  let Inst{17-15} = 0b000;
  let Inst{14-11} = lo{3-0};
  let Inst{10-7} = hi{3-0};
  let Inst{6-0} = value{6-0};
  let EALow = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSII_reg_reg_imm_B_I8 : BedrockForm<"BNDSII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i8_w8:$value),
    "bndsii.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000100;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSII_reg_reg_imm_B_I16 : BedrockForm<"BNDSII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i16_w8:$value),
    "bndsii.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000100;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSII_reg_reg_imm_B_I32 : BedrockForm<"BNDSII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i32_w8:$value),
    "bndsii.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000100;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSII_reg_reg_imm_B_I64 : BedrockForm<"BNDSII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i64_w8:$value),
    "bndsii.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000100;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSII_reg_reg_imm_W_I8 : BedrockForm<"BNDSII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i8_w16:$value),
    "bndsii.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000100;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSII_reg_reg_imm_W_I16 : BedrockForm<"BNDSII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i16_w16:$value),
    "bndsii.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000100;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSII_reg_reg_imm_W_I32 : BedrockForm<"BNDSII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i32_w16:$value),
    "bndsii.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000100;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSII_reg_reg_imm_W_I64 : BedrockForm<"BNDSII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i64_w16:$value),
    "bndsii.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000100;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSII_reg_reg_imm_L_I8 : BedrockForm<"BNDSII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i8_w32:$value),
    "bndsii.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000100;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSII_reg_reg_imm_L_I16 : BedrockForm<"BNDSII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i16_w32:$value),
    "bndsii.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000100;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSII_reg_reg_imm_L_I32 : BedrockForm<"BNDSII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i32_w32:$value),
    "bndsii.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000100;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSII_reg_reg_imm_L_I64 : BedrockForm<"BNDSII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i64_w32:$value),
    "bndsii.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000100;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSII_reg_reg_imm_Q_I8 : BedrockForm<"BNDSII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i8_w64:$value),
    "bndsii.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000100;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSII_reg_reg_imm_Q_I16 : BedrockForm<"BNDSII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i16_w64:$value),
    "bndsii.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000100;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSII_reg_reg_imm_Q_I32 : BedrockForm<"BNDSII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i32_w64:$value),
    "bndsii.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000100;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSII_reg_reg_imm_Q_I64 : BedrockForm<"BNDSII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i64_w64:$value),
    "bndsii.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000100;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSII_regs_B : BedrockForm<"BNDSII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, GPR64:$value),
    "bndsii.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<4> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b00;
  let Inst{17-12} = 0b000000;
  let Inst{11-8} = lo{3-0};
  let Inst{7-4} = value{3-0};
  let Inst{3-0} = hi{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSII_regs_W : BedrockForm<"BNDSII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, GPR64:$value),
    "bndsii.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<4> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b01;
  let Inst{17-12} = 0b000000;
  let Inst{11-8} = lo{3-0};
  let Inst{7-4} = value{3-0};
  let Inst{3-0} = hi{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSII_regs_L : BedrockForm<"BNDSII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, GPR64:$value),
    "bndsii.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<4> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b10;
  let Inst{17-12} = 0b000000;
  let Inst{11-8} = lo{3-0};
  let Inst{7-4} = value{3-0};
  let Inst{3-0} = hi{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSII_regs_Q : BedrockForm<"BNDSII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, GPR64:$value),
    "bndsii.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<4> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b11;
  let Inst{17-12} = 0b000000;
  let Inst{11-8} = lo{3-0};
  let Inst{7-4} = value{3-0};
  let Inst{3-0} = hi{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSIX_reg_reg_ea_B : BedrockForm<"BNDSIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, mem_1:$value),
    "bndsix.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<7> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010000;
  let Inst{19-18} = 0b00;
  let Inst{17-15} = 0b001;
  let Inst{14-11} = lo{3-0};
  let Inst{10-7} = hi{3-0};
  let Inst{6-0} = value{6-0};
  let EALow = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSIX_reg_reg_ea_W : BedrockForm<"BNDSIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, mem_2:$value),
    "bndsix.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<7> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010000;
  let Inst{19-18} = 0b01;
  let Inst{17-15} = 0b001;
  let Inst{14-11} = lo{3-0};
  let Inst{10-7} = hi{3-0};
  let Inst{6-0} = value{6-0};
  let EALow = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSIX_reg_reg_ea_L : BedrockForm<"BNDSIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, mem_4:$value),
    "bndsix.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<7> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010000;
  let Inst{19-18} = 0b10;
  let Inst{17-15} = 0b001;
  let Inst{14-11} = lo{3-0};
  let Inst{10-7} = hi{3-0};
  let Inst{6-0} = value{6-0};
  let EALow = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSIX_reg_reg_ea_Q : BedrockForm<"BNDSIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, mem_8:$value),
    "bndsix.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<7> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010000;
  let Inst{19-18} = 0b11;
  let Inst{17-15} = 0b001;
  let Inst{14-11} = lo{3-0};
  let Inst{10-7} = hi{3-0};
  let Inst{6-0} = value{6-0};
  let EALow = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSIX_reg_reg_imm_B_I8 : BedrockForm<"BNDSIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i8_w8:$value),
    "bndsix.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000101;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSIX_reg_reg_imm_B_I16 : BedrockForm<"BNDSIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i16_w8:$value),
    "bndsix.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000101;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSIX_reg_reg_imm_B_I32 : BedrockForm<"BNDSIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i32_w8:$value),
    "bndsix.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000101;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSIX_reg_reg_imm_B_I64 : BedrockForm<"BNDSIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i64_w8:$value),
    "bndsix.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000101;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSIX_reg_reg_imm_W_I8 : BedrockForm<"BNDSIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i8_w16:$value),
    "bndsix.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000101;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSIX_reg_reg_imm_W_I16 : BedrockForm<"BNDSIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i16_w16:$value),
    "bndsix.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000101;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSIX_reg_reg_imm_W_I32 : BedrockForm<"BNDSIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i32_w16:$value),
    "bndsix.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000101;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSIX_reg_reg_imm_W_I64 : BedrockForm<"BNDSIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i64_w16:$value),
    "bndsix.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000101;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSIX_reg_reg_imm_L_I8 : BedrockForm<"BNDSIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i8_w32:$value),
    "bndsix.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000101;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSIX_reg_reg_imm_L_I16 : BedrockForm<"BNDSIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i16_w32:$value),
    "bndsix.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000101;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSIX_reg_reg_imm_L_I32 : BedrockForm<"BNDSIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i32_w32:$value),
    "bndsix.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000101;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSIX_reg_reg_imm_L_I64 : BedrockForm<"BNDSIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i64_w32:$value),
    "bndsix.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000101;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSIX_reg_reg_imm_Q_I8 : BedrockForm<"BNDSIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i8_w64:$value),
    "bndsix.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000101;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSIX_reg_reg_imm_Q_I16 : BedrockForm<"BNDSIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i16_w64:$value),
    "bndsix.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000101;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSIX_reg_reg_imm_Q_I32 : BedrockForm<"BNDSIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i32_w64:$value),
    "bndsix.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000101;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSIX_reg_reg_imm_Q_I64 : BedrockForm<"BNDSIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i64_w64:$value),
    "bndsix.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000101;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSIX_regs_B : BedrockForm<"BNDSIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, GPR64:$value),
    "bndsix.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<4> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b00;
  let Inst{17-12} = 0b000001;
  let Inst{11-8} = lo{3-0};
  let Inst{7-4} = value{3-0};
  let Inst{3-0} = hi{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSIX_regs_W : BedrockForm<"BNDSIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, GPR64:$value),
    "bndsix.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<4> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b01;
  let Inst{17-12} = 0b000001;
  let Inst{11-8} = lo{3-0};
  let Inst{7-4} = value{3-0};
  let Inst{3-0} = hi{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSIX_regs_L : BedrockForm<"BNDSIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, GPR64:$value),
    "bndsix.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<4> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b10;
  let Inst{17-12} = 0b000001;
  let Inst{11-8} = lo{3-0};
  let Inst{7-4} = value{3-0};
  let Inst{3-0} = hi{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSIX_regs_Q : BedrockForm<"BNDSIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, GPR64:$value),
    "bndsix.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<4> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b11;
  let Inst{17-12} = 0b000001;
  let Inst{11-8} = lo{3-0};
  let Inst{7-4} = value{3-0};
  let Inst{3-0} = hi{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXI_reg_reg_ea_B : BedrockForm<"BNDSXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, mem_1:$value),
    "bndsxi.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<7> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010000;
  let Inst{19-18} = 0b00;
  let Inst{17-15} = 0b010;
  let Inst{14-11} = lo{3-0};
  let Inst{10-7} = hi{3-0};
  let Inst{6-0} = value{6-0};
  let EALow = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXI_reg_reg_ea_W : BedrockForm<"BNDSXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, mem_2:$value),
    "bndsxi.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<7> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010000;
  let Inst{19-18} = 0b01;
  let Inst{17-15} = 0b010;
  let Inst{14-11} = lo{3-0};
  let Inst{10-7} = hi{3-0};
  let Inst{6-0} = value{6-0};
  let EALow = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXI_reg_reg_ea_L : BedrockForm<"BNDSXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, mem_4:$value),
    "bndsxi.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<7> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010000;
  let Inst{19-18} = 0b10;
  let Inst{17-15} = 0b010;
  let Inst{14-11} = lo{3-0};
  let Inst{10-7} = hi{3-0};
  let Inst{6-0} = value{6-0};
  let EALow = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXI_reg_reg_ea_Q : BedrockForm<"BNDSXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, mem_8:$value),
    "bndsxi.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<7> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010000;
  let Inst{19-18} = 0b11;
  let Inst{17-15} = 0b010;
  let Inst{14-11} = lo{3-0};
  let Inst{10-7} = hi{3-0};
  let Inst{6-0} = value{6-0};
  let EALow = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXI_reg_reg_imm_B_I8 : BedrockForm<"BNDSXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i8_w8:$value),
    "bndsxi.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000110;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXI_reg_reg_imm_B_I16 : BedrockForm<"BNDSXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i16_w8:$value),
    "bndsxi.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000110;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXI_reg_reg_imm_B_I32 : BedrockForm<"BNDSXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i32_w8:$value),
    "bndsxi.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000110;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXI_reg_reg_imm_B_I64 : BedrockForm<"BNDSXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i64_w8:$value),
    "bndsxi.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000110;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXI_reg_reg_imm_W_I8 : BedrockForm<"BNDSXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i8_w16:$value),
    "bndsxi.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000110;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXI_reg_reg_imm_W_I16 : BedrockForm<"BNDSXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i16_w16:$value),
    "bndsxi.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000110;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXI_reg_reg_imm_W_I32 : BedrockForm<"BNDSXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i32_w16:$value),
    "bndsxi.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000110;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXI_reg_reg_imm_W_I64 : BedrockForm<"BNDSXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i64_w16:$value),
    "bndsxi.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000110;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXI_reg_reg_imm_L_I8 : BedrockForm<"BNDSXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i8_w32:$value),
    "bndsxi.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000110;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXI_reg_reg_imm_L_I16 : BedrockForm<"BNDSXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i16_w32:$value),
    "bndsxi.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000110;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXI_reg_reg_imm_L_I32 : BedrockForm<"BNDSXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i32_w32:$value),
    "bndsxi.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000110;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXI_reg_reg_imm_L_I64 : BedrockForm<"BNDSXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i64_w32:$value),
    "bndsxi.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000110;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXI_reg_reg_imm_Q_I8 : BedrockForm<"BNDSXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i8_w64:$value),
    "bndsxi.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000110;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXI_reg_reg_imm_Q_I16 : BedrockForm<"BNDSXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i16_w64:$value),
    "bndsxi.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000110;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXI_reg_reg_imm_Q_I32 : BedrockForm<"BNDSXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i32_w64:$value),
    "bndsxi.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000110;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXI_reg_reg_imm_Q_I64 : BedrockForm<"BNDSXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i64_w64:$value),
    "bndsxi.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000110;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXI_regs_B : BedrockForm<"BNDSXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, GPR64:$value),
    "bndsxi.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<4> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b00;
  let Inst{17-12} = 0b000010;
  let Inst{11-8} = lo{3-0};
  let Inst{7-4} = value{3-0};
  let Inst{3-0} = hi{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXI_regs_W : BedrockForm<"BNDSXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, GPR64:$value),
    "bndsxi.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<4> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b01;
  let Inst{17-12} = 0b000010;
  let Inst{11-8} = lo{3-0};
  let Inst{7-4} = value{3-0};
  let Inst{3-0} = hi{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXI_regs_L : BedrockForm<"BNDSXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, GPR64:$value),
    "bndsxi.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<4> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b10;
  let Inst{17-12} = 0b000010;
  let Inst{11-8} = lo{3-0};
  let Inst{7-4} = value{3-0};
  let Inst{3-0} = hi{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXI_regs_Q : BedrockForm<"BNDSXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, GPR64:$value),
    "bndsxi.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<4> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b11;
  let Inst{17-12} = 0b000010;
  let Inst{11-8} = lo{3-0};
  let Inst{7-4} = value{3-0};
  let Inst{3-0} = hi{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXX_reg_reg_ea_B : BedrockForm<"BNDSXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, mem_1:$value),
    "bndsxx.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<7> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010000;
  let Inst{19-18} = 0b00;
  let Inst{17-15} = 0b011;
  let Inst{14-11} = lo{3-0};
  let Inst{10-7} = hi{3-0};
  let Inst{6-0} = value{6-0};
  let EALow = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXX_reg_reg_ea_W : BedrockForm<"BNDSXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, mem_2:$value),
    "bndsxx.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<7> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010000;
  let Inst{19-18} = 0b01;
  let Inst{17-15} = 0b011;
  let Inst{14-11} = lo{3-0};
  let Inst{10-7} = hi{3-0};
  let Inst{6-0} = value{6-0};
  let EALow = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXX_reg_reg_ea_L : BedrockForm<"BNDSXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, mem_4:$value),
    "bndsxx.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<7> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010000;
  let Inst{19-18} = 0b10;
  let Inst{17-15} = 0b011;
  let Inst{14-11} = lo{3-0};
  let Inst{10-7} = hi{3-0};
  let Inst{6-0} = value{6-0};
  let EALow = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXX_reg_reg_ea_Q : BedrockForm<"BNDSXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, mem_8:$value),
    "bndsxx.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<7> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010000;
  let Inst{19-18} = 0b11;
  let Inst{17-15} = 0b011;
  let Inst{14-11} = lo{3-0};
  let Inst{10-7} = hi{3-0};
  let Inst{6-0} = value{6-0};
  let EALow = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXX_reg_reg_imm_B_I8 : BedrockForm<"BNDSXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i8_w8:$value),
    "bndsxx.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000111;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXX_reg_reg_imm_B_I16 : BedrockForm<"BNDSXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i16_w8:$value),
    "bndsxx.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000111;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXX_reg_reg_imm_B_I32 : BedrockForm<"BNDSXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i32_w8:$value),
    "bndsxx.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000111;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXX_reg_reg_imm_B_I64 : BedrockForm<"BNDSXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i64_w8:$value),
    "bndsxx.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000111;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXX_reg_reg_imm_W_I8 : BedrockForm<"BNDSXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i8_w16:$value),
    "bndsxx.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000111;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXX_reg_reg_imm_W_I16 : BedrockForm<"BNDSXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i16_w16:$value),
    "bndsxx.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000111;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXX_reg_reg_imm_W_I32 : BedrockForm<"BNDSXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i32_w16:$value),
    "bndsxx.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000111;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXX_reg_reg_imm_W_I64 : BedrockForm<"BNDSXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i64_w16:$value),
    "bndsxx.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000111;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXX_reg_reg_imm_L_I8 : BedrockForm<"BNDSXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i8_w32:$value),
    "bndsxx.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000111;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXX_reg_reg_imm_L_I16 : BedrockForm<"BNDSXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i16_w32:$value),
    "bndsxx.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000111;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXX_reg_reg_imm_L_I32 : BedrockForm<"BNDSXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i32_w32:$value),
    "bndsxx.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000111;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXX_reg_reg_imm_L_I64 : BedrockForm<"BNDSXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i64_w32:$value),
    "bndsxx.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000111;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXX_reg_reg_imm_Q_I8 : BedrockForm<"BNDSXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i8_w64:$value),
    "bndsxx.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000111;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXX_reg_reg_imm_Q_I16 : BedrockForm<"BNDSXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i16_w64:$value),
    "bndsxx.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000111;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXX_reg_reg_imm_Q_I32 : BedrockForm<"BNDSXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i32_w64:$value),
    "bndsxx.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000111;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXX_reg_reg_imm_Q_I64 : BedrockForm<"BNDSXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i64_w64:$value),
    "bndsxx.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000000111;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXX_regs_B : BedrockForm<"BNDSXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, GPR64:$value),
    "bndsxx.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<4> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b00;
  let Inst{17-12} = 0b000011;
  let Inst{11-8} = lo{3-0};
  let Inst{7-4} = value{3-0};
  let Inst{3-0} = hi{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXX_regs_W : BedrockForm<"BNDSXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, GPR64:$value),
    "bndsxx.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<4> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b01;
  let Inst{17-12} = 0b000011;
  let Inst{11-8} = lo{3-0};
  let Inst{7-4} = value{3-0};
  let Inst{3-0} = hi{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXX_regs_L : BedrockForm<"BNDSXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, GPR64:$value),
    "bndsxx.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<4> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b10;
  let Inst{17-12} = 0b000011;
  let Inst{11-8} = lo{3-0};
  let Inst{7-4} = value{3-0};
  let Inst{3-0} = hi{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDSXX_regs_Q : BedrockForm<"BNDSXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, GPR64:$value),
    "bndsxx.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<4> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b11;
  let Inst{17-12} = 0b000011;
  let Inst{11-8} = lo{3-0};
  let Inst{7-4} = value{3-0};
  let Inst{3-0} = hi{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUII_reg_reg_ea_B : BedrockForm<"BNDUII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, mem_1:$value),
    "bnduii.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<7> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010000;
  let Inst{19-18} = 0b00;
  let Inst{17-15} = 0b100;
  let Inst{14-11} = lo{3-0};
  let Inst{10-7} = hi{3-0};
  let Inst{6-0} = value{6-0};
  let EALow = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUII_reg_reg_ea_W : BedrockForm<"BNDUII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, mem_2:$value),
    "bnduii.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<7> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010000;
  let Inst{19-18} = 0b01;
  let Inst{17-15} = 0b100;
  let Inst{14-11} = lo{3-0};
  let Inst{10-7} = hi{3-0};
  let Inst{6-0} = value{6-0};
  let EALow = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUII_reg_reg_ea_L : BedrockForm<"BNDUII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, mem_4:$value),
    "bnduii.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<7> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010000;
  let Inst{19-18} = 0b10;
  let Inst{17-15} = 0b100;
  let Inst{14-11} = lo{3-0};
  let Inst{10-7} = hi{3-0};
  let Inst{6-0} = value{6-0};
  let EALow = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUII_reg_reg_ea_Q : BedrockForm<"BNDUII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, mem_8:$value),
    "bnduii.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<7> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010000;
  let Inst{19-18} = 0b11;
  let Inst{17-15} = 0b100;
  let Inst{14-11} = lo{3-0};
  let Inst{10-7} = hi{3-0};
  let Inst{6-0} = value{6-0};
  let EALow = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUII_reg_reg_imm_B_I8 : BedrockForm<"BNDUII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i8_w8:$value),
    "bnduii.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001000;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUII_reg_reg_imm_B_I16 : BedrockForm<"BNDUII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i16_w8:$value),
    "bnduii.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001000;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUII_reg_reg_imm_B_I32 : BedrockForm<"BNDUII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i32_w8:$value),
    "bnduii.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001000;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUII_reg_reg_imm_B_I64 : BedrockForm<"BNDUII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i64_w8:$value),
    "bnduii.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001000;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUII_reg_reg_imm_W_I8 : BedrockForm<"BNDUII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i8_w16:$value),
    "bnduii.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001000;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUII_reg_reg_imm_W_I16 : BedrockForm<"BNDUII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i16_w16:$value),
    "bnduii.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001000;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUII_reg_reg_imm_W_I32 : BedrockForm<"BNDUII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i32_w16:$value),
    "bnduii.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001000;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUII_reg_reg_imm_W_I64 : BedrockForm<"BNDUII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i64_w16:$value),
    "bnduii.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001000;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUII_reg_reg_imm_L_I8 : BedrockForm<"BNDUII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i8_w32:$value),
    "bnduii.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001000;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUII_reg_reg_imm_L_I16 : BedrockForm<"BNDUII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i16_w32:$value),
    "bnduii.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001000;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUII_reg_reg_imm_L_I32 : BedrockForm<"BNDUII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i32_w32:$value),
    "bnduii.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001000;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUII_reg_reg_imm_L_I64 : BedrockForm<"BNDUII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i64_w32:$value),
    "bnduii.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001000;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUII_reg_reg_imm_Q_I8 : BedrockForm<"BNDUII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i8_w64:$value),
    "bnduii.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001000;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUII_reg_reg_imm_Q_I16 : BedrockForm<"BNDUII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i16_w64:$value),
    "bnduii.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001000;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUII_reg_reg_imm_Q_I32 : BedrockForm<"BNDUII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i32_w64:$value),
    "bnduii.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001000;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUII_reg_reg_imm_Q_I64 : BedrockForm<"BNDUII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i64_w64:$value),
    "bnduii.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001000;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUII_regs_B : BedrockForm<"BNDUII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, GPR64:$value),
    "bnduii.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<4> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b00;
  let Inst{17-12} = 0b000100;
  let Inst{11-8} = lo{3-0};
  let Inst{7-4} = value{3-0};
  let Inst{3-0} = hi{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUII_regs_W : BedrockForm<"BNDUII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, GPR64:$value),
    "bnduii.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<4> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b01;
  let Inst{17-12} = 0b000100;
  let Inst{11-8} = lo{3-0};
  let Inst{7-4} = value{3-0};
  let Inst{3-0} = hi{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUII_regs_L : BedrockForm<"BNDUII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, GPR64:$value),
    "bnduii.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<4> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b10;
  let Inst{17-12} = 0b000100;
  let Inst{11-8} = lo{3-0};
  let Inst{7-4} = value{3-0};
  let Inst{3-0} = hi{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUII_regs_Q : BedrockForm<"BNDUII", 5, (outs), (ins GPR64:$lo, GPR64:$hi, GPR64:$value),
    "bnduii.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<4> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b11;
  let Inst{17-12} = 0b000100;
  let Inst{11-8} = lo{3-0};
  let Inst{7-4} = value{3-0};
  let Inst{3-0} = hi{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUIX_reg_reg_ea_B : BedrockForm<"BNDUIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, mem_1:$value),
    "bnduix.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<7> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010000;
  let Inst{19-18} = 0b00;
  let Inst{17-15} = 0b101;
  let Inst{14-11} = lo{3-0};
  let Inst{10-7} = hi{3-0};
  let Inst{6-0} = value{6-0};
  let EALow = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUIX_reg_reg_ea_W : BedrockForm<"BNDUIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, mem_2:$value),
    "bnduix.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<7> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010000;
  let Inst{19-18} = 0b01;
  let Inst{17-15} = 0b101;
  let Inst{14-11} = lo{3-0};
  let Inst{10-7} = hi{3-0};
  let Inst{6-0} = value{6-0};
  let EALow = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUIX_reg_reg_ea_L : BedrockForm<"BNDUIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, mem_4:$value),
    "bnduix.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<7> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010000;
  let Inst{19-18} = 0b10;
  let Inst{17-15} = 0b101;
  let Inst{14-11} = lo{3-0};
  let Inst{10-7} = hi{3-0};
  let Inst{6-0} = value{6-0};
  let EALow = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUIX_reg_reg_ea_Q : BedrockForm<"BNDUIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, mem_8:$value),
    "bnduix.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<7> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010000;
  let Inst{19-18} = 0b11;
  let Inst{17-15} = 0b101;
  let Inst{14-11} = lo{3-0};
  let Inst{10-7} = hi{3-0};
  let Inst{6-0} = value{6-0};
  let EALow = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUIX_reg_reg_imm_B_I8 : BedrockForm<"BNDUIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i8_w8:$value),
    "bnduix.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001001;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUIX_reg_reg_imm_B_I16 : BedrockForm<"BNDUIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i16_w8:$value),
    "bnduix.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001001;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUIX_reg_reg_imm_B_I32 : BedrockForm<"BNDUIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i32_w8:$value),
    "bnduix.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001001;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUIX_reg_reg_imm_B_I64 : BedrockForm<"BNDUIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i64_w8:$value),
    "bnduix.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001001;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUIX_reg_reg_imm_W_I8 : BedrockForm<"BNDUIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i8_w16:$value),
    "bnduix.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001001;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUIX_reg_reg_imm_W_I16 : BedrockForm<"BNDUIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i16_w16:$value),
    "bnduix.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001001;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUIX_reg_reg_imm_W_I32 : BedrockForm<"BNDUIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i32_w16:$value),
    "bnduix.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001001;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUIX_reg_reg_imm_W_I64 : BedrockForm<"BNDUIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i64_w16:$value),
    "bnduix.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001001;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUIX_reg_reg_imm_L_I8 : BedrockForm<"BNDUIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i8_w32:$value),
    "bnduix.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001001;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUIX_reg_reg_imm_L_I16 : BedrockForm<"BNDUIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i16_w32:$value),
    "bnduix.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001001;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUIX_reg_reg_imm_L_I32 : BedrockForm<"BNDUIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i32_w32:$value),
    "bnduix.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001001;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUIX_reg_reg_imm_L_I64 : BedrockForm<"BNDUIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i64_w32:$value),
    "bnduix.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001001;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUIX_reg_reg_imm_Q_I8 : BedrockForm<"BNDUIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i8_w64:$value),
    "bnduix.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001001;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUIX_reg_reg_imm_Q_I16 : BedrockForm<"BNDUIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i16_w64:$value),
    "bnduix.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001001;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUIX_reg_reg_imm_Q_I32 : BedrockForm<"BNDUIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i32_w64:$value),
    "bnduix.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001001;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUIX_reg_reg_imm_Q_I64 : BedrockForm<"BNDUIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i64_w64:$value),
    "bnduix.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001001;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUIX_regs_B : BedrockForm<"BNDUIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, GPR64:$value),
    "bnduix.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<4> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b00;
  let Inst{17-12} = 0b000101;
  let Inst{11-8} = lo{3-0};
  let Inst{7-4} = value{3-0};
  let Inst{3-0} = hi{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUIX_regs_W : BedrockForm<"BNDUIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, GPR64:$value),
    "bnduix.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<4> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b01;
  let Inst{17-12} = 0b000101;
  let Inst{11-8} = lo{3-0};
  let Inst{7-4} = value{3-0};
  let Inst{3-0} = hi{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUIX_regs_L : BedrockForm<"BNDUIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, GPR64:$value),
    "bnduix.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<4> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b10;
  let Inst{17-12} = 0b000101;
  let Inst{11-8} = lo{3-0};
  let Inst{7-4} = value{3-0};
  let Inst{3-0} = hi{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUIX_regs_Q : BedrockForm<"BNDUIX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, GPR64:$value),
    "bnduix.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<4> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b11;
  let Inst{17-12} = 0b000101;
  let Inst{11-8} = lo{3-0};
  let Inst{7-4} = value{3-0};
  let Inst{3-0} = hi{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXI_reg_reg_ea_B : BedrockForm<"BNDUXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, mem_1:$value),
    "bnduxi.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<7> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010000;
  let Inst{19-18} = 0b00;
  let Inst{17-15} = 0b110;
  let Inst{14-11} = lo{3-0};
  let Inst{10-7} = hi{3-0};
  let Inst{6-0} = value{6-0};
  let EALow = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXI_reg_reg_ea_W : BedrockForm<"BNDUXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, mem_2:$value),
    "bnduxi.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<7> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010000;
  let Inst{19-18} = 0b01;
  let Inst{17-15} = 0b110;
  let Inst{14-11} = lo{3-0};
  let Inst{10-7} = hi{3-0};
  let Inst{6-0} = value{6-0};
  let EALow = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXI_reg_reg_ea_L : BedrockForm<"BNDUXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, mem_4:$value),
    "bnduxi.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<7> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010000;
  let Inst{19-18} = 0b10;
  let Inst{17-15} = 0b110;
  let Inst{14-11} = lo{3-0};
  let Inst{10-7} = hi{3-0};
  let Inst{6-0} = value{6-0};
  let EALow = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXI_reg_reg_ea_Q : BedrockForm<"BNDUXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, mem_8:$value),
    "bnduxi.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<7> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010000;
  let Inst{19-18} = 0b11;
  let Inst{17-15} = 0b110;
  let Inst{14-11} = lo{3-0};
  let Inst{10-7} = hi{3-0};
  let Inst{6-0} = value{6-0};
  let EALow = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXI_reg_reg_imm_B_I8 : BedrockForm<"BNDUXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i8_w8:$value),
    "bnduxi.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001010;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXI_reg_reg_imm_B_I16 : BedrockForm<"BNDUXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i16_w8:$value),
    "bnduxi.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001010;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXI_reg_reg_imm_B_I32 : BedrockForm<"BNDUXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i32_w8:$value),
    "bnduxi.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001010;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXI_reg_reg_imm_B_I64 : BedrockForm<"BNDUXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i64_w8:$value),
    "bnduxi.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001010;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXI_reg_reg_imm_W_I8 : BedrockForm<"BNDUXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i8_w16:$value),
    "bnduxi.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001010;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXI_reg_reg_imm_W_I16 : BedrockForm<"BNDUXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i16_w16:$value),
    "bnduxi.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001010;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXI_reg_reg_imm_W_I32 : BedrockForm<"BNDUXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i32_w16:$value),
    "bnduxi.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001010;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXI_reg_reg_imm_W_I64 : BedrockForm<"BNDUXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i64_w16:$value),
    "bnduxi.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001010;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXI_reg_reg_imm_L_I8 : BedrockForm<"BNDUXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i8_w32:$value),
    "bnduxi.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001010;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXI_reg_reg_imm_L_I16 : BedrockForm<"BNDUXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i16_w32:$value),
    "bnduxi.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001010;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXI_reg_reg_imm_L_I32 : BedrockForm<"BNDUXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i32_w32:$value),
    "bnduxi.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001010;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXI_reg_reg_imm_L_I64 : BedrockForm<"BNDUXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i64_w32:$value),
    "bnduxi.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001010;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXI_reg_reg_imm_Q_I8 : BedrockForm<"BNDUXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i8_w64:$value),
    "bnduxi.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001010;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXI_reg_reg_imm_Q_I16 : BedrockForm<"BNDUXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i16_w64:$value),
    "bnduxi.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001010;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXI_reg_reg_imm_Q_I32 : BedrockForm<"BNDUXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i32_w64:$value),
    "bnduxi.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001010;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXI_reg_reg_imm_Q_I64 : BedrockForm<"BNDUXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i64_w64:$value),
    "bnduxi.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001010;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXI_regs_B : BedrockForm<"BNDUXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, GPR64:$value),
    "bnduxi.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<4> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b00;
  let Inst{17-12} = 0b000110;
  let Inst{11-8} = lo{3-0};
  let Inst{7-4} = value{3-0};
  let Inst{3-0} = hi{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXI_regs_W : BedrockForm<"BNDUXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, GPR64:$value),
    "bnduxi.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<4> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b01;
  let Inst{17-12} = 0b000110;
  let Inst{11-8} = lo{3-0};
  let Inst{7-4} = value{3-0};
  let Inst{3-0} = hi{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXI_regs_L : BedrockForm<"BNDUXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, GPR64:$value),
    "bnduxi.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<4> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b10;
  let Inst{17-12} = 0b000110;
  let Inst{11-8} = lo{3-0};
  let Inst{7-4} = value{3-0};
  let Inst{3-0} = hi{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXI_regs_Q : BedrockForm<"BNDUXI", 5, (outs), (ins GPR64:$lo, GPR64:$hi, GPR64:$value),
    "bnduxi.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<4> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b11;
  let Inst{17-12} = 0b000110;
  let Inst{11-8} = lo{3-0};
  let Inst{7-4} = value{3-0};
  let Inst{3-0} = hi{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXX_reg_reg_ea_B : BedrockForm<"BNDUXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, mem_1:$value),
    "bnduxx.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<7> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010000;
  let Inst{19-18} = 0b00;
  let Inst{17-15} = 0b111;
  let Inst{14-11} = lo{3-0};
  let Inst{10-7} = hi{3-0};
  let Inst{6-0} = value{6-0};
  let EALow = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXX_reg_reg_ea_W : BedrockForm<"BNDUXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, mem_2:$value),
    "bnduxx.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<7> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010000;
  let Inst{19-18} = 0b01;
  let Inst{17-15} = 0b111;
  let Inst{14-11} = lo{3-0};
  let Inst{10-7} = hi{3-0};
  let Inst{6-0} = value{6-0};
  let EALow = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXX_reg_reg_ea_L : BedrockForm<"BNDUXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, mem_4:$value),
    "bnduxx.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<7> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010000;
  let Inst{19-18} = 0b10;
  let Inst{17-15} = 0b111;
  let Inst{14-11} = lo{3-0};
  let Inst{10-7} = hi{3-0};
  let Inst{6-0} = value{6-0};
  let EALow = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXX_reg_reg_ea_Q : BedrockForm<"BNDUXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, mem_8:$value),
    "bnduxx.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<7> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010000;
  let Inst{19-18} = 0b11;
  let Inst{17-15} = 0b111;
  let Inst{14-11} = lo{3-0};
  let Inst{10-7} = hi{3-0};
  let Inst{6-0} = value{6-0};
  let EALow = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXX_reg_reg_imm_B_I8 : BedrockForm<"BNDUXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i8_w8:$value),
    "bnduxx.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001011;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXX_reg_reg_imm_B_I16 : BedrockForm<"BNDUXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i16_w8:$value),
    "bnduxx.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001011;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXX_reg_reg_imm_B_I32 : BedrockForm<"BNDUXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i32_w8:$value),
    "bnduxx.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001011;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXX_reg_reg_imm_B_I64 : BedrockForm<"BNDUXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i64_w8:$value),
    "bnduxx.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001011;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXX_reg_reg_imm_W_I8 : BedrockForm<"BNDUXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i8_w16:$value),
    "bnduxx.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001011;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXX_reg_reg_imm_W_I16 : BedrockForm<"BNDUXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i16_w16:$value),
    "bnduxx.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001011;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXX_reg_reg_imm_W_I32 : BedrockForm<"BNDUXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i32_w16:$value),
    "bnduxx.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001011;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXX_reg_reg_imm_W_I64 : BedrockForm<"BNDUXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i64_w16:$value),
    "bnduxx.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001011;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXX_reg_reg_imm_L_I8 : BedrockForm<"BNDUXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i8_w32:$value),
    "bnduxx.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001011;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXX_reg_reg_imm_L_I16 : BedrockForm<"BNDUXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i16_w32:$value),
    "bnduxx.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001011;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXX_reg_reg_imm_L_I32 : BedrockForm<"BNDUXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i32_w32:$value),
    "bnduxx.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001011;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXX_reg_reg_imm_L_I64 : BedrockForm<"BNDUXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i64_w32:$value),
    "bnduxx.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001011;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXX_reg_reg_imm_Q_I8 : BedrockForm<"BNDUXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i8_w64:$value),
    "bnduxx.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001011;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXX_reg_reg_imm_Q_I16 : BedrockForm<"BNDUXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i16_w64:$value),
    "bnduxx.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001011;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXX_reg_reg_imm_Q_I32 : BedrockForm<"BNDUXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i32_w64:$value),
    "bnduxx.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001011;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXX_reg_reg_imm_Q_I64 : BedrockForm<"BNDUXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, imm_i64_w64:$value),
    "bnduxx.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001011;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = lo{3-0};
  let Inst{5-2} = hi{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXX_regs_B : BedrockForm<"BNDUXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, GPR64:$value),
    "bnduxx.b\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<4> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b00;
  let Inst{17-12} = 0b000111;
  let Inst{11-8} = lo{3-0};
  let Inst{7-4} = value{3-0};
  let Inst{3-0} = hi{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXX_regs_W : BedrockForm<"BNDUXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, GPR64:$value),
    "bnduxx.w\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<4> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b01;
  let Inst{17-12} = 0b000111;
  let Inst{11-8} = lo{3-0};
  let Inst{7-4} = value{3-0};
  let Inst{3-0} = hi{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXX_regs_L : BedrockForm<"BNDUXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, GPR64:$value),
    "bnduxx.l\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<4> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b10;
  let Inst{17-12} = 0b000111;
  let Inst{11-8} = lo{3-0};
  let Inst{7-4} = value{3-0};
  let Inst{3-0} = hi{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BNDUXX_regs_Q : BedrockForm<"BNDUXX", 5, (outs), (ins GPR64:$lo, GPR64:$hi, GPR64:$value),
    "bnduxx.q\t$lo, $value, $hi", ""> {
  bits<4> lo;
  bits<4> hi;
  bits<4> value;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b11;
  let Inst{17-12} = 0b000111;
  let Inst{11-8} = lo{3-0};
  let Inst{7-4} = value{3-0};
  let Inst{3-0} = hi{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BSET_imm_ea : BedrockForm<"BSET", 4, (outs), (ins uimm6:$bit_operand, mem_8:$dst),
    "bset\t$bit_operand, $dst", ""> {
  bits<6> bit_operand;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-13} = 0b1111011100010;
  let Inst{12-7} = bit_operand{5-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BSET_imm_reg : BedrockForm<"BSET", 4, (outs GPR64:$dst), (ins uimm6:$bit_operand, GPR64:$dst_in),
    "bset\t$bit_operand, $dst", "$dst = $dst_in"> {
  bits<6> bit_operand;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-10} = 0b1111011001101010;
  let Inst{9-6} = dst{3-0};
  let Inst{5-0} = bit_operand{5-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BSET_reg_ea : BedrockForm<"BSET", 4, (outs), (ins GPR64:$bit_operand, mem_8:$dst),
    "bset\t$bit_operand, $dst", ""> {
  bits<4> bit_operand;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-11} = 0b111100110000010;
  let Inst{10-7} = bit_operand{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BSET_reg_reg : BedrockForm<"BSET", 3, (outs GPR64:$dst), (ins GPR64:$bit_operand, GPR64:$dst_in),
    "bset\t$bit_operand, $dst", "$dst = $dst_in"> {
  bits<4> bit_operand;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-8} = 0b1000000010;
  let Inst{7-4} = bit_operand{3-0};
  let Inst{3-0} = dst{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BTEST_imm_ea : BedrockForm<"BTEST", 4, (outs), (ins uimm6:$bit_operand, mem_8:$value),
    "btest\t$bit_operand, $value", ""> {
  bits<6> bit_operand;
  bits<7> value;
  let Inst{31-30} = 0b11;
  let Inst{25-13} = 0b1111011100011;
  let Inst{12-7} = bit_operand{5-0};
  let Inst{6-0} = value{6-0};
  let EALow = 1;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BTEST_imm_imm_I8 : BedrockForm<"BTEST", 5, (outs), (ins uimm6:$bit_operand, imm_i8_w64:$value),
    "btest\t$bit_operand, $value", ""> {
  bits<6> bit_operand;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101001;
  let Inst{7-2} = bit_operand{5-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BTEST_imm_imm_I16 : BedrockForm<"BTEST", 5, (outs), (ins uimm6:$bit_operand, imm_i16_w64:$value),
    "btest\t$bit_operand, $value", ""> {
  bits<6> bit_operand;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101001;
  let Inst{7-2} = bit_operand{5-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BTEST_imm_imm_I32 : BedrockForm<"BTEST", 5, (outs), (ins uimm6:$bit_operand, imm_i32_w64:$value),
    "btest\t$bit_operand, $value", ""> {
  bits<6> bit_operand;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101001;
  let Inst{7-2} = bit_operand{5-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BTEST_imm_imm_I64 : BedrockForm<"BTEST", 5, (outs), (ins uimm6:$bit_operand, imm_i64_w64:$value),
    "btest\t$bit_operand, $value", ""> {
  bits<6> bit_operand;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101001;
  let Inst{7-2} = bit_operand{5-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BTEST_imm_reg : BedrockForm<"BTEST", 4, (outs), (ins uimm6:$bit_operand, GPR64:$value),
    "btest\t$bit_operand, $value", ""> {
  bits<6> bit_operand;
  bits<4> value;
  let Inst{31-30} = 0b11;
  let Inst{25-10} = 0b1111011001101011;
  let Inst{9-6} = value{3-0};
  let Inst{5-0} = bit_operand{5-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BTEST_reg_ea : BedrockForm<"BTEST", 4, (outs), (ins GPR64:$bit_operand, mem_8:$value),
    "btest\t$bit_operand, $value", ""> {
  bits<4> bit_operand;
  bits<7> value;
  let Inst{31-30} = 0b11;
  let Inst{25-11} = 0b111100110000011;
  let Inst{10-7} = bit_operand{3-0};
  let Inst{6-0} = value{6-0};
  let EALow = 1;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def BTEST_reg_imm_I8 : BedrockForm<"BTEST", 5, (outs), (ins GPR64:$bit_operand, imm_i8_w64:$value),
    "btest\t$bit_operand, $value", ""> {
  bits<4> bit_operand;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011000;
  let Inst{5-2} = bit_operand{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BTEST_reg_imm_I16 : BedrockForm<"BTEST", 5, (outs), (ins GPR64:$bit_operand, imm_i16_w64:$value),
    "btest\t$bit_operand, $value", ""> {
  bits<4> bit_operand;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011000;
  let Inst{5-2} = bit_operand{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BTEST_reg_imm_I32 : BedrockForm<"BTEST", 5, (outs), (ins GPR64:$bit_operand, imm_i32_w64:$value),
    "btest\t$bit_operand, $value", ""> {
  bits<4> bit_operand;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011000;
  let Inst{5-2} = bit_operand{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BTEST_reg_imm_I64 : BedrockForm<"BTEST", 5, (outs), (ins GPR64:$bit_operand, imm_i64_w64:$value),
    "btest\t$bit_operand, $value", ""> {
  bits<4> bit_operand;
  bits<0> value;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011000;
  let Inst{5-2} = bit_operand{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def BTEST_reg_reg : BedrockForm<"BTEST", 3, (outs), (ins GPR64:$bit_operand, GPR64:$value),
    "btest\t$bit_operand, $value", ""> {
  bits<4> bit_operand;
  bits<4> value;
  let Inst{23-22} = 0b11;
  let Inst{17-8} = 0b1000000011;
  let Inst{7-4} = bit_operand{3-0};
  let Inst{3-0} = value{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CALL_ea : BedrockForm<"CALL", 3, (outs), (ins mem_8:$target),
    "call\t$target", ""> {
  bits<7> target;
  let Inst{23-22} = 0b11;
  let Inst{17-7} = 0b11101000010;
  let Inst{6-0} = target{6-0};
  let EALow = 0;
  let Defs = [SP];
  let Uses = [SP];
  let mayLoad = 1;
  let mayStore = 1;
  let isCall = 1;
}

def CALL_reg : BedrockForm<"CALL", 3, (outs), (ins GPR64:$target),
    "call\t$target", ""> {
  bits<4> target;
  let Inst{23-22} = 0b11;
  let Inst{17-4} = 0b11101101000010;
  let Inst{3-0} = target{3-0};
  let Defs = [SP];
  let Uses = [SP];
  let mayStore = 1;
  let isCall = 1;
}

def CALL_rel_I16 : BedrockForm<"CALL", 3, (outs), (ins rel_i16:$target),
    "call\t$target", ""> {
  bits<0> target;
  let Inst{23-22} = 0b11;
  let Inst{17-1} = 0b11101111000000001;
  let Inst{0} = 0b0;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let Defs = [SP];
  let Uses = [SP];
  let mayStore = 1;
  let isCall = 1;
}

def CALL_rel_I32 : BedrockForm<"CALL", 3, (outs), (ins rel_i32:$target),
    "call\t$target", ""> {
  bits<0> target;
  let Inst{23-22} = 0b11;
  let Inst{17-1} = 0b11101111000000001;
  let Inst{0} = 0b1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let Defs = [SP];
  let Uses = [SP];
  let mayStore = 1;
  let isCall = 1;
}

def CALLcc_ea : BedrockForm<"CALLcc", 4, (outs), (ins cc_fffc:$cc, mem_8:$target),
    "call${cc}\t$target", ""> {
  bits<4> cc;
  bits<7> target;
  let Inst{31-30} = 0b11;
  let Inst{25-11} = 0b111101100010000;
  let Inst{10-7} = cc{3-0};
  let Inst{6-0} = target{6-0};
  let EALow = 1;
  let Defs = [SP];
  let Uses = [SP, FLAGS];
  let mayLoad = 1;
  let mayStore = 1;
  let isCall = 1;
}

def CALLcc_reg : BedrockForm<"CALLcc", 4, (outs), (ins cc_fffc:$cc, GPR64:$target),
    "call${cc}\t$target", ""> {
  bits<4> cc;
  bits<4> target;
  let Inst{31-30} = 0b11;
  let Inst{25-8} = 0b111101100110000000;
  let Inst{7-4} = cc{3-0};
  let Inst{3-0} = target{3-0};
  let Defs = [SP];
  let Uses = [SP, FLAGS];
  let mayStore = 1;
  let isCall = 1;
}

def CALLcc_rel_I16 : BedrockForm<"CALLcc", 3, (outs), (ins cc_fffc:$cc, rel_i16:$target),
    "call${cc}\t$target", ""> {
  bits<4> cc;
  bits<0> target;
  let Inst{23-22} = 0b11;
  let Inst{17-5} = 0b1110111000000;
  let Inst{4} = 0b0;
  let Inst{3-0} = cc{3-0};
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let Defs = [SP];
  let Uses = [SP, FLAGS];
  let mayStore = 1;
  let isCall = 1;
}

def CALLcc_rel_I32 : BedrockForm<"CALLcc", 3, (outs), (ins cc_fffc:$cc, rel_i32:$target),
    "call${cc}\t$target", ""> {
  bits<4> cc;
  bits<0> target;
  let Inst{23-22} = 0b11;
  let Inst{17-5} = 0b1110111000000;
  let Inst{4} = 0b1;
  let Inst{3-0} = cc{3-0};
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let Defs = [SP];
  let Uses = [SP, FLAGS];
  let mayStore = 1;
  let isCall = 1;
}

def CLMULH_ea_reg : BedrockForm<"CLMULH", 4, (outs GPR64:$dst), (ins mem_8:$src, GPR64:$dst_in),
    "clmulh.q\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-11} = 0b111100101011011;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CLMULH_imm_reg_I8 : BedrockForm<"CLMULH", 5, (outs GPR64:$dst), (ins imm_i8_w64:$src, GPR64:$dst_in),
    "clmulh.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011001;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CLMULH_imm_reg_I16 : BedrockForm<"CLMULH", 5, (outs GPR64:$dst), (ins imm_i16_w64:$src, GPR64:$dst_in),
    "clmulh.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011001;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def CLMULH_imm_reg_I32 : BedrockForm<"CLMULH", 5, (outs GPR64:$dst), (ins imm_i32_w64:$src, GPR64:$dst_in),
    "clmulh.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011001;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def CLMULH_imm_reg_I64 : BedrockForm<"CLMULH", 5, (outs GPR64:$dst), (ins imm_i64_w64:$src, GPR64:$dst_in),
    "clmulh.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011001;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def CLMULH_reg_reg : BedrockForm<"CLMULH", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "clmulh.q\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-8} = 0b1001011011;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def CLMUL_ea_reg_B : BedrockForm<"CLMUL", 4, (outs GPR64:$dst), (ins mem_1:$src, GPR64:$dst_in),
    "clmul.b\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001010;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b010;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CLMUL_ea_reg_W : BedrockForm<"CLMUL", 4, (outs GPR64:$dst), (ins mem_2:$src, GPR64:$dst_in),
    "clmul.w\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001010;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b010;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CLMUL_ea_reg_L : BedrockForm<"CLMUL", 4, (outs GPR64:$dst), (ins mem_4:$src, GPR64:$dst_in),
    "clmul.l\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001010;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b010;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CLMUL_ea_reg_Q : BedrockForm<"CLMUL", 4, (outs GPR64:$dst), (ins mem_8:$src, GPR64:$dst_in),
    "clmul.q\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001010;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b010;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CLMUL_imm_reg_B_I8 : BedrockForm<"CLMUL", 5, (outs GPR64:$dst), (ins imm_i8_w8:$src, GPR64:$dst_in),
    "clmul.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101010;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CLMUL_imm_reg_B_I16 : BedrockForm<"CLMUL", 5, (outs GPR64:$dst), (ins imm_i16_w8:$src, GPR64:$dst_in),
    "clmul.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101010;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def CLMUL_imm_reg_B_I32 : BedrockForm<"CLMUL", 5, (outs GPR64:$dst), (ins imm_i32_w8:$src, GPR64:$dst_in),
    "clmul.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101010;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def CLMUL_imm_reg_B_I64 : BedrockForm<"CLMUL", 5, (outs GPR64:$dst), (ins imm_i64_w8:$src, GPR64:$dst_in),
    "clmul.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101010;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def CLMUL_imm_reg_W_I8 : BedrockForm<"CLMUL", 5, (outs GPR64:$dst), (ins imm_i8_w16:$src, GPR64:$dst_in),
    "clmul.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101010;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CLMUL_imm_reg_W_I16 : BedrockForm<"CLMUL", 5, (outs GPR64:$dst), (ins imm_i16_w16:$src, GPR64:$dst_in),
    "clmul.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101010;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def CLMUL_imm_reg_W_I32 : BedrockForm<"CLMUL", 5, (outs GPR64:$dst), (ins imm_i32_w16:$src, GPR64:$dst_in),
    "clmul.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101010;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def CLMUL_imm_reg_W_I64 : BedrockForm<"CLMUL", 5, (outs GPR64:$dst), (ins imm_i64_w16:$src, GPR64:$dst_in),
    "clmul.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101010;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def CLMUL_imm_reg_L_I8 : BedrockForm<"CLMUL", 5, (outs GPR64:$dst), (ins imm_i8_w32:$src, GPR64:$dst_in),
    "clmul.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101010;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CLMUL_imm_reg_L_I16 : BedrockForm<"CLMUL", 5, (outs GPR64:$dst), (ins imm_i16_w32:$src, GPR64:$dst_in),
    "clmul.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101010;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def CLMUL_imm_reg_L_I32 : BedrockForm<"CLMUL", 5, (outs GPR64:$dst), (ins imm_i32_w32:$src, GPR64:$dst_in),
    "clmul.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101010;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def CLMUL_imm_reg_L_I64 : BedrockForm<"CLMUL", 5, (outs GPR64:$dst), (ins imm_i64_w32:$src, GPR64:$dst_in),
    "clmul.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101010;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def CLMUL_imm_reg_Q_I8 : BedrockForm<"CLMUL", 5, (outs GPR64:$dst), (ins imm_i8_w64:$src, GPR64:$dst_in),
    "clmul.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101010;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CLMUL_imm_reg_Q_I16 : BedrockForm<"CLMUL", 5, (outs GPR64:$dst), (ins imm_i16_w64:$src, GPR64:$dst_in),
    "clmul.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101010;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def CLMUL_imm_reg_Q_I32 : BedrockForm<"CLMUL", 5, (outs GPR64:$dst), (ins imm_i32_w64:$src, GPR64:$dst_in),
    "clmul.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101010;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def CLMUL_imm_reg_Q_I64 : BedrockForm<"CLMUL", 5, (outs GPR64:$dst), (ins imm_i64_w64:$src, GPR64:$dst_in),
    "clmul.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101010;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def CLMUL_reg_reg_B : BedrockForm<"CLMUL", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "clmul.b\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10010;
  let Inst{12-11} = 0b00;
  let Inst{10-8} = 0b010;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def CLMUL_reg_reg_W : BedrockForm<"CLMUL", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "clmul.w\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10010;
  let Inst{12-11} = 0b01;
  let Inst{10-8} = 0b010;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def CLMUL_reg_reg_L : BedrockForm<"CLMUL", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "clmul.l\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10010;
  let Inst{12-11} = 0b10;
  let Inst{10-8} = 0b010;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def CLMUL_reg_reg_Q : BedrockForm<"CLMUL", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "clmul.q\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10010;
  let Inst{12-11} = 0b11;
  let Inst{10-8} = 0b010;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def CLRLINK_clrlink : BedrockForm<"CLRLINK", 2, (outs), (ins),
    "clrlink", ""> {
  let Inst{15-0} = 0b1001110000000000;
  let hasSideEffects = 1;
}

def CLR_ea_B : BedrockForm<"CLR", 3, (outs), (ins mem_1:$dst),
    "clr.b\t$dst", ""> {
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b00;
  let Inst{10-7} = 0b0111;
  let Inst{6-0} = dst{6-0};
  let EALow = 0;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CLR_ea_W : BedrockForm<"CLR", 3, (outs), (ins mem_2:$dst),
    "clr.w\t$dst", ""> {
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b01;
  let Inst{10-7} = 0b0111;
  let Inst{6-0} = dst{6-0};
  let EALow = 0;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CLR_ea_L : BedrockForm<"CLR", 3, (outs), (ins mem_4:$dst),
    "clr.l\t$dst", ""> {
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b10;
  let Inst{10-7} = 0b0111;
  let Inst{6-0} = dst{6-0};
  let EALow = 0;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CLR_ea_Q : BedrockForm<"CLR", 3, (outs), (ins mem_8:$dst),
    "clr.q\t$dst", ""> {
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b11;
  let Inst{10-7} = 0b0111;
  let Inst{6-0} = dst{6-0};
  let EALow = 0;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CLR_reg_l : BedrockForm<"CLR", 2, (outs GPR64:$dst), (ins),
    "clr.l\t$dst", ""> {
  bits<4> dst;
  let Inst{15-4} = 0b101011000000;
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def CLR_reg_q : BedrockForm<"CLR", 1, (outs GPR64:$dst), (ins),
    "clr.q\t$dst", ""> {
  bits<4> dst;
  let Inst{7-4} = 0b0111;
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def CLS_ea_reg_B : BedrockForm<"CLS", 4, (outs GPR64:$dst), (ins mem_1:$src),
    "cls.b\t$src, $dst", ""> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001010;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b100;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CLS_ea_reg_W : BedrockForm<"CLS", 4, (outs GPR64:$dst), (ins mem_2:$src),
    "cls.w\t$src, $dst", ""> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001010;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b100;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CLS_ea_reg_L : BedrockForm<"CLS", 4, (outs GPR64:$dst), (ins mem_4:$src),
    "cls.l\t$src, $dst", ""> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001010;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b100;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CLS_ea_reg_Q : BedrockForm<"CLS", 4, (outs GPR64:$dst), (ins mem_8:$src),
    "cls.q\t$src, $dst", ""> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001010;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b100;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CLS_imm_reg_B_I8 : BedrockForm<"CLS", 5, (outs GPR64:$dst), (ins imm_i8_w8:$src),
    "cls.b\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101011;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CLS_imm_reg_B_I16 : BedrockForm<"CLS", 5, (outs GPR64:$dst), (ins imm_i16_w8:$src),
    "cls.b\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101011;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def CLS_imm_reg_B_I32 : BedrockForm<"CLS", 5, (outs GPR64:$dst), (ins imm_i32_w8:$src),
    "cls.b\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101011;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def CLS_imm_reg_B_I64 : BedrockForm<"CLS", 5, (outs GPR64:$dst), (ins imm_i64_w8:$src),
    "cls.b\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101011;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def CLS_imm_reg_W_I8 : BedrockForm<"CLS", 5, (outs GPR64:$dst), (ins imm_i8_w16:$src),
    "cls.w\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101011;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CLS_imm_reg_W_I16 : BedrockForm<"CLS", 5, (outs GPR64:$dst), (ins imm_i16_w16:$src),
    "cls.w\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101011;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def CLS_imm_reg_W_I32 : BedrockForm<"CLS", 5, (outs GPR64:$dst), (ins imm_i32_w16:$src),
    "cls.w\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101011;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def CLS_imm_reg_W_I64 : BedrockForm<"CLS", 5, (outs GPR64:$dst), (ins imm_i64_w16:$src),
    "cls.w\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101011;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def CLS_imm_reg_L_I8 : BedrockForm<"CLS", 5, (outs GPR64:$dst), (ins imm_i8_w32:$src),
    "cls.l\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101011;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CLS_imm_reg_L_I16 : BedrockForm<"CLS", 5, (outs GPR64:$dst), (ins imm_i16_w32:$src),
    "cls.l\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101011;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def CLS_imm_reg_L_I32 : BedrockForm<"CLS", 5, (outs GPR64:$dst), (ins imm_i32_w32:$src),
    "cls.l\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101011;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def CLS_imm_reg_L_I64 : BedrockForm<"CLS", 5, (outs GPR64:$dst), (ins imm_i64_w32:$src),
    "cls.l\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101011;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def CLS_imm_reg_Q_I8 : BedrockForm<"CLS", 5, (outs GPR64:$dst), (ins imm_i8_w64:$src),
    "cls.q\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101011;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CLS_imm_reg_Q_I16 : BedrockForm<"CLS", 5, (outs GPR64:$dst), (ins imm_i16_w64:$src),
    "cls.q\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101011;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def CLS_imm_reg_Q_I32 : BedrockForm<"CLS", 5, (outs GPR64:$dst), (ins imm_i32_w64:$src),
    "cls.q\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101011;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def CLS_imm_reg_Q_I64 : BedrockForm<"CLS", 5, (outs GPR64:$dst), (ins imm_i64_w64:$src),
    "cls.q\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101011;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def CLS_reg_reg_B : BedrockForm<"CLS", 3, (outs GPR64:$dst), (ins GPR64:$src),
    "cls.b\t$src, $dst", ""> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10010;
  let Inst{12-11} = 0b00;
  let Inst{10-8} = 0b100;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def CLS_reg_reg_W : BedrockForm<"CLS", 3, (outs GPR64:$dst), (ins GPR64:$src),
    "cls.w\t$src, $dst", ""> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10010;
  let Inst{12-11} = 0b01;
  let Inst{10-8} = 0b100;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def CLS_reg_reg_L : BedrockForm<"CLS", 3, (outs GPR64:$dst), (ins GPR64:$src),
    "cls.l\t$src, $dst", ""> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10010;
  let Inst{12-11} = 0b10;
  let Inst{10-8} = 0b100;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def CLS_reg_reg_Q : BedrockForm<"CLS", 3, (outs GPR64:$dst), (ins GPR64:$src),
    "cls.q\t$src, $dst", ""> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10010;
  let Inst{12-11} = 0b11;
  let Inst{10-8} = 0b100;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def CLZ_ea_reg_B : BedrockForm<"CLZ", 4, (outs GPR64:$dst), (ins mem_1:$src),
    "clz.b\t$src, $dst", ""> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001010;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b101;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CLZ_ea_reg_W : BedrockForm<"CLZ", 4, (outs GPR64:$dst), (ins mem_2:$src),
    "clz.w\t$src, $dst", ""> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001010;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b101;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CLZ_ea_reg_L : BedrockForm<"CLZ", 4, (outs GPR64:$dst), (ins mem_4:$src),
    "clz.l\t$src, $dst", ""> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001010;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b101;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CLZ_ea_reg_Q : BedrockForm<"CLZ", 4, (outs GPR64:$dst), (ins mem_8:$src),
    "clz.q\t$src, $dst", ""> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001010;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b101;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CLZ_imm_reg_B_I8 : BedrockForm<"CLZ", 5, (outs GPR64:$dst), (ins imm_i8_w8:$src),
    "clz.b\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101100;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CLZ_imm_reg_B_I16 : BedrockForm<"CLZ", 5, (outs GPR64:$dst), (ins imm_i16_w8:$src),
    "clz.b\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101100;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def CLZ_imm_reg_B_I32 : BedrockForm<"CLZ", 5, (outs GPR64:$dst), (ins imm_i32_w8:$src),
    "clz.b\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101100;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def CLZ_imm_reg_B_I64 : BedrockForm<"CLZ", 5, (outs GPR64:$dst), (ins imm_i64_w8:$src),
    "clz.b\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101100;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def CLZ_imm_reg_W_I8 : BedrockForm<"CLZ", 5, (outs GPR64:$dst), (ins imm_i8_w16:$src),
    "clz.w\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101100;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CLZ_imm_reg_W_I16 : BedrockForm<"CLZ", 5, (outs GPR64:$dst), (ins imm_i16_w16:$src),
    "clz.w\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101100;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def CLZ_imm_reg_W_I32 : BedrockForm<"CLZ", 5, (outs GPR64:$dst), (ins imm_i32_w16:$src),
    "clz.w\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101100;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def CLZ_imm_reg_W_I64 : BedrockForm<"CLZ", 5, (outs GPR64:$dst), (ins imm_i64_w16:$src),
    "clz.w\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101100;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def CLZ_imm_reg_L_I8 : BedrockForm<"CLZ", 5, (outs GPR64:$dst), (ins imm_i8_w32:$src),
    "clz.l\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101100;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CLZ_imm_reg_L_I16 : BedrockForm<"CLZ", 5, (outs GPR64:$dst), (ins imm_i16_w32:$src),
    "clz.l\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101100;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def CLZ_imm_reg_L_I32 : BedrockForm<"CLZ", 5, (outs GPR64:$dst), (ins imm_i32_w32:$src),
    "clz.l\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101100;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def CLZ_imm_reg_L_I64 : BedrockForm<"CLZ", 5, (outs GPR64:$dst), (ins imm_i64_w32:$src),
    "clz.l\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101100;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def CLZ_imm_reg_Q_I8 : BedrockForm<"CLZ", 5, (outs GPR64:$dst), (ins imm_i8_w64:$src),
    "clz.q\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101100;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CLZ_imm_reg_Q_I16 : BedrockForm<"CLZ", 5, (outs GPR64:$dst), (ins imm_i16_w64:$src),
    "clz.q\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101100;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def CLZ_imm_reg_Q_I32 : BedrockForm<"CLZ", 5, (outs GPR64:$dst), (ins imm_i32_w64:$src),
    "clz.q\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101100;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def CLZ_imm_reg_Q_I64 : BedrockForm<"CLZ", 5, (outs GPR64:$dst), (ins imm_i64_w64:$src),
    "clz.q\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101100;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def CLZ_reg_reg_B : BedrockForm<"CLZ", 3, (outs GPR64:$dst), (ins GPR64:$src),
    "clz.b\t$src, $dst", ""> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10010;
  let Inst{12-11} = 0b00;
  let Inst{10-8} = 0b101;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def CLZ_reg_reg_W : BedrockForm<"CLZ", 3, (outs GPR64:$dst), (ins GPR64:$src),
    "clz.w\t$src, $dst", ""> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10010;
  let Inst{12-11} = 0b01;
  let Inst{10-8} = 0b101;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def CLZ_reg_reg_L : BedrockForm<"CLZ", 3, (outs GPR64:$dst), (ins GPR64:$src),
    "clz.l\t$src, $dst", ""> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10010;
  let Inst{12-11} = 0b10;
  let Inst{10-8} = 0b101;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def CLZ_reg_reg_Q : BedrockForm<"CLZ", 3, (outs GPR64:$dst), (ins GPR64:$src),
    "clz.q\t$src, $dst", ""> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10010;
  let Inst{12-11} = 0b11;
  let Inst{10-8} = 0b101;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def CMPJcc_regs_B_I8 : BedrockForm<"CMPJcc", 4, (outs), (ins cc_fffc:$cc, GPR64:$rhs, GPR64:$lhs, rel_i8:$target),
    "cmpj${cc}.b\t$rhs, $lhs, $target", ""> {
  bits<4> cc;
  bits<4> rhs;
  bits<4> lhs;
  bits<0> target;
  let Inst{31-30} = 0b11;
  let Inst{25-15} = 0b11110100000;
  let Inst{14} = 0b0;
  let Inst{13-12} = 0b00;
  let Inst{11-8} = cc{3-0};
  let Inst{7-4} = rhs{3-0};
  let Inst{3-0} = lhs{3-0};
  let Payload0 = 3;
  let Payload0Bytes = 1;
  let isBranch = 1;
  let isTerminator = 1;
}

def CMPJcc_regs_B_I16 : BedrockForm<"CMPJcc", 4, (outs), (ins cc_fffc:$cc, GPR64:$rhs, GPR64:$lhs, rel_i16:$target),
    "cmpj${cc}.b\t$rhs, $lhs, $target", ""> {
  bits<4> cc;
  bits<4> rhs;
  bits<4> lhs;
  bits<0> target;
  let Inst{31-30} = 0b11;
  let Inst{25-15} = 0b11110100000;
  let Inst{14} = 0b1;
  let Inst{13-12} = 0b00;
  let Inst{11-8} = cc{3-0};
  let Inst{7-4} = rhs{3-0};
  let Inst{3-0} = lhs{3-0};
  let Payload0 = 3;
  let Payload0Bytes = 2;
  let isBranch = 1;
  let isTerminator = 1;
}

def CMPJcc_regs_W_I8 : BedrockForm<"CMPJcc", 4, (outs), (ins cc_fffc:$cc, GPR64:$rhs, GPR64:$lhs, rel_i8:$target),
    "cmpj${cc}.w\t$rhs, $lhs, $target", ""> {
  bits<4> cc;
  bits<4> rhs;
  bits<4> lhs;
  bits<0> target;
  let Inst{31-30} = 0b11;
  let Inst{25-15} = 0b11110100000;
  let Inst{14} = 0b0;
  let Inst{13-12} = 0b01;
  let Inst{11-8} = cc{3-0};
  let Inst{7-4} = rhs{3-0};
  let Inst{3-0} = lhs{3-0};
  let Payload0 = 3;
  let Payload0Bytes = 1;
  let isBranch = 1;
  let isTerminator = 1;
}

def CMPJcc_regs_W_I16 : BedrockForm<"CMPJcc", 4, (outs), (ins cc_fffc:$cc, GPR64:$rhs, GPR64:$lhs, rel_i16:$target),
    "cmpj${cc}.w\t$rhs, $lhs, $target", ""> {
  bits<4> cc;
  bits<4> rhs;
  bits<4> lhs;
  bits<0> target;
  let Inst{31-30} = 0b11;
  let Inst{25-15} = 0b11110100000;
  let Inst{14} = 0b1;
  let Inst{13-12} = 0b01;
  let Inst{11-8} = cc{3-0};
  let Inst{7-4} = rhs{3-0};
  let Inst{3-0} = lhs{3-0};
  let Payload0 = 3;
  let Payload0Bytes = 2;
  let isBranch = 1;
  let isTerminator = 1;
}

def CMPJcc_regs_L_I8 : BedrockForm<"CMPJcc", 4, (outs), (ins cc_fffc:$cc, GPR64:$rhs, GPR64:$lhs, rel_i8:$target),
    "cmpj${cc}.l\t$rhs, $lhs, $target", ""> {
  bits<4> cc;
  bits<4> rhs;
  bits<4> lhs;
  bits<0> target;
  let Inst{31-30} = 0b11;
  let Inst{25-15} = 0b11110100000;
  let Inst{14} = 0b0;
  let Inst{13-12} = 0b10;
  let Inst{11-8} = cc{3-0};
  let Inst{7-4} = rhs{3-0};
  let Inst{3-0} = lhs{3-0};
  let Payload0 = 3;
  let Payload0Bytes = 1;
  let isBranch = 1;
  let isTerminator = 1;
}

def CMPJcc_regs_L_I16 : BedrockForm<"CMPJcc", 4, (outs), (ins cc_fffc:$cc, GPR64:$rhs, GPR64:$lhs, rel_i16:$target),
    "cmpj${cc}.l\t$rhs, $lhs, $target", ""> {
  bits<4> cc;
  bits<4> rhs;
  bits<4> lhs;
  bits<0> target;
  let Inst{31-30} = 0b11;
  let Inst{25-15} = 0b11110100000;
  let Inst{14} = 0b1;
  let Inst{13-12} = 0b10;
  let Inst{11-8} = cc{3-0};
  let Inst{7-4} = rhs{3-0};
  let Inst{3-0} = lhs{3-0};
  let Payload0 = 3;
  let Payload0Bytes = 2;
  let isBranch = 1;
  let isTerminator = 1;
}

def CMPJcc_regs_Q_I8 : BedrockForm<"CMPJcc", 4, (outs), (ins cc_fffc:$cc, GPR64:$rhs, GPR64:$lhs, rel_i8:$target),
    "cmpj${cc}.q\t$rhs, $lhs, $target", ""> {
  bits<4> cc;
  bits<4> rhs;
  bits<4> lhs;
  bits<0> target;
  let Inst{31-30} = 0b11;
  let Inst{25-15} = 0b11110100000;
  let Inst{14} = 0b0;
  let Inst{13-12} = 0b11;
  let Inst{11-8} = cc{3-0};
  let Inst{7-4} = rhs{3-0};
  let Inst{3-0} = lhs{3-0};
  let Payload0 = 3;
  let Payload0Bytes = 1;
  let isBranch = 1;
  let isTerminator = 1;
}

def CMPJcc_regs_Q_I16 : BedrockForm<"CMPJcc", 4, (outs), (ins cc_fffc:$cc, GPR64:$rhs, GPR64:$lhs, rel_i16:$target),
    "cmpj${cc}.q\t$rhs, $lhs, $target", ""> {
  bits<4> cc;
  bits<4> rhs;
  bits<4> lhs;
  bits<0> target;
  let Inst{31-30} = 0b11;
  let Inst{25-15} = 0b11110100000;
  let Inst{14} = 0b1;
  let Inst{13-12} = 0b11;
  let Inst{11-8} = cc{3-0};
  let Inst{7-4} = rhs{3-0};
  let Inst{3-0} = lhs{3-0};
  let Payload0 = 3;
  let Payload0Bytes = 2;
  let isBranch = 1;
  let isTerminator = 1;
}

def CMPXCHGP_pairs_ea : BedrockForm<"CMPXCHGP", 5, (outs GPRPairOp:$expected), (ins order:$order, GPRPairOp:$expected_in, GPRPairOp:$desired, mem_16:$memory),
    "cmpxchgp/${order}\t$expected, $desired, $memory", "$expected = $expected_in"> {
  bits<3> order;
  bits<3> expected;
  bits<3> desired;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-16} = 0b111111000101100000;
  let Inst{15-13} = order{2-0};
  let Inst{12-10} = expected{2-0};
  let Inst{9-7} = desired{2-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 4;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def CMPXCHG_regs_ea_B : BedrockForm<"CMPXCHG", 5, (outs GPR64:$expected), (ins order:$order, GPR64:$expected_in, GPR64:$desired, mem_1:$memory),
    "cmpxchg.b/${order}\t$expected, $desired, $memory", "$expected = $expected_in"> {
  bits<3> order;
  bits<4> expected;
  bits<4> desired;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010100;
  let Inst{19-18} = 0b00;
  let Inst{17-15} = order{2-0};
  let Inst{14-11} = expected{3-0};
  let Inst{10-7} = desired{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 4;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def CMPXCHG_regs_ea_W : BedrockForm<"CMPXCHG", 5, (outs GPR64:$expected), (ins order:$order, GPR64:$expected_in, GPR64:$desired, mem_2:$memory),
    "cmpxchg.w/${order}\t$expected, $desired, $memory", "$expected = $expected_in"> {
  bits<3> order;
  bits<4> expected;
  bits<4> desired;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010100;
  let Inst{19-18} = 0b01;
  let Inst{17-15} = order{2-0};
  let Inst{14-11} = expected{3-0};
  let Inst{10-7} = desired{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 4;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def CMPXCHG_regs_ea_L : BedrockForm<"CMPXCHG", 5, (outs GPR64:$expected), (ins order:$order, GPR64:$expected_in, GPR64:$desired, mem_4:$memory),
    "cmpxchg.l/${order}\t$expected, $desired, $memory", "$expected = $expected_in"> {
  bits<3> order;
  bits<4> expected;
  bits<4> desired;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010100;
  let Inst{19-18} = 0b10;
  let Inst{17-15} = order{2-0};
  let Inst{14-11} = expected{3-0};
  let Inst{10-7} = desired{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 4;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def CMPXCHG_regs_ea_Q : BedrockForm<"CMPXCHG", 5, (outs GPR64:$expected), (ins order:$order, GPR64:$expected_in, GPR64:$desired, mem_8:$memory),
    "cmpxchg.q/${order}\t$expected, $desired, $memory", "$expected = $expected_in"> {
  bits<3> order;
  bits<4> expected;
  bits<4> desired;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010100;
  let Inst{19-18} = 0b11;
  let Inst{17-15} = order{2-0};
  let Inst{14-11} = expected{3-0};
  let Inst{10-7} = desired{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 4;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def CMP_ea_ea_B : BedrockForm<"CMP", 4, (outs), (ins mem_1:$rhs, mem_1:$lhs),
    "cmp.b\t$rhs, $lhs", ""> {
  bits<7> rhs;
  bits<7> lhs;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111000000;
  let Inst{15-14} = 0b00;
  let Inst{13-7} = rhs{6-0};
  let Inst{6-0} = lhs{6-0};
  let EALow = 5;
  let EAHigh = 0;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_ea_ea_W : BedrockForm<"CMP", 4, (outs), (ins mem_2:$rhs, mem_2:$lhs),
    "cmp.w\t$rhs, $lhs", ""> {
  bits<7> rhs;
  bits<7> lhs;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111000000;
  let Inst{15-14} = 0b01;
  let Inst{13-7} = rhs{6-0};
  let Inst{6-0} = lhs{6-0};
  let EALow = 5;
  let EAHigh = 0;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_ea_ea_L : BedrockForm<"CMP", 4, (outs), (ins mem_4:$rhs, mem_4:$lhs),
    "cmp.l\t$rhs, $lhs", ""> {
  bits<7> rhs;
  bits<7> lhs;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111000000;
  let Inst{15-14} = 0b10;
  let Inst{13-7} = rhs{6-0};
  let Inst{6-0} = lhs{6-0};
  let EALow = 5;
  let EAHigh = 0;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_ea_ea_Q : BedrockForm<"CMP", 4, (outs), (ins mem_8:$rhs, mem_8:$lhs),
    "cmp.q\t$rhs, $lhs", ""> {
  bits<7> rhs;
  bits<7> lhs;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111000000;
  let Inst{15-14} = 0b11;
  let Inst{13-7} = rhs{6-0};
  let Inst{6-0} = lhs{6-0};
  let EALow = 5;
  let EAHigh = 0;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_ea_imm_B_I8 : BedrockForm<"CMP", 5, (outs), (ins mem_1:$rhs, imm_i8_w8:$lhs),
    "cmp.b\t$rhs, $lhs", ""> {
  bits<7> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000011111;
  let Inst{10-9} = 0b00;
  let Inst{8-7} = 0b00;
  let Inst{6-0} = rhs{6-0};
  let EALow = 0;
  let Payload0 = 5;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_ea_imm_B_I16 : BedrockForm<"CMP", 5, (outs), (ins mem_1:$rhs, imm_i16_w8:$lhs),
    "cmp.b\t$rhs, $lhs", ""> {
  bits<7> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000011111;
  let Inst{10-9} = 0b00;
  let Inst{8-7} = 0b01;
  let Inst{6-0} = rhs{6-0};
  let EALow = 0;
  let Payload0 = 5;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_ea_imm_B_I32 : BedrockForm<"CMP", 5, (outs), (ins mem_1:$rhs, imm_i32_w8:$lhs),
    "cmp.b\t$rhs, $lhs", ""> {
  bits<7> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000011111;
  let Inst{10-9} = 0b00;
  let Inst{8-7} = 0b10;
  let Inst{6-0} = rhs{6-0};
  let EALow = 0;
  let Payload0 = 5;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_ea_imm_B_I64 : BedrockForm<"CMP", 5, (outs), (ins mem_1:$rhs, imm_i64_w8:$lhs),
    "cmp.b\t$rhs, $lhs", ""> {
  bits<7> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000011111;
  let Inst{10-9} = 0b00;
  let Inst{8-7} = 0b11;
  let Inst{6-0} = rhs{6-0};
  let EALow = 0;
  let Payload0 = 5;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_ea_imm_W_I8 : BedrockForm<"CMP", 5, (outs), (ins mem_2:$rhs, imm_i8_w16:$lhs),
    "cmp.w\t$rhs, $lhs", ""> {
  bits<7> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000011111;
  let Inst{10-9} = 0b01;
  let Inst{8-7} = 0b00;
  let Inst{6-0} = rhs{6-0};
  let EALow = 0;
  let Payload0 = 5;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_ea_imm_W_I16 : BedrockForm<"CMP", 5, (outs), (ins mem_2:$rhs, imm_i16_w16:$lhs),
    "cmp.w\t$rhs, $lhs", ""> {
  bits<7> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000011111;
  let Inst{10-9} = 0b01;
  let Inst{8-7} = 0b01;
  let Inst{6-0} = rhs{6-0};
  let EALow = 0;
  let Payload0 = 5;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_ea_imm_W_I32 : BedrockForm<"CMP", 5, (outs), (ins mem_2:$rhs, imm_i32_w16:$lhs),
    "cmp.w\t$rhs, $lhs", ""> {
  bits<7> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000011111;
  let Inst{10-9} = 0b01;
  let Inst{8-7} = 0b10;
  let Inst{6-0} = rhs{6-0};
  let EALow = 0;
  let Payload0 = 5;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_ea_imm_W_I64 : BedrockForm<"CMP", 5, (outs), (ins mem_2:$rhs, imm_i64_w16:$lhs),
    "cmp.w\t$rhs, $lhs", ""> {
  bits<7> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000011111;
  let Inst{10-9} = 0b01;
  let Inst{8-7} = 0b11;
  let Inst{6-0} = rhs{6-0};
  let EALow = 0;
  let Payload0 = 5;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_ea_imm_L_I8 : BedrockForm<"CMP", 5, (outs), (ins mem_4:$rhs, imm_i8_w32:$lhs),
    "cmp.l\t$rhs, $lhs", ""> {
  bits<7> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000011111;
  let Inst{10-9} = 0b10;
  let Inst{8-7} = 0b00;
  let Inst{6-0} = rhs{6-0};
  let EALow = 0;
  let Payload0 = 5;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_ea_imm_L_I16 : BedrockForm<"CMP", 5, (outs), (ins mem_4:$rhs, imm_i16_w32:$lhs),
    "cmp.l\t$rhs, $lhs", ""> {
  bits<7> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000011111;
  let Inst{10-9} = 0b10;
  let Inst{8-7} = 0b01;
  let Inst{6-0} = rhs{6-0};
  let EALow = 0;
  let Payload0 = 5;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_ea_imm_L_I32 : BedrockForm<"CMP", 5, (outs), (ins mem_4:$rhs, imm_i32_w32:$lhs),
    "cmp.l\t$rhs, $lhs", ""> {
  bits<7> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000011111;
  let Inst{10-9} = 0b10;
  let Inst{8-7} = 0b10;
  let Inst{6-0} = rhs{6-0};
  let EALow = 0;
  let Payload0 = 5;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_ea_imm_L_I64 : BedrockForm<"CMP", 5, (outs), (ins mem_4:$rhs, imm_i64_w32:$lhs),
    "cmp.l\t$rhs, $lhs", ""> {
  bits<7> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000011111;
  let Inst{10-9} = 0b10;
  let Inst{8-7} = 0b11;
  let Inst{6-0} = rhs{6-0};
  let EALow = 0;
  let Payload0 = 5;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_ea_imm_Q_I8 : BedrockForm<"CMP", 5, (outs), (ins mem_8:$rhs, imm_i8_w64:$lhs),
    "cmp.q\t$rhs, $lhs", ""> {
  bits<7> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000011111;
  let Inst{10-9} = 0b11;
  let Inst{8-7} = 0b00;
  let Inst{6-0} = rhs{6-0};
  let EALow = 0;
  let Payload0 = 5;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_ea_imm_Q_I16 : BedrockForm<"CMP", 5, (outs), (ins mem_8:$rhs, imm_i16_w64:$lhs),
    "cmp.q\t$rhs, $lhs", ""> {
  bits<7> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000011111;
  let Inst{10-9} = 0b11;
  let Inst{8-7} = 0b01;
  let Inst{6-0} = rhs{6-0};
  let EALow = 0;
  let Payload0 = 5;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_ea_imm_Q_I32 : BedrockForm<"CMP", 5, (outs), (ins mem_8:$rhs, imm_i32_w64:$lhs),
    "cmp.q\t$rhs, $lhs", ""> {
  bits<7> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000011111;
  let Inst{10-9} = 0b11;
  let Inst{8-7} = 0b10;
  let Inst{6-0} = rhs{6-0};
  let EALow = 0;
  let Payload0 = 5;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_ea_imm_Q_I64 : BedrockForm<"CMP", 5, (outs), (ins mem_8:$rhs, imm_i64_w64:$lhs),
    "cmp.q\t$rhs, $lhs", ""> {
  bits<7> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000011111;
  let Inst{10-9} = 0b11;
  let Inst{8-7} = 0b11;
  let Inst{6-0} = rhs{6-0};
  let EALow = 0;
  let Payload0 = 5;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_ea_reg_B : BedrockForm<"CMP", 3, (outs), (ins mem_1:$rhs, GPR64:$lhs),
    "cmp.b\t$rhs, $lhs", ""> {
  bits<7> rhs;
  bits<4> lhs;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b01011;
  let Inst{12-11} = 0b00;
  let Inst{10-7} = lhs{3-0};
  let Inst{6-0} = rhs{6-0};
  let EALow = 0;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_ea_reg_W : BedrockForm<"CMP", 3, (outs), (ins mem_2:$rhs, GPR64:$lhs),
    "cmp.w\t$rhs, $lhs", ""> {
  bits<7> rhs;
  bits<4> lhs;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b01011;
  let Inst{12-11} = 0b01;
  let Inst{10-7} = lhs{3-0};
  let Inst{6-0} = rhs{6-0};
  let EALow = 0;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_ea_reg_L : BedrockForm<"CMP", 3, (outs), (ins mem_4:$rhs, GPR64:$lhs),
    "cmp.l\t$rhs, $lhs", ""> {
  bits<7> rhs;
  bits<4> lhs;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b01011;
  let Inst{12-11} = 0b10;
  let Inst{10-7} = lhs{3-0};
  let Inst{6-0} = rhs{6-0};
  let EALow = 0;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_ea_reg_Q : BedrockForm<"CMP", 3, (outs), (ins mem_8:$rhs, GPR64:$lhs),
    "cmp.q\t$rhs, $lhs", ""> {
  bits<7> rhs;
  bits<4> lhs;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b01011;
  let Inst{12-11} = 0b11;
  let Inst{10-7} = lhs{3-0};
  let Inst{6-0} = rhs{6-0};
  let EALow = 0;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_ea_B_I8 : BedrockForm<"CMP", 5, (outs), (ins imm_i8_w8:$rhs, mem_1:$lhs),
    "cmp.b\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<7> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000011110;
  let Inst{10-9} = 0b00;
  let Inst{8-7} = 0b00;
  let Inst{6-0} = lhs{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_ea_B_I16 : BedrockForm<"CMP", 5, (outs), (ins imm_i16_w8:$rhs, mem_1:$lhs),
    "cmp.b\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<7> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000011110;
  let Inst{10-9} = 0b00;
  let Inst{8-7} = 0b01;
  let Inst{6-0} = lhs{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_ea_B_I32 : BedrockForm<"CMP", 5, (outs), (ins imm_i32_w8:$rhs, mem_1:$lhs),
    "cmp.b\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<7> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000011110;
  let Inst{10-9} = 0b00;
  let Inst{8-7} = 0b10;
  let Inst{6-0} = lhs{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_ea_B_I64 : BedrockForm<"CMP", 5, (outs), (ins imm_i64_w8:$rhs, mem_1:$lhs),
    "cmp.b\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<7> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000011110;
  let Inst{10-9} = 0b00;
  let Inst{8-7} = 0b11;
  let Inst{6-0} = lhs{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_ea_W_I8 : BedrockForm<"CMP", 5, (outs), (ins imm_i8_w16:$rhs, mem_2:$lhs),
    "cmp.w\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<7> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000011110;
  let Inst{10-9} = 0b01;
  let Inst{8-7} = 0b00;
  let Inst{6-0} = lhs{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_ea_W_I16 : BedrockForm<"CMP", 5, (outs), (ins imm_i16_w16:$rhs, mem_2:$lhs),
    "cmp.w\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<7> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000011110;
  let Inst{10-9} = 0b01;
  let Inst{8-7} = 0b01;
  let Inst{6-0} = lhs{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_ea_W_I32 : BedrockForm<"CMP", 5, (outs), (ins imm_i32_w16:$rhs, mem_2:$lhs),
    "cmp.w\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<7> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000011110;
  let Inst{10-9} = 0b01;
  let Inst{8-7} = 0b10;
  let Inst{6-0} = lhs{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_ea_W_I64 : BedrockForm<"CMP", 5, (outs), (ins imm_i64_w16:$rhs, mem_2:$lhs),
    "cmp.w\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<7> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000011110;
  let Inst{10-9} = 0b01;
  let Inst{8-7} = 0b11;
  let Inst{6-0} = lhs{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_ea_L_I8 : BedrockForm<"CMP", 5, (outs), (ins imm_i8_w32:$rhs, mem_4:$lhs),
    "cmp.l\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<7> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000011110;
  let Inst{10-9} = 0b10;
  let Inst{8-7} = 0b00;
  let Inst{6-0} = lhs{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_ea_L_I16 : BedrockForm<"CMP", 5, (outs), (ins imm_i16_w32:$rhs, mem_4:$lhs),
    "cmp.l\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<7> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000011110;
  let Inst{10-9} = 0b10;
  let Inst{8-7} = 0b01;
  let Inst{6-0} = lhs{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_ea_L_I32 : BedrockForm<"CMP", 5, (outs), (ins imm_i32_w32:$rhs, mem_4:$lhs),
    "cmp.l\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<7> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000011110;
  let Inst{10-9} = 0b10;
  let Inst{8-7} = 0b10;
  let Inst{6-0} = lhs{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_ea_L_I64 : BedrockForm<"CMP", 5, (outs), (ins imm_i64_w32:$rhs, mem_4:$lhs),
    "cmp.l\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<7> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000011110;
  let Inst{10-9} = 0b10;
  let Inst{8-7} = 0b11;
  let Inst{6-0} = lhs{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_ea_Q_I8 : BedrockForm<"CMP", 5, (outs), (ins imm_i8_w64:$rhs, mem_8:$lhs),
    "cmp.q\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<7> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000011110;
  let Inst{10-9} = 0b11;
  let Inst{8-7} = 0b00;
  let Inst{6-0} = lhs{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_ea_Q_I16 : BedrockForm<"CMP", 5, (outs), (ins imm_i16_w64:$rhs, mem_8:$lhs),
    "cmp.q\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<7> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000011110;
  let Inst{10-9} = 0b11;
  let Inst{8-7} = 0b01;
  let Inst{6-0} = lhs{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_ea_Q_I32 : BedrockForm<"CMP", 5, (outs), (ins imm_i32_w64:$rhs, mem_8:$lhs),
    "cmp.q\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<7> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000011110;
  let Inst{10-9} = 0b11;
  let Inst{8-7} = 0b10;
  let Inst{6-0} = lhs{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_ea_Q_I64 : BedrockForm<"CMP", 5, (outs), (ins imm_i64_w64:$rhs, mem_8:$lhs),
    "cmp.q\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<7> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000011110;
  let Inst{10-9} = 0b11;
  let Inst{8-7} = 0b11;
  let Inst{6-0} = lhs{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_B_I8_I8 : BedrockForm<"CMP", 5, (outs), (ins imm_i8_w8:$rhs, imm_i8_w8:$lhs),
    "cmp.b\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b00;
  let Inst{3-2} = 0b00;
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let Payload1 = 0;
  let Payload1Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_B_I8_I16 : BedrockForm<"CMP", 5, (outs), (ins imm_i16_w8:$rhs, imm_i8_w8:$lhs),
    "cmp.b\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b00;
  let Inst{3-2} = 0b01;
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let Payload1 = 0;
  let Payload1Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_B_I8_I32 : BedrockForm<"CMP", 5, (outs), (ins imm_i32_w8:$rhs, imm_i8_w8:$lhs),
    "cmp.b\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b00;
  let Inst{3-2} = 0b10;
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let Payload1 = 0;
  let Payload1Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_B_I8_I64 : BedrockForm<"CMP", 5, (outs), (ins imm_i64_w8:$rhs, imm_i8_w8:$lhs),
    "cmp.b\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b00;
  let Inst{3-2} = 0b11;
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let Payload1 = 0;
  let Payload1Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_B_I16_I8 : BedrockForm<"CMP", 5, (outs), (ins imm_i8_w8:$rhs, imm_i16_w8:$lhs),
    "cmp.b\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b00;
  let Inst{3-2} = 0b00;
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let Payload1 = 0;
  let Payload1Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_B_I16_I16 : BedrockForm<"CMP", 5, (outs), (ins imm_i16_w8:$rhs, imm_i16_w8:$lhs),
    "cmp.b\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b00;
  let Inst{3-2} = 0b01;
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let Payload1 = 0;
  let Payload1Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_B_I16_I32 : BedrockForm<"CMP", 5, (outs), (ins imm_i32_w8:$rhs, imm_i16_w8:$lhs),
    "cmp.b\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b00;
  let Inst{3-2} = 0b10;
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let Payload1 = 0;
  let Payload1Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_B_I16_I64 : BedrockForm<"CMP", 5, (outs), (ins imm_i64_w8:$rhs, imm_i16_w8:$lhs),
    "cmp.b\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b00;
  let Inst{3-2} = 0b11;
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let Payload1 = 0;
  let Payload1Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_B_I32_I8 : BedrockForm<"CMP", 5, (outs), (ins imm_i8_w8:$rhs, imm_i32_w8:$lhs),
    "cmp.b\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b00;
  let Inst{3-2} = 0b00;
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let Payload1 = 0;
  let Payload1Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_B_I32_I16 : BedrockForm<"CMP", 5, (outs), (ins imm_i16_w8:$rhs, imm_i32_w8:$lhs),
    "cmp.b\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b00;
  let Inst{3-2} = 0b01;
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let Payload1 = 0;
  let Payload1Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_B_I32_I32 : BedrockForm<"CMP", 5, (outs), (ins imm_i32_w8:$rhs, imm_i32_w8:$lhs),
    "cmp.b\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b00;
  let Inst{3-2} = 0b10;
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let Payload1 = 0;
  let Payload1Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_B_I32_I64 : BedrockForm<"CMP", 5, (outs), (ins imm_i64_w8:$rhs, imm_i32_w8:$lhs),
    "cmp.b\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b00;
  let Inst{3-2} = 0b11;
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let Payload1 = 0;
  let Payload1Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_B_I64_I8 : BedrockForm<"CMP", 5, (outs), (ins imm_i8_w8:$rhs, imm_i64_w8:$lhs),
    "cmp.b\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b00;
  let Inst{3-2} = 0b00;
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let Payload1 = 0;
  let Payload1Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_B_I64_I16 : BedrockForm<"CMP", 5, (outs), (ins imm_i16_w8:$rhs, imm_i64_w8:$lhs),
    "cmp.b\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b00;
  let Inst{3-2} = 0b01;
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let Payload1 = 0;
  let Payload1Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_B_I64_I32 : BedrockForm<"CMP", 5, (outs), (ins imm_i32_w8:$rhs, imm_i64_w8:$lhs),
    "cmp.b\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b00;
  let Inst{3-2} = 0b10;
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let Payload1 = 0;
  let Payload1Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_B_I64_I64 : BedrockForm<"CMP", 5, (outs), (ins imm_i64_w8:$rhs, imm_i64_w8:$lhs),
    "cmp.b\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b00;
  let Inst{3-2} = 0b11;
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let Payload1 = 0;
  let Payload1Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_W_I8_I8 : BedrockForm<"CMP", 5, (outs), (ins imm_i8_w16:$rhs, imm_i8_w16:$lhs),
    "cmp.w\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b01;
  let Inst{3-2} = 0b00;
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let Payload1 = 0;
  let Payload1Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_W_I8_I16 : BedrockForm<"CMP", 5, (outs), (ins imm_i16_w16:$rhs, imm_i8_w16:$lhs),
    "cmp.w\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b01;
  let Inst{3-2} = 0b01;
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let Payload1 = 0;
  let Payload1Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_W_I8_I32 : BedrockForm<"CMP", 5, (outs), (ins imm_i32_w16:$rhs, imm_i8_w16:$lhs),
    "cmp.w\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b01;
  let Inst{3-2} = 0b10;
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let Payload1 = 0;
  let Payload1Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_W_I8_I64 : BedrockForm<"CMP", 5, (outs), (ins imm_i64_w16:$rhs, imm_i8_w16:$lhs),
    "cmp.w\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b01;
  let Inst{3-2} = 0b11;
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let Payload1 = 0;
  let Payload1Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_W_I16_I8 : BedrockForm<"CMP", 5, (outs), (ins imm_i8_w16:$rhs, imm_i16_w16:$lhs),
    "cmp.w\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b01;
  let Inst{3-2} = 0b00;
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let Payload1 = 0;
  let Payload1Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_W_I16_I16 : BedrockForm<"CMP", 5, (outs), (ins imm_i16_w16:$rhs, imm_i16_w16:$lhs),
    "cmp.w\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b01;
  let Inst{3-2} = 0b01;
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let Payload1 = 0;
  let Payload1Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_W_I16_I32 : BedrockForm<"CMP", 5, (outs), (ins imm_i32_w16:$rhs, imm_i16_w16:$lhs),
    "cmp.w\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b01;
  let Inst{3-2} = 0b10;
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let Payload1 = 0;
  let Payload1Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_W_I16_I64 : BedrockForm<"CMP", 5, (outs), (ins imm_i64_w16:$rhs, imm_i16_w16:$lhs),
    "cmp.w\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b01;
  let Inst{3-2} = 0b11;
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let Payload1 = 0;
  let Payload1Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_W_I32_I8 : BedrockForm<"CMP", 5, (outs), (ins imm_i8_w16:$rhs, imm_i32_w16:$lhs),
    "cmp.w\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b01;
  let Inst{3-2} = 0b00;
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let Payload1 = 0;
  let Payload1Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_W_I32_I16 : BedrockForm<"CMP", 5, (outs), (ins imm_i16_w16:$rhs, imm_i32_w16:$lhs),
    "cmp.w\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b01;
  let Inst{3-2} = 0b01;
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let Payload1 = 0;
  let Payload1Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_W_I32_I32 : BedrockForm<"CMP", 5, (outs), (ins imm_i32_w16:$rhs, imm_i32_w16:$lhs),
    "cmp.w\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b01;
  let Inst{3-2} = 0b10;
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let Payload1 = 0;
  let Payload1Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_W_I32_I64 : BedrockForm<"CMP", 5, (outs), (ins imm_i64_w16:$rhs, imm_i32_w16:$lhs),
    "cmp.w\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b01;
  let Inst{3-2} = 0b11;
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let Payload1 = 0;
  let Payload1Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_W_I64_I8 : BedrockForm<"CMP", 5, (outs), (ins imm_i8_w16:$rhs, imm_i64_w16:$lhs),
    "cmp.w\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b01;
  let Inst{3-2} = 0b00;
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let Payload1 = 0;
  let Payload1Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_W_I64_I16 : BedrockForm<"CMP", 5, (outs), (ins imm_i16_w16:$rhs, imm_i64_w16:$lhs),
    "cmp.w\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b01;
  let Inst{3-2} = 0b01;
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let Payload1 = 0;
  let Payload1Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_W_I64_I32 : BedrockForm<"CMP", 5, (outs), (ins imm_i32_w16:$rhs, imm_i64_w16:$lhs),
    "cmp.w\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b01;
  let Inst{3-2} = 0b10;
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let Payload1 = 0;
  let Payload1Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_W_I64_I64 : BedrockForm<"CMP", 5, (outs), (ins imm_i64_w16:$rhs, imm_i64_w16:$lhs),
    "cmp.w\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b01;
  let Inst{3-2} = 0b11;
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let Payload1 = 0;
  let Payload1Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_L_I8_I8 : BedrockForm<"CMP", 5, (outs), (ins imm_i8_w32:$rhs, imm_i8_w32:$lhs),
    "cmp.l\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b10;
  let Inst{3-2} = 0b00;
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let Payload1 = 0;
  let Payload1Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_L_I8_I16 : BedrockForm<"CMP", 5, (outs), (ins imm_i16_w32:$rhs, imm_i8_w32:$lhs),
    "cmp.l\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b10;
  let Inst{3-2} = 0b01;
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let Payload1 = 0;
  let Payload1Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_L_I8_I32 : BedrockForm<"CMP", 5, (outs), (ins imm_i32_w32:$rhs, imm_i8_w32:$lhs),
    "cmp.l\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b10;
  let Inst{3-2} = 0b10;
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let Payload1 = 0;
  let Payload1Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_L_I8_I64 : BedrockForm<"CMP", 5, (outs), (ins imm_i64_w32:$rhs, imm_i8_w32:$lhs),
    "cmp.l\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b10;
  let Inst{3-2} = 0b11;
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let Payload1 = 0;
  let Payload1Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_L_I16_I8 : BedrockForm<"CMP", 5, (outs), (ins imm_i8_w32:$rhs, imm_i16_w32:$lhs),
    "cmp.l\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b10;
  let Inst{3-2} = 0b00;
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let Payload1 = 0;
  let Payload1Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_L_I16_I16 : BedrockForm<"CMP", 5, (outs), (ins imm_i16_w32:$rhs, imm_i16_w32:$lhs),
    "cmp.l\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b10;
  let Inst{3-2} = 0b01;
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let Payload1 = 0;
  let Payload1Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_L_I16_I32 : BedrockForm<"CMP", 5, (outs), (ins imm_i32_w32:$rhs, imm_i16_w32:$lhs),
    "cmp.l\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b10;
  let Inst{3-2} = 0b10;
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let Payload1 = 0;
  let Payload1Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_L_I16_I64 : BedrockForm<"CMP", 5, (outs), (ins imm_i64_w32:$rhs, imm_i16_w32:$lhs),
    "cmp.l\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b10;
  let Inst{3-2} = 0b11;
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let Payload1 = 0;
  let Payload1Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_L_I32_I8 : BedrockForm<"CMP", 5, (outs), (ins imm_i8_w32:$rhs, imm_i32_w32:$lhs),
    "cmp.l\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b10;
  let Inst{3-2} = 0b00;
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let Payload1 = 0;
  let Payload1Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_L_I32_I16 : BedrockForm<"CMP", 5, (outs), (ins imm_i16_w32:$rhs, imm_i32_w32:$lhs),
    "cmp.l\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b10;
  let Inst{3-2} = 0b01;
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let Payload1 = 0;
  let Payload1Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_L_I32_I32 : BedrockForm<"CMP", 5, (outs), (ins imm_i32_w32:$rhs, imm_i32_w32:$lhs),
    "cmp.l\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b10;
  let Inst{3-2} = 0b10;
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let Payload1 = 0;
  let Payload1Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_L_I32_I64 : BedrockForm<"CMP", 5, (outs), (ins imm_i64_w32:$rhs, imm_i32_w32:$lhs),
    "cmp.l\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b10;
  let Inst{3-2} = 0b11;
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let Payload1 = 0;
  let Payload1Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_L_I64_I8 : BedrockForm<"CMP", 5, (outs), (ins imm_i8_w32:$rhs, imm_i64_w32:$lhs),
    "cmp.l\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b10;
  let Inst{3-2} = 0b00;
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let Payload1 = 0;
  let Payload1Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_L_I64_I16 : BedrockForm<"CMP", 5, (outs), (ins imm_i16_w32:$rhs, imm_i64_w32:$lhs),
    "cmp.l\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b10;
  let Inst{3-2} = 0b01;
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let Payload1 = 0;
  let Payload1Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_L_I64_I32 : BedrockForm<"CMP", 5, (outs), (ins imm_i32_w32:$rhs, imm_i64_w32:$lhs),
    "cmp.l\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b10;
  let Inst{3-2} = 0b10;
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let Payload1 = 0;
  let Payload1Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_L_I64_I64 : BedrockForm<"CMP", 5, (outs), (ins imm_i64_w32:$rhs, imm_i64_w32:$lhs),
    "cmp.l\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b10;
  let Inst{3-2} = 0b11;
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let Payload1 = 0;
  let Payload1Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_Q_I8_I8 : BedrockForm<"CMP", 5, (outs), (ins imm_i8_w64:$rhs, imm_i8_w64:$lhs),
    "cmp.q\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b11;
  let Inst{3-2} = 0b00;
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let Payload1 = 0;
  let Payload1Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_Q_I8_I16 : BedrockForm<"CMP", 5, (outs), (ins imm_i16_w64:$rhs, imm_i8_w64:$lhs),
    "cmp.q\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b11;
  let Inst{3-2} = 0b01;
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let Payload1 = 0;
  let Payload1Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_Q_I8_I32 : BedrockForm<"CMP", 5, (outs), (ins imm_i32_w64:$rhs, imm_i8_w64:$lhs),
    "cmp.q\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b11;
  let Inst{3-2} = 0b10;
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let Payload1 = 0;
  let Payload1Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_Q_I8_I64 : BedrockForm<"CMP", 5, (outs), (ins imm_i64_w64:$rhs, imm_i8_w64:$lhs),
    "cmp.q\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b11;
  let Inst{3-2} = 0b11;
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let Payload1 = 0;
  let Payload1Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_Q_I16_I8 : BedrockForm<"CMP", 5, (outs), (ins imm_i8_w64:$rhs, imm_i16_w64:$lhs),
    "cmp.q\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b11;
  let Inst{3-2} = 0b00;
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let Payload1 = 0;
  let Payload1Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_Q_I16_I16 : BedrockForm<"CMP", 5, (outs), (ins imm_i16_w64:$rhs, imm_i16_w64:$lhs),
    "cmp.q\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b11;
  let Inst{3-2} = 0b01;
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let Payload1 = 0;
  let Payload1Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_Q_I16_I32 : BedrockForm<"CMP", 5, (outs), (ins imm_i32_w64:$rhs, imm_i16_w64:$lhs),
    "cmp.q\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b11;
  let Inst{3-2} = 0b10;
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let Payload1 = 0;
  let Payload1Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_Q_I16_I64 : BedrockForm<"CMP", 5, (outs), (ins imm_i64_w64:$rhs, imm_i16_w64:$lhs),
    "cmp.q\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b11;
  let Inst{3-2} = 0b11;
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let Payload1 = 0;
  let Payload1Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_Q_I32_I8 : BedrockForm<"CMP", 5, (outs), (ins imm_i8_w64:$rhs, imm_i32_w64:$lhs),
    "cmp.q\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b11;
  let Inst{3-2} = 0b00;
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let Payload1 = 0;
  let Payload1Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_Q_I32_I16 : BedrockForm<"CMP", 5, (outs), (ins imm_i16_w64:$rhs, imm_i32_w64:$lhs),
    "cmp.q\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b11;
  let Inst{3-2} = 0b01;
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let Payload1 = 0;
  let Payload1Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_Q_I32_I32 : BedrockForm<"CMP", 5, (outs), (ins imm_i32_w64:$rhs, imm_i32_w64:$lhs),
    "cmp.q\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b11;
  let Inst{3-2} = 0b10;
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let Payload1 = 0;
  let Payload1Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_Q_I32_I64 : BedrockForm<"CMP", 5, (outs), (ins imm_i64_w64:$rhs, imm_i32_w64:$lhs),
    "cmp.q\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b11;
  let Inst{3-2} = 0b11;
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let Payload1 = 0;
  let Payload1Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_Q_I64_I8 : BedrockForm<"CMP", 5, (outs), (ins imm_i8_w64:$rhs, imm_i64_w64:$lhs),
    "cmp.q\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b11;
  let Inst{3-2} = 0b00;
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let Payload1 = 0;
  let Payload1Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_Q_I64_I16 : BedrockForm<"CMP", 5, (outs), (ins imm_i16_w64:$rhs, imm_i64_w64:$lhs),
    "cmp.q\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b11;
  let Inst{3-2} = 0b01;
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let Payload1 = 0;
  let Payload1Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_Q_I64_I32 : BedrockForm<"CMP", 5, (outs), (ins imm_i32_w64:$rhs, imm_i64_w64:$lhs),
    "cmp.q\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b11;
  let Inst{3-2} = 0b10;
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let Payload1 = 0;
  let Payload1Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_imm_Q_I64_I64 : BedrockForm<"CMP", 5, (outs), (ins imm_i64_w64:$rhs, imm_i64_w64:$lhs),
    "cmp.q\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011010;
  let Inst{5-4} = 0b11;
  let Inst{3-2} = 0b11;
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let Payload1 = 0;
  let Payload1Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_reg_B_I8 : BedrockForm<"CMP", 5, (outs), (ins imm_i8_w8:$rhs, GPR64:$lhs),
    "cmp.b\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<4> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101110;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = lhs{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_reg_B_I16 : BedrockForm<"CMP", 5, (outs), (ins imm_i16_w8:$rhs, GPR64:$lhs),
    "cmp.b\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<4> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101110;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = lhs{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_reg_B_I32 : BedrockForm<"CMP", 5, (outs), (ins imm_i32_w8:$rhs, GPR64:$lhs),
    "cmp.b\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<4> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101110;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = lhs{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_reg_B_I64 : BedrockForm<"CMP", 5, (outs), (ins imm_i64_w8:$rhs, GPR64:$lhs),
    "cmp.b\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<4> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101110;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = lhs{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 0;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_reg_W_I8 : BedrockForm<"CMP", 5, (outs), (ins imm_i8_w16:$rhs, GPR64:$lhs),
    "cmp.w\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<4> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101110;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = lhs{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_reg_W_I16 : BedrockForm<"CMP", 5, (outs), (ins imm_i16_w16:$rhs, GPR64:$lhs),
    "cmp.w\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<4> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101110;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = lhs{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_reg_W_I32 : BedrockForm<"CMP", 5, (outs), (ins imm_i32_w16:$rhs, GPR64:$lhs),
    "cmp.w\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<4> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101110;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = lhs{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_reg_W_I64 : BedrockForm<"CMP", 5, (outs), (ins imm_i64_w16:$rhs, GPR64:$lhs),
    "cmp.w\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<4> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101110;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = lhs{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 0;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_reg_L_I8 : BedrockForm<"CMP", 5, (outs), (ins imm_i8_w32:$rhs, GPR64:$lhs),
    "cmp.l\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<4> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101110;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = lhs{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_reg_L_I16 : BedrockForm<"CMP", 5, (outs), (ins imm_i16_w32:$rhs, GPR64:$lhs),
    "cmp.l\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<4> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101110;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = lhs{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_reg_L_I32 : BedrockForm<"CMP", 5, (outs), (ins imm_i32_w32:$rhs, GPR64:$lhs),
    "cmp.l\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<4> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101110;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = lhs{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_reg_L_I64 : BedrockForm<"CMP", 5, (outs), (ins imm_i64_w32:$rhs, GPR64:$lhs),
    "cmp.l\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<4> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101110;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = lhs{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 0;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_reg_Q_I8 : BedrockForm<"CMP", 5, (outs), (ins imm_i8_w64:$rhs, GPR64:$lhs),
    "cmp.q\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<4> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101110;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = lhs{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_reg_Q_I16 : BedrockForm<"CMP", 5, (outs), (ins imm_i16_w64:$rhs, GPR64:$lhs),
    "cmp.q\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<4> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101110;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = lhs{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_reg_Q_I32 : BedrockForm<"CMP", 5, (outs), (ins imm_i32_w64:$rhs, GPR64:$lhs),
    "cmp.q\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<4> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101110;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = lhs{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_imm_reg_Q_I64 : BedrockForm<"CMP", 5, (outs), (ins imm_i64_w64:$rhs, GPR64:$lhs),
    "cmp.q\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<4> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101110;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = lhs{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 0;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_reg_ea_B : BedrockForm<"CMP", 3, (outs), (ins GPR64:$rhs, mem_1:$lhs),
    "cmp.b\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<7> lhs;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b00011;
  let Inst{12-11} = 0b00;
  let Inst{10-7} = rhs{3-0};
  let Inst{6-0} = lhs{6-0};
  let EALow = 1;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_reg_ea_W : BedrockForm<"CMP", 3, (outs), (ins GPR64:$rhs, mem_2:$lhs),
    "cmp.w\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<7> lhs;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b00011;
  let Inst{12-11} = 0b01;
  let Inst{10-7} = rhs{3-0};
  let Inst{6-0} = lhs{6-0};
  let EALow = 1;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_reg_ea_L : BedrockForm<"CMP", 3, (outs), (ins GPR64:$rhs, mem_4:$lhs),
    "cmp.l\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<7> lhs;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b00011;
  let Inst{12-11} = 0b10;
  let Inst{10-7} = rhs{3-0};
  let Inst{6-0} = lhs{6-0};
  let EALow = 1;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_reg_ea_Q : BedrockForm<"CMP", 3, (outs), (ins GPR64:$rhs, mem_8:$lhs),
    "cmp.q\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<7> lhs;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b00011;
  let Inst{12-11} = 0b11;
  let Inst{10-7} = rhs{3-0};
  let Inst{6-0} = lhs{6-0};
  let EALow = 1;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_reg_imm_B_I8 : BedrockForm<"CMP", 5, (outs), (ins GPR64:$rhs, imm_i8_w8:$lhs),
    "cmp.b\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101101;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = rhs{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_reg_imm_B_I16 : BedrockForm<"CMP", 5, (outs), (ins GPR64:$rhs, imm_i16_w8:$lhs),
    "cmp.b\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101101;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = rhs{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_reg_imm_B_I32 : BedrockForm<"CMP", 5, (outs), (ins GPR64:$rhs, imm_i32_w8:$lhs),
    "cmp.b\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101101;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = rhs{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_reg_imm_B_I64 : BedrockForm<"CMP", 5, (outs), (ins GPR64:$rhs, imm_i64_w8:$lhs),
    "cmp.b\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101101;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = rhs{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_reg_imm_W_I8 : BedrockForm<"CMP", 5, (outs), (ins GPR64:$rhs, imm_i8_w16:$lhs),
    "cmp.w\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101101;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = rhs{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_reg_imm_W_I16 : BedrockForm<"CMP", 5, (outs), (ins GPR64:$rhs, imm_i16_w16:$lhs),
    "cmp.w\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101101;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = rhs{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_reg_imm_W_I32 : BedrockForm<"CMP", 5, (outs), (ins GPR64:$rhs, imm_i32_w16:$lhs),
    "cmp.w\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101101;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = rhs{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_reg_imm_W_I64 : BedrockForm<"CMP", 5, (outs), (ins GPR64:$rhs, imm_i64_w16:$lhs),
    "cmp.w\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101101;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = rhs{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_reg_imm_L_I8 : BedrockForm<"CMP", 5, (outs), (ins GPR64:$rhs, imm_i8_w32:$lhs),
    "cmp.l\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101101;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = rhs{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_reg_imm_L_I16 : BedrockForm<"CMP", 5, (outs), (ins GPR64:$rhs, imm_i16_w32:$lhs),
    "cmp.l\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101101;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = rhs{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_reg_imm_L_I32 : BedrockForm<"CMP", 5, (outs), (ins GPR64:$rhs, imm_i32_w32:$lhs),
    "cmp.l\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101101;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = rhs{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_reg_imm_L_I64 : BedrockForm<"CMP", 5, (outs), (ins GPR64:$rhs, imm_i64_w32:$lhs),
    "cmp.l\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101101;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = rhs{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_reg_imm_Q_I8 : BedrockForm<"CMP", 5, (outs), (ins GPR64:$rhs, imm_i8_w64:$lhs),
    "cmp.q\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101101;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = rhs{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_reg_imm_Q_I16 : BedrockForm<"CMP", 5, (outs), (ins GPR64:$rhs, imm_i16_w64:$lhs),
    "cmp.q\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101101;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = rhs{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_reg_imm_Q_I32 : BedrockForm<"CMP", 5, (outs), (ins GPR64:$rhs, imm_i32_w64:$lhs),
    "cmp.q\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101101;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = rhs{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_reg_imm_Q_I64 : BedrockForm<"CMP", 5, (outs), (ins GPR64:$rhs, imm_i64_w64:$lhs),
    "cmp.q\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101101;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = rhs{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_reg_reg_L : BedrockForm<"CMP", 2, (outs), (ins GPR64:$rhs, GPR64:$lhs),
    "cmp.l\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<4> lhs;
  let Inst{15-9} = 0b1000011;
  let Inst{8} = 0b0;
  let Inst{7-4} = rhs{3-0};
  let Inst{3-0} = lhs{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CMP_reg_reg_Q : BedrockForm<"CMP", 2, (outs), (ins GPR64:$rhs, GPR64:$lhs),
    "cmp.q\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<4> lhs;
  let Inst{15-9} = 0b1000011;
  let Inst{8} = 0b1;
  let Inst{7-4} = rhs{3-0};
  let Inst{3-0} = lhs{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def CPUID_reg : BedrockForm<"CPUID", 3, (outs GPR64:$query), (ins GPR64:$query_in),
    "cpuid\t$query", "$query = $query_in"> {
  bits<4> query;
  let Inst{23-22} = 0b11;
  let Inst{17-4} = 0b11101101000000;
  let Inst{3-0} = query{3-0};
}

def CRC32C_ea_reg_B : BedrockForm<"CRC32C", 5, (outs GPR64:$dst), (ins mem_1:$src, GPR64:$dst_in),
    "crc32c.b\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-16} = 0b111111000101011010;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b000;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32C_ea_reg_W : BedrockForm<"CRC32C", 5, (outs GPR64:$dst), (ins mem_2:$src, GPR64:$dst_in),
    "crc32c.w\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-16} = 0b111111000101011010;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b000;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32C_ea_reg_L : BedrockForm<"CRC32C", 5, (outs GPR64:$dst), (ins mem_4:$src, GPR64:$dst_in),
    "crc32c.l\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-16} = 0b111111000101011010;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b000;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32C_ea_reg_Q : BedrockForm<"CRC32C", 5, (outs GPR64:$dst), (ins mem_8:$src, GPR64:$dst_in),
    "crc32c.q\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-16} = 0b111111000101011010;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b000;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32C_imm_reg_B_I8 : BedrockForm<"CRC32C", 5, (outs GPR64:$dst), (ins imm_i8_w8:$src, GPR64:$dst_in),
    "crc32c.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110000;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32C_imm_reg_B_I16 : BedrockForm<"CRC32C", 5, (outs GPR64:$dst), (ins imm_i16_w8:$src, GPR64:$dst_in),
    "crc32c.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110000;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32C_imm_reg_B_I32 : BedrockForm<"CRC32C", 5, (outs GPR64:$dst), (ins imm_i32_w8:$src, GPR64:$dst_in),
    "crc32c.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110000;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32C_imm_reg_B_I64 : BedrockForm<"CRC32C", 5, (outs GPR64:$dst), (ins imm_i64_w8:$src, GPR64:$dst_in),
    "crc32c.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110000;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32C_imm_reg_W_I8 : BedrockForm<"CRC32C", 5, (outs GPR64:$dst), (ins imm_i8_w16:$src, GPR64:$dst_in),
    "crc32c.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110000;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32C_imm_reg_W_I16 : BedrockForm<"CRC32C", 5, (outs GPR64:$dst), (ins imm_i16_w16:$src, GPR64:$dst_in),
    "crc32c.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110000;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32C_imm_reg_W_I32 : BedrockForm<"CRC32C", 5, (outs GPR64:$dst), (ins imm_i32_w16:$src, GPR64:$dst_in),
    "crc32c.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110000;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32C_imm_reg_W_I64 : BedrockForm<"CRC32C", 5, (outs GPR64:$dst), (ins imm_i64_w16:$src, GPR64:$dst_in),
    "crc32c.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110000;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32C_imm_reg_L_I8 : BedrockForm<"CRC32C", 5, (outs GPR64:$dst), (ins imm_i8_w32:$src, GPR64:$dst_in),
    "crc32c.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110000;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32C_imm_reg_L_I16 : BedrockForm<"CRC32C", 5, (outs GPR64:$dst), (ins imm_i16_w32:$src, GPR64:$dst_in),
    "crc32c.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110000;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32C_imm_reg_L_I32 : BedrockForm<"CRC32C", 5, (outs GPR64:$dst), (ins imm_i32_w32:$src, GPR64:$dst_in),
    "crc32c.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110000;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32C_imm_reg_L_I64 : BedrockForm<"CRC32C", 5, (outs GPR64:$dst), (ins imm_i64_w32:$src, GPR64:$dst_in),
    "crc32c.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110000;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32C_imm_reg_Q_I8 : BedrockForm<"CRC32C", 5, (outs GPR64:$dst), (ins imm_i8_w64:$src, GPR64:$dst_in),
    "crc32c.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110000;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32C_imm_reg_Q_I16 : BedrockForm<"CRC32C", 5, (outs GPR64:$dst), (ins imm_i16_w64:$src, GPR64:$dst_in),
    "crc32c.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110000;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32C_imm_reg_Q_I32 : BedrockForm<"CRC32C", 5, (outs GPR64:$dst), (ins imm_i32_w64:$src, GPR64:$dst_in),
    "crc32c.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110000;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32C_imm_reg_Q_I64 : BedrockForm<"CRC32C", 5, (outs GPR64:$dst), (ins imm_i64_w64:$src, GPR64:$dst_in),
    "crc32c.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110000;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32_ea_reg_B : BedrockForm<"CRC32", 5, (outs GPR64:$dst), (ins mem_1:$src, GPR64:$dst_in),
    "crc32.b\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-16} = 0b111111000101011001;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b000;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32_ea_reg_W : BedrockForm<"CRC32", 5, (outs GPR64:$dst), (ins mem_2:$src, GPR64:$dst_in),
    "crc32.w\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-16} = 0b111111000101011001;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b000;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32_ea_reg_L : BedrockForm<"CRC32", 5, (outs GPR64:$dst), (ins mem_4:$src, GPR64:$dst_in),
    "crc32.l\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-16} = 0b111111000101011001;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b000;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32_ea_reg_Q : BedrockForm<"CRC32", 5, (outs GPR64:$dst), (ins mem_8:$src, GPR64:$dst_in),
    "crc32.q\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-16} = 0b111111000101011001;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b000;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32_imm_reg_B_I8 : BedrockForm<"CRC32", 5, (outs GPR64:$dst), (ins imm_i8_w8:$src, GPR64:$dst_in),
    "crc32.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101111;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32_imm_reg_B_I16 : BedrockForm<"CRC32", 5, (outs GPR64:$dst), (ins imm_i16_w8:$src, GPR64:$dst_in),
    "crc32.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101111;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32_imm_reg_B_I32 : BedrockForm<"CRC32", 5, (outs GPR64:$dst), (ins imm_i32_w8:$src, GPR64:$dst_in),
    "crc32.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101111;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32_imm_reg_B_I64 : BedrockForm<"CRC32", 5, (outs GPR64:$dst), (ins imm_i64_w8:$src, GPR64:$dst_in),
    "crc32.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101111;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32_imm_reg_W_I8 : BedrockForm<"CRC32", 5, (outs GPR64:$dst), (ins imm_i8_w16:$src, GPR64:$dst_in),
    "crc32.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101111;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32_imm_reg_W_I16 : BedrockForm<"CRC32", 5, (outs GPR64:$dst), (ins imm_i16_w16:$src, GPR64:$dst_in),
    "crc32.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101111;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32_imm_reg_W_I32 : BedrockForm<"CRC32", 5, (outs GPR64:$dst), (ins imm_i32_w16:$src, GPR64:$dst_in),
    "crc32.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101111;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32_imm_reg_W_I64 : BedrockForm<"CRC32", 5, (outs GPR64:$dst), (ins imm_i64_w16:$src, GPR64:$dst_in),
    "crc32.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101111;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32_imm_reg_L_I8 : BedrockForm<"CRC32", 5, (outs GPR64:$dst), (ins imm_i8_w32:$src, GPR64:$dst_in),
    "crc32.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101111;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32_imm_reg_L_I16 : BedrockForm<"CRC32", 5, (outs GPR64:$dst), (ins imm_i16_w32:$src, GPR64:$dst_in),
    "crc32.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101111;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32_imm_reg_L_I32 : BedrockForm<"CRC32", 5, (outs GPR64:$dst), (ins imm_i32_w32:$src, GPR64:$dst_in),
    "crc32.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101111;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32_imm_reg_L_I64 : BedrockForm<"CRC32", 5, (outs GPR64:$dst), (ins imm_i64_w32:$src, GPR64:$dst_in),
    "crc32.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101111;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32_imm_reg_Q_I8 : BedrockForm<"CRC32", 5, (outs GPR64:$dst), (ins imm_i8_w64:$src, GPR64:$dst_in),
    "crc32.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101111;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32_imm_reg_Q_I16 : BedrockForm<"CRC32", 5, (outs GPR64:$dst), (ins imm_i16_w64:$src, GPR64:$dst_in),
    "crc32.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101111;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32_imm_reg_Q_I32 : BedrockForm<"CRC32", 5, (outs GPR64:$dst), (ins imm_i32_w64:$src, GPR64:$dst_in),
    "crc32.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101111;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def CRC32_imm_reg_Q_I64 : BedrockForm<"CRC32", 5, (outs GPR64:$dst), (ins imm_i64_w64:$src, GPR64:$dst_in),
    "crc32.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100101111;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def CTS_ea_reg_B : BedrockForm<"CTS", 4, (outs GPR64:$dst), (ins mem_1:$src),
    "cts.b\t$src, $dst", ""> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001010;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b110;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CTS_ea_reg_W : BedrockForm<"CTS", 4, (outs GPR64:$dst), (ins mem_2:$src),
    "cts.w\t$src, $dst", ""> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001010;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b110;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CTS_ea_reg_L : BedrockForm<"CTS", 4, (outs GPR64:$dst), (ins mem_4:$src),
    "cts.l\t$src, $dst", ""> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001010;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b110;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CTS_ea_reg_Q : BedrockForm<"CTS", 4, (outs GPR64:$dst), (ins mem_8:$src),
    "cts.q\t$src, $dst", ""> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001010;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b110;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CTS_imm_reg_B_I8 : BedrockForm<"CTS", 5, (outs GPR64:$dst), (ins imm_i8_w8:$src),
    "cts.b\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110001;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CTS_imm_reg_B_I16 : BedrockForm<"CTS", 5, (outs GPR64:$dst), (ins imm_i16_w8:$src),
    "cts.b\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110001;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def CTS_imm_reg_B_I32 : BedrockForm<"CTS", 5, (outs GPR64:$dst), (ins imm_i32_w8:$src),
    "cts.b\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110001;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def CTS_imm_reg_B_I64 : BedrockForm<"CTS", 5, (outs GPR64:$dst), (ins imm_i64_w8:$src),
    "cts.b\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110001;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def CTS_imm_reg_W_I8 : BedrockForm<"CTS", 5, (outs GPR64:$dst), (ins imm_i8_w16:$src),
    "cts.w\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110001;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CTS_imm_reg_W_I16 : BedrockForm<"CTS", 5, (outs GPR64:$dst), (ins imm_i16_w16:$src),
    "cts.w\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110001;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def CTS_imm_reg_W_I32 : BedrockForm<"CTS", 5, (outs GPR64:$dst), (ins imm_i32_w16:$src),
    "cts.w\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110001;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def CTS_imm_reg_W_I64 : BedrockForm<"CTS", 5, (outs GPR64:$dst), (ins imm_i64_w16:$src),
    "cts.w\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110001;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def CTS_imm_reg_L_I8 : BedrockForm<"CTS", 5, (outs GPR64:$dst), (ins imm_i8_w32:$src),
    "cts.l\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110001;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CTS_imm_reg_L_I16 : BedrockForm<"CTS", 5, (outs GPR64:$dst), (ins imm_i16_w32:$src),
    "cts.l\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110001;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def CTS_imm_reg_L_I32 : BedrockForm<"CTS", 5, (outs GPR64:$dst), (ins imm_i32_w32:$src),
    "cts.l\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110001;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def CTS_imm_reg_L_I64 : BedrockForm<"CTS", 5, (outs GPR64:$dst), (ins imm_i64_w32:$src),
    "cts.l\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110001;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def CTS_imm_reg_Q_I8 : BedrockForm<"CTS", 5, (outs GPR64:$dst), (ins imm_i8_w64:$src),
    "cts.q\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110001;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CTS_imm_reg_Q_I16 : BedrockForm<"CTS", 5, (outs GPR64:$dst), (ins imm_i16_w64:$src),
    "cts.q\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110001;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def CTS_imm_reg_Q_I32 : BedrockForm<"CTS", 5, (outs GPR64:$dst), (ins imm_i32_w64:$src),
    "cts.q\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110001;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def CTS_imm_reg_Q_I64 : BedrockForm<"CTS", 5, (outs GPR64:$dst), (ins imm_i64_w64:$src),
    "cts.q\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110001;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def CTS_reg_reg_B : BedrockForm<"CTS", 3, (outs GPR64:$dst), (ins GPR64:$src),
    "cts.b\t$src, $dst", ""> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10010;
  let Inst{12-11} = 0b00;
  let Inst{10-8} = 0b110;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def CTS_reg_reg_W : BedrockForm<"CTS", 3, (outs GPR64:$dst), (ins GPR64:$src),
    "cts.w\t$src, $dst", ""> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10010;
  let Inst{12-11} = 0b01;
  let Inst{10-8} = 0b110;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def CTS_reg_reg_L : BedrockForm<"CTS", 3, (outs GPR64:$dst), (ins GPR64:$src),
    "cts.l\t$src, $dst", ""> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10010;
  let Inst{12-11} = 0b10;
  let Inst{10-8} = 0b110;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def CTS_reg_reg_Q : BedrockForm<"CTS", 3, (outs GPR64:$dst), (ins GPR64:$src),
    "cts.q\t$src, $dst", ""> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10010;
  let Inst{12-11} = 0b11;
  let Inst{10-8} = 0b110;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def CTZ_ea_reg_B : BedrockForm<"CTZ", 4, (outs GPR64:$dst), (ins mem_1:$src),
    "ctz.b\t$src, $dst", ""> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001010;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b111;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CTZ_ea_reg_W : BedrockForm<"CTZ", 4, (outs GPR64:$dst), (ins mem_2:$src),
    "ctz.w\t$src, $dst", ""> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001010;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b111;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CTZ_ea_reg_L : BedrockForm<"CTZ", 4, (outs GPR64:$dst), (ins mem_4:$src),
    "ctz.l\t$src, $dst", ""> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001010;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b111;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CTZ_ea_reg_Q : BedrockForm<"CTZ", 4, (outs GPR64:$dst), (ins mem_8:$src),
    "ctz.q\t$src, $dst", ""> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001010;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b111;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CTZ_imm_reg_B_I8 : BedrockForm<"CTZ", 5, (outs GPR64:$dst), (ins imm_i8_w8:$src),
    "ctz.b\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110010;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CTZ_imm_reg_B_I16 : BedrockForm<"CTZ", 5, (outs GPR64:$dst), (ins imm_i16_w8:$src),
    "ctz.b\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110010;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def CTZ_imm_reg_B_I32 : BedrockForm<"CTZ", 5, (outs GPR64:$dst), (ins imm_i32_w8:$src),
    "ctz.b\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110010;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def CTZ_imm_reg_B_I64 : BedrockForm<"CTZ", 5, (outs GPR64:$dst), (ins imm_i64_w8:$src),
    "ctz.b\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110010;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def CTZ_imm_reg_W_I8 : BedrockForm<"CTZ", 5, (outs GPR64:$dst), (ins imm_i8_w16:$src),
    "ctz.w\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110010;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CTZ_imm_reg_W_I16 : BedrockForm<"CTZ", 5, (outs GPR64:$dst), (ins imm_i16_w16:$src),
    "ctz.w\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110010;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def CTZ_imm_reg_W_I32 : BedrockForm<"CTZ", 5, (outs GPR64:$dst), (ins imm_i32_w16:$src),
    "ctz.w\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110010;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def CTZ_imm_reg_W_I64 : BedrockForm<"CTZ", 5, (outs GPR64:$dst), (ins imm_i64_w16:$src),
    "ctz.w\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110010;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def CTZ_imm_reg_L_I8 : BedrockForm<"CTZ", 5, (outs GPR64:$dst), (ins imm_i8_w32:$src),
    "ctz.l\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110010;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CTZ_imm_reg_L_I16 : BedrockForm<"CTZ", 5, (outs GPR64:$dst), (ins imm_i16_w32:$src),
    "ctz.l\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110010;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def CTZ_imm_reg_L_I32 : BedrockForm<"CTZ", 5, (outs GPR64:$dst), (ins imm_i32_w32:$src),
    "ctz.l\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110010;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def CTZ_imm_reg_L_I64 : BedrockForm<"CTZ", 5, (outs GPR64:$dst), (ins imm_i64_w32:$src),
    "ctz.l\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110010;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def CTZ_imm_reg_Q_I8 : BedrockForm<"CTZ", 5, (outs GPR64:$dst), (ins imm_i8_w64:$src),
    "ctz.q\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110010;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def CTZ_imm_reg_Q_I16 : BedrockForm<"CTZ", 5, (outs GPR64:$dst), (ins imm_i16_w64:$src),
    "ctz.q\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110010;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def CTZ_imm_reg_Q_I32 : BedrockForm<"CTZ", 5, (outs GPR64:$dst), (ins imm_i32_w64:$src),
    "ctz.q\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110010;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def CTZ_imm_reg_Q_I64 : BedrockForm<"CTZ", 5, (outs GPR64:$dst), (ins imm_i64_w64:$src),
    "ctz.q\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110010;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def CTZ_reg_reg_B : BedrockForm<"CTZ", 3, (outs GPR64:$dst), (ins GPR64:$src),
    "ctz.b\t$src, $dst", ""> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10010;
  let Inst{12-11} = 0b00;
  let Inst{10-8} = 0b111;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def CTZ_reg_reg_W : BedrockForm<"CTZ", 3, (outs GPR64:$dst), (ins GPR64:$src),
    "ctz.w\t$src, $dst", ""> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10010;
  let Inst{12-11} = 0b01;
  let Inst{10-8} = 0b111;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def CTZ_reg_reg_L : BedrockForm<"CTZ", 3, (outs GPR64:$dst), (ins GPR64:$src),
    "ctz.l\t$src, $dst", ""> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10010;
  let Inst{12-11} = 0b10;
  let Inst{10-8} = 0b111;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def CTZ_reg_reg_Q : BedrockForm<"CTZ", 3, (outs GPR64:$dst), (ins GPR64:$src),
    "ctz.q\t$src, $dst", ""> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10010;
  let Inst{12-11} = 0b11;
  let Inst{10-8} = 0b111;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def DECF_reg_B : BedrockForm<"DECF", 3, (outs GPR64:$dst), (ins GPR64:$dst_in),
    "decf.b\t$dst", "$dst = $dst_in"> {
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-8} = 0b1110110000;
  let Inst{7-6} = 0b00;
  let Inst{5-4} = 0b00;
  let Inst{3-0} = dst{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def DECF_reg_W : BedrockForm<"DECF", 3, (outs GPR64:$dst), (ins GPR64:$dst_in),
    "decf.w\t$dst", "$dst = $dst_in"> {
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-8} = 0b1110110000;
  let Inst{7-6} = 0b01;
  let Inst{5-4} = 0b00;
  let Inst{3-0} = dst{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def DECF_reg_L : BedrockForm<"DECF", 3, (outs GPR64:$dst), (ins GPR64:$dst_in),
    "decf.l\t$dst", "$dst = $dst_in"> {
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-8} = 0b1110110000;
  let Inst{7-6} = 0b10;
  let Inst{5-4} = 0b00;
  let Inst{3-0} = dst{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def DECF_reg_Q : BedrockForm<"DECF", 3, (outs GPR64:$dst), (ins GPR64:$dst_in),
    "decf.q\t$dst", "$dst = $dst_in"> {
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-8} = 0b1110110000;
  let Inst{7-6} = 0b11;
  let Inst{5-4} = 0b00;
  let Inst{3-0} = dst{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def DEC_ea_B : BedrockForm<"DEC", 3, (outs), (ins mem_1:$dst),
    "dec.b\t$dst", ""> {
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b00;
  let Inst{10-7} = 0b1000;
  let Inst{6-0} = dst{6-0};
  let EALow = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def DEC_ea_W : BedrockForm<"DEC", 3, (outs), (ins mem_2:$dst),
    "dec.w\t$dst", ""> {
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b01;
  let Inst{10-7} = 0b1000;
  let Inst{6-0} = dst{6-0};
  let EALow = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def DEC_ea_L : BedrockForm<"DEC", 3, (outs), (ins mem_4:$dst),
    "dec.l\t$dst", ""> {
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b10;
  let Inst{10-7} = 0b1000;
  let Inst{6-0} = dst{6-0};
  let EALow = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def DEC_ea_Q : BedrockForm<"DEC", 3, (outs), (ins mem_8:$dst),
    "dec.q\t$dst", ""> {
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b11;
  let Inst{10-7} = 0b1000;
  let Inst{6-0} = dst{6-0};
  let EALow = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def DEC_reg_L : BedrockForm<"DEC", 2, (outs GPR64:$dst), (ins GPR64:$dst_in),
    "dec.l\t$dst", "$dst = $dst_in"> {
  bits<4> dst;
  let Inst{15-9} = 0b1010100;
  let Inst{8} = 0b0;
  let Inst{7-4} = 0b0001;
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def DEC_reg_Q : BedrockForm<"DEC", 2, (outs GPR64:$dst), (ins GPR64:$dst_in),
    "dec.q\t$dst", "$dst = $dst_in"> {
  bits<4> dst;
  let Inst{15-9} = 0b1010100;
  let Inst{8} = 0b1;
  let Inst{7-4} = 0b0001;
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODS_ea_regs_B : BedrockForm<"DIVMODS", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins mem_1:$src, GPR64:$quotient_in),
    "divmods.b\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<7> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010001;
  let Inst{19-18} = 0b00;
  let Inst{17-15} = 0b000;
  let Inst{14-11} = quotient{3-0};
  let Inst{10-7} = remainder{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 2;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODS_ea_regs_W : BedrockForm<"DIVMODS", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins mem_2:$src, GPR64:$quotient_in),
    "divmods.w\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<7> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010001;
  let Inst{19-18} = 0b01;
  let Inst{17-15} = 0b000;
  let Inst{14-11} = quotient{3-0};
  let Inst{10-7} = remainder{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 2;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODS_ea_regs_L : BedrockForm<"DIVMODS", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins mem_4:$src, GPR64:$quotient_in),
    "divmods.l\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<7> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010001;
  let Inst{19-18} = 0b10;
  let Inst{17-15} = 0b000;
  let Inst{14-11} = quotient{3-0};
  let Inst{10-7} = remainder{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 2;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODS_ea_regs_Q : BedrockForm<"DIVMODS", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins mem_8:$src, GPR64:$quotient_in),
    "divmods.q\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<7> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010001;
  let Inst{19-18} = 0b11;
  let Inst{17-15} = 0b000;
  let Inst{14-11} = quotient{3-0};
  let Inst{10-7} = remainder{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 2;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODS_imm_regs_B_I8 : BedrockForm<"DIVMODS", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins imm_i8_w8:$src, GPR64:$quotient_in),
    "divmods.b\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<0> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001100;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = quotient{3-0};
  let Inst{5-2} = remainder{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODS_imm_regs_B_I16 : BedrockForm<"DIVMODS", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins imm_i16_w8:$src, GPR64:$quotient_in),
    "divmods.b\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<0> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001100;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = quotient{3-0};
  let Inst{5-2} = remainder{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODS_imm_regs_B_I32 : BedrockForm<"DIVMODS", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins imm_i32_w8:$src, GPR64:$quotient_in),
    "divmods.b\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<0> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001100;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = quotient{3-0};
  let Inst{5-2} = remainder{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODS_imm_regs_B_I64 : BedrockForm<"DIVMODS", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins imm_i64_w8:$src, GPR64:$quotient_in),
    "divmods.b\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<0> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001100;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = quotient{3-0};
  let Inst{5-2} = remainder{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODS_imm_regs_W_I8 : BedrockForm<"DIVMODS", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins imm_i8_w16:$src, GPR64:$quotient_in),
    "divmods.w\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<0> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001100;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = quotient{3-0};
  let Inst{5-2} = remainder{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODS_imm_regs_W_I16 : BedrockForm<"DIVMODS", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins imm_i16_w16:$src, GPR64:$quotient_in),
    "divmods.w\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<0> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001100;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = quotient{3-0};
  let Inst{5-2} = remainder{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODS_imm_regs_W_I32 : BedrockForm<"DIVMODS", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins imm_i32_w16:$src, GPR64:$quotient_in),
    "divmods.w\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<0> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001100;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = quotient{3-0};
  let Inst{5-2} = remainder{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODS_imm_regs_W_I64 : BedrockForm<"DIVMODS", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins imm_i64_w16:$src, GPR64:$quotient_in),
    "divmods.w\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<0> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001100;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = quotient{3-0};
  let Inst{5-2} = remainder{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODS_imm_regs_L_I8 : BedrockForm<"DIVMODS", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins imm_i8_w32:$src, GPR64:$quotient_in),
    "divmods.l\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<0> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001100;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = quotient{3-0};
  let Inst{5-2} = remainder{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODS_imm_regs_L_I16 : BedrockForm<"DIVMODS", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins imm_i16_w32:$src, GPR64:$quotient_in),
    "divmods.l\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<0> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001100;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = quotient{3-0};
  let Inst{5-2} = remainder{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODS_imm_regs_L_I32 : BedrockForm<"DIVMODS", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins imm_i32_w32:$src, GPR64:$quotient_in),
    "divmods.l\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<0> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001100;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = quotient{3-0};
  let Inst{5-2} = remainder{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODS_imm_regs_L_I64 : BedrockForm<"DIVMODS", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins imm_i64_w32:$src, GPR64:$quotient_in),
    "divmods.l\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<0> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001100;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = quotient{3-0};
  let Inst{5-2} = remainder{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODS_imm_regs_Q_I8 : BedrockForm<"DIVMODS", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins imm_i8_w64:$src, GPR64:$quotient_in),
    "divmods.q\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<0> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001100;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = quotient{3-0};
  let Inst{5-2} = remainder{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODS_imm_regs_Q_I16 : BedrockForm<"DIVMODS", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins imm_i16_w64:$src, GPR64:$quotient_in),
    "divmods.q\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<0> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001100;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = quotient{3-0};
  let Inst{5-2} = remainder{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODS_imm_regs_Q_I32 : BedrockForm<"DIVMODS", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins imm_i32_w64:$src, GPR64:$quotient_in),
    "divmods.q\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<0> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001100;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = quotient{3-0};
  let Inst{5-2} = remainder{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODS_imm_regs_Q_I64 : BedrockForm<"DIVMODS", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins imm_i64_w64:$src, GPR64:$quotient_in),
    "divmods.q\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<0> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001100;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = quotient{3-0};
  let Inst{5-2} = remainder{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODS_regs_B : BedrockForm<"DIVMODS", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins GPR64:$src, GPR64:$quotient_in),
    "divmods.b\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<4> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b00;
  let Inst{17-12} = 0b001000;
  let Inst{11-8} = src{3-0};
  let Inst{7-4} = quotient{3-0};
  let Inst{3-0} = remainder{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODS_regs_W : BedrockForm<"DIVMODS", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins GPR64:$src, GPR64:$quotient_in),
    "divmods.w\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<4> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b01;
  let Inst{17-12} = 0b001000;
  let Inst{11-8} = src{3-0};
  let Inst{7-4} = quotient{3-0};
  let Inst{3-0} = remainder{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODS_regs_L : BedrockForm<"DIVMODS", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins GPR64:$src, GPR64:$quotient_in),
    "divmods.l\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<4> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b10;
  let Inst{17-12} = 0b001000;
  let Inst{11-8} = src{3-0};
  let Inst{7-4} = quotient{3-0};
  let Inst{3-0} = remainder{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODS_regs_Q : BedrockForm<"DIVMODS", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins GPR64:$src, GPR64:$quotient_in),
    "divmods.q\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<4> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b11;
  let Inst{17-12} = 0b001000;
  let Inst{11-8} = src{3-0};
  let Inst{7-4} = quotient{3-0};
  let Inst{3-0} = remainder{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODU_ea_regs_B : BedrockForm<"DIVMODU", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins mem_1:$src, GPR64:$quotient_in),
    "divmodu.b\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<7> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010001;
  let Inst{19-18} = 0b00;
  let Inst{17-15} = 0b001;
  let Inst{14-11} = quotient{3-0};
  let Inst{10-7} = remainder{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 2;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODU_ea_regs_W : BedrockForm<"DIVMODU", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins mem_2:$src, GPR64:$quotient_in),
    "divmodu.w\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<7> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010001;
  let Inst{19-18} = 0b01;
  let Inst{17-15} = 0b001;
  let Inst{14-11} = quotient{3-0};
  let Inst{10-7} = remainder{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 2;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODU_ea_regs_L : BedrockForm<"DIVMODU", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins mem_4:$src, GPR64:$quotient_in),
    "divmodu.l\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<7> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010001;
  let Inst{19-18} = 0b10;
  let Inst{17-15} = 0b001;
  let Inst{14-11} = quotient{3-0};
  let Inst{10-7} = remainder{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 2;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODU_ea_regs_Q : BedrockForm<"DIVMODU", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins mem_8:$src, GPR64:$quotient_in),
    "divmodu.q\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<7> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010001;
  let Inst{19-18} = 0b11;
  let Inst{17-15} = 0b001;
  let Inst{14-11} = quotient{3-0};
  let Inst{10-7} = remainder{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 2;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODU_imm_regs_B_I8 : BedrockForm<"DIVMODU", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins imm_i8_w8:$src, GPR64:$quotient_in),
    "divmodu.b\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<0> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001101;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = quotient{3-0};
  let Inst{5-2} = remainder{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODU_imm_regs_B_I16 : BedrockForm<"DIVMODU", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins imm_i16_w8:$src, GPR64:$quotient_in),
    "divmodu.b\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<0> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001101;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = quotient{3-0};
  let Inst{5-2} = remainder{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODU_imm_regs_B_I32 : BedrockForm<"DIVMODU", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins imm_i32_w8:$src, GPR64:$quotient_in),
    "divmodu.b\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<0> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001101;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = quotient{3-0};
  let Inst{5-2} = remainder{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODU_imm_regs_B_I64 : BedrockForm<"DIVMODU", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins imm_i64_w8:$src, GPR64:$quotient_in),
    "divmodu.b\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<0> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001101;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = quotient{3-0};
  let Inst{5-2} = remainder{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODU_imm_regs_W_I8 : BedrockForm<"DIVMODU", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins imm_i8_w16:$src, GPR64:$quotient_in),
    "divmodu.w\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<0> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001101;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = quotient{3-0};
  let Inst{5-2} = remainder{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODU_imm_regs_W_I16 : BedrockForm<"DIVMODU", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins imm_i16_w16:$src, GPR64:$quotient_in),
    "divmodu.w\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<0> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001101;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = quotient{3-0};
  let Inst{5-2} = remainder{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODU_imm_regs_W_I32 : BedrockForm<"DIVMODU", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins imm_i32_w16:$src, GPR64:$quotient_in),
    "divmodu.w\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<0> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001101;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = quotient{3-0};
  let Inst{5-2} = remainder{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODU_imm_regs_W_I64 : BedrockForm<"DIVMODU", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins imm_i64_w16:$src, GPR64:$quotient_in),
    "divmodu.w\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<0> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001101;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = quotient{3-0};
  let Inst{5-2} = remainder{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODU_imm_regs_L_I8 : BedrockForm<"DIVMODU", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins imm_i8_w32:$src, GPR64:$quotient_in),
    "divmodu.l\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<0> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001101;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = quotient{3-0};
  let Inst{5-2} = remainder{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODU_imm_regs_L_I16 : BedrockForm<"DIVMODU", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins imm_i16_w32:$src, GPR64:$quotient_in),
    "divmodu.l\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<0> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001101;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = quotient{3-0};
  let Inst{5-2} = remainder{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODU_imm_regs_L_I32 : BedrockForm<"DIVMODU", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins imm_i32_w32:$src, GPR64:$quotient_in),
    "divmodu.l\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<0> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001101;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = quotient{3-0};
  let Inst{5-2} = remainder{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODU_imm_regs_L_I64 : BedrockForm<"DIVMODU", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins imm_i64_w32:$src, GPR64:$quotient_in),
    "divmodu.l\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<0> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001101;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = quotient{3-0};
  let Inst{5-2} = remainder{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODU_imm_regs_Q_I8 : BedrockForm<"DIVMODU", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins imm_i8_w64:$src, GPR64:$quotient_in),
    "divmodu.q\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<0> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001101;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = quotient{3-0};
  let Inst{5-2} = remainder{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODU_imm_regs_Q_I16 : BedrockForm<"DIVMODU", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins imm_i16_w64:$src, GPR64:$quotient_in),
    "divmodu.q\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<0> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001101;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = quotient{3-0};
  let Inst{5-2} = remainder{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODU_imm_regs_Q_I32 : BedrockForm<"DIVMODU", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins imm_i32_w64:$src, GPR64:$quotient_in),
    "divmodu.q\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<0> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001101;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = quotient{3-0};
  let Inst{5-2} = remainder{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODU_imm_regs_Q_I64 : BedrockForm<"DIVMODU", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins imm_i64_w64:$src, GPR64:$quotient_in),
    "divmodu.q\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<0> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001101;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = quotient{3-0};
  let Inst{5-2} = remainder{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODU_regs_B : BedrockForm<"DIVMODU", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins GPR64:$src, GPR64:$quotient_in),
    "divmodu.b\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<4> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b00;
  let Inst{17-12} = 0b001001;
  let Inst{11-8} = src{3-0};
  let Inst{7-4} = quotient{3-0};
  let Inst{3-0} = remainder{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODU_regs_W : BedrockForm<"DIVMODU", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins GPR64:$src, GPR64:$quotient_in),
    "divmodu.w\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<4> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b01;
  let Inst{17-12} = 0b001001;
  let Inst{11-8} = src{3-0};
  let Inst{7-4} = quotient{3-0};
  let Inst{3-0} = remainder{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODU_regs_L : BedrockForm<"DIVMODU", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins GPR64:$src, GPR64:$quotient_in),
    "divmodu.l\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<4> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b10;
  let Inst{17-12} = 0b001001;
  let Inst{11-8} = src{3-0};
  let Inst{7-4} = quotient{3-0};
  let Inst{3-0} = remainder{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def DIVMODU_regs_Q : BedrockForm<"DIVMODU", 5, (outs GPR64:$quotient, GPR64:$remainder), (ins GPR64:$src, GPR64:$quotient_in),
    "divmodu.q\t$src, $quotient, $remainder", "$quotient = $quotient_in"> {
  bits<4> src;
  bits<4> quotient;
  bits<4> remainder;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000000;
  let Inst{19-18} = 0b11;
  let Inst{17-12} = 0b001001;
  let Inst{11-8} = src{3-0};
  let Inst{7-4} = quotient{3-0};
  let Inst{3-0} = remainder{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def DIVS_ea_reg_B : BedrockForm<"DIVS", 4, (outs GPR64:$dst), (ins mem_1:$src, GPR64:$dst_in),
    "divs.b\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001011;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b000;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVS_ea_reg_W : BedrockForm<"DIVS", 4, (outs GPR64:$dst), (ins mem_2:$src, GPR64:$dst_in),
    "divs.w\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001011;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b000;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVS_ea_reg_L : BedrockForm<"DIVS", 4, (outs GPR64:$dst), (ins mem_4:$src, GPR64:$dst_in),
    "divs.l\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001011;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b000;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVS_ea_reg_Q : BedrockForm<"DIVS", 4, (outs GPR64:$dst), (ins mem_8:$src, GPR64:$dst_in),
    "divs.q\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001011;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b000;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVS_imm_reg_B_I8 : BedrockForm<"DIVS", 5, (outs GPR64:$dst), (ins imm_i8_w8:$src, GPR64:$dst_in),
    "divs.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110011;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVS_imm_reg_B_I16 : BedrockForm<"DIVS", 5, (outs GPR64:$dst), (ins imm_i16_w8:$src, GPR64:$dst_in),
    "divs.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110011;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVS_imm_reg_B_I32 : BedrockForm<"DIVS", 5, (outs GPR64:$dst), (ins imm_i32_w8:$src, GPR64:$dst_in),
    "divs.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110011;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVS_imm_reg_B_I64 : BedrockForm<"DIVS", 5, (outs GPR64:$dst), (ins imm_i64_w8:$src, GPR64:$dst_in),
    "divs.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110011;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVS_imm_reg_W_I8 : BedrockForm<"DIVS", 5, (outs GPR64:$dst), (ins imm_i8_w16:$src, GPR64:$dst_in),
    "divs.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110011;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVS_imm_reg_W_I16 : BedrockForm<"DIVS", 5, (outs GPR64:$dst), (ins imm_i16_w16:$src, GPR64:$dst_in),
    "divs.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110011;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVS_imm_reg_W_I32 : BedrockForm<"DIVS", 5, (outs GPR64:$dst), (ins imm_i32_w16:$src, GPR64:$dst_in),
    "divs.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110011;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVS_imm_reg_W_I64 : BedrockForm<"DIVS", 5, (outs GPR64:$dst), (ins imm_i64_w16:$src, GPR64:$dst_in),
    "divs.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110011;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVS_imm_reg_L_I8 : BedrockForm<"DIVS", 5, (outs GPR64:$dst), (ins imm_i8_w32:$src, GPR64:$dst_in),
    "divs.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110011;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVS_imm_reg_L_I16 : BedrockForm<"DIVS", 5, (outs GPR64:$dst), (ins imm_i16_w32:$src, GPR64:$dst_in),
    "divs.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110011;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVS_imm_reg_L_I32 : BedrockForm<"DIVS", 5, (outs GPR64:$dst), (ins imm_i32_w32:$src, GPR64:$dst_in),
    "divs.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110011;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVS_imm_reg_L_I64 : BedrockForm<"DIVS", 5, (outs GPR64:$dst), (ins imm_i64_w32:$src, GPR64:$dst_in),
    "divs.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110011;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVS_imm_reg_Q_I8 : BedrockForm<"DIVS", 5, (outs GPR64:$dst), (ins imm_i8_w64:$src, GPR64:$dst_in),
    "divs.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110011;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVS_imm_reg_Q_I16 : BedrockForm<"DIVS", 5, (outs GPR64:$dst), (ins imm_i16_w64:$src, GPR64:$dst_in),
    "divs.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110011;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVS_imm_reg_Q_I32 : BedrockForm<"DIVS", 5, (outs GPR64:$dst), (ins imm_i32_w64:$src, GPR64:$dst_in),
    "divs.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110011;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVS_imm_reg_Q_I64 : BedrockForm<"DIVS", 5, (outs GPR64:$dst), (ins imm_i64_w64:$src, GPR64:$dst_in),
    "divs.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110011;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVS_reg_reg_B : BedrockForm<"DIVS", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "divs.b\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10011;
  let Inst{12-11} = 0b00;
  let Inst{10-8} = 0b000;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def DIVS_reg_reg_W : BedrockForm<"DIVS", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "divs.w\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10011;
  let Inst{12-11} = 0b01;
  let Inst{10-8} = 0b000;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def DIVS_reg_reg_L : BedrockForm<"DIVS", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "divs.l\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10011;
  let Inst{12-11} = 0b10;
  let Inst{10-8} = 0b000;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def DIVS_reg_reg_Q : BedrockForm<"DIVS", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "divs.q\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10011;
  let Inst{12-11} = 0b11;
  let Inst{10-8} = 0b000;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def DIVU_ea_reg_B : BedrockForm<"DIVU", 4, (outs GPR64:$dst), (ins mem_1:$src, GPR64:$dst_in),
    "divu.b\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001011;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b001;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVU_ea_reg_W : BedrockForm<"DIVU", 4, (outs GPR64:$dst), (ins mem_2:$src, GPR64:$dst_in),
    "divu.w\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001011;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b001;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVU_ea_reg_L : BedrockForm<"DIVU", 4, (outs GPR64:$dst), (ins mem_4:$src, GPR64:$dst_in),
    "divu.l\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001011;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b001;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVU_ea_reg_Q : BedrockForm<"DIVU", 4, (outs GPR64:$dst), (ins mem_8:$src, GPR64:$dst_in),
    "divu.q\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001011;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b001;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVU_imm_reg_B_I8 : BedrockForm<"DIVU", 5, (outs GPR64:$dst), (ins imm_i8_w8:$src, GPR64:$dst_in),
    "divu.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110100;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVU_imm_reg_B_I16 : BedrockForm<"DIVU", 5, (outs GPR64:$dst), (ins imm_i16_w8:$src, GPR64:$dst_in),
    "divu.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110100;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVU_imm_reg_B_I32 : BedrockForm<"DIVU", 5, (outs GPR64:$dst), (ins imm_i32_w8:$src, GPR64:$dst_in),
    "divu.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110100;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVU_imm_reg_B_I64 : BedrockForm<"DIVU", 5, (outs GPR64:$dst), (ins imm_i64_w8:$src, GPR64:$dst_in),
    "divu.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110100;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVU_imm_reg_W_I8 : BedrockForm<"DIVU", 5, (outs GPR64:$dst), (ins imm_i8_w16:$src, GPR64:$dst_in),
    "divu.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110100;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVU_imm_reg_W_I16 : BedrockForm<"DIVU", 5, (outs GPR64:$dst), (ins imm_i16_w16:$src, GPR64:$dst_in),
    "divu.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110100;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVU_imm_reg_W_I32 : BedrockForm<"DIVU", 5, (outs GPR64:$dst), (ins imm_i32_w16:$src, GPR64:$dst_in),
    "divu.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110100;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVU_imm_reg_W_I64 : BedrockForm<"DIVU", 5, (outs GPR64:$dst), (ins imm_i64_w16:$src, GPR64:$dst_in),
    "divu.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110100;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVU_imm_reg_L_I8 : BedrockForm<"DIVU", 5, (outs GPR64:$dst), (ins imm_i8_w32:$src, GPR64:$dst_in),
    "divu.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110100;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVU_imm_reg_L_I16 : BedrockForm<"DIVU", 5, (outs GPR64:$dst), (ins imm_i16_w32:$src, GPR64:$dst_in),
    "divu.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110100;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVU_imm_reg_L_I32 : BedrockForm<"DIVU", 5, (outs GPR64:$dst), (ins imm_i32_w32:$src, GPR64:$dst_in),
    "divu.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110100;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVU_imm_reg_L_I64 : BedrockForm<"DIVU", 5, (outs GPR64:$dst), (ins imm_i64_w32:$src, GPR64:$dst_in),
    "divu.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110100;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVU_imm_reg_Q_I8 : BedrockForm<"DIVU", 5, (outs GPR64:$dst), (ins imm_i8_w64:$src, GPR64:$dst_in),
    "divu.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110100;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVU_imm_reg_Q_I16 : BedrockForm<"DIVU", 5, (outs GPR64:$dst), (ins imm_i16_w64:$src, GPR64:$dst_in),
    "divu.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110100;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVU_imm_reg_Q_I32 : BedrockForm<"DIVU", 5, (outs GPR64:$dst), (ins imm_i32_w64:$src, GPR64:$dst_in),
    "divu.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110100;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVU_imm_reg_Q_I64 : BedrockForm<"DIVU", 5, (outs GPR64:$dst), (ins imm_i64_w64:$src, GPR64:$dst_in),
    "divu.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110100;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def DIVU_reg_reg_B : BedrockForm<"DIVU", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "divu.b\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10011;
  let Inst{12-11} = 0b00;
  let Inst{10-8} = 0b001;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def DIVU_reg_reg_W : BedrockForm<"DIVU", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "divu.w\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10011;
  let Inst{12-11} = 0b01;
  let Inst{10-8} = 0b001;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def DIVU_reg_reg_L : BedrockForm<"DIVU", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "divu.l\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10011;
  let Inst{12-11} = 0b10;
  let Inst{10-8} = 0b001;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def DIVU_reg_reg_Q : BedrockForm<"DIVU", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "divu.q\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10011;
  let Inst{12-11} = 0b11;
  let Inst{10-8} = 0b001;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def DJcc_rel_B_I8 : BedrockForm<"DJcc", 4, (outs GPR64:$counter), (ins cc_fffd:$cc, GPR64:$counter_in, rel_i8:$target),
    "dj${cc}.b\t$counter, $target", "$counter = $counter_in"> {
  bits<4> cc;
  bits<4> counter;
  bits<0> target;
  let Inst{31-30} = 0b11;
  let Inst{25-11} = 0b111101000100000;
  let Inst{10} = 0b0;
  let Inst{9-8} = 0b00;
  let Inst{7-4} = cc{3-0};
  let Inst{3-0} = counter{3-0};
  let Payload0 = 3;
  let Payload0Bytes = 1;
  let isBranch = 1;
  let isTerminator = 1;
}

def DJcc_rel_B_I16 : BedrockForm<"DJcc", 4, (outs GPR64:$counter), (ins cc_fffd:$cc, GPR64:$counter_in, rel_i16:$target),
    "dj${cc}.b\t$counter, $target", "$counter = $counter_in"> {
  bits<4> cc;
  bits<4> counter;
  bits<0> target;
  let Inst{31-30} = 0b11;
  let Inst{25-11} = 0b111101000100000;
  let Inst{10} = 0b1;
  let Inst{9-8} = 0b00;
  let Inst{7-4} = cc{3-0};
  let Inst{3-0} = counter{3-0};
  let Payload0 = 3;
  let Payload0Bytes = 2;
  let isBranch = 1;
  let isTerminator = 1;
}

def DJcc_rel_W_I8 : BedrockForm<"DJcc", 4, (outs GPR64:$counter), (ins cc_fffd:$cc, GPR64:$counter_in, rel_i8:$target),
    "dj${cc}.w\t$counter, $target", "$counter = $counter_in"> {
  bits<4> cc;
  bits<4> counter;
  bits<0> target;
  let Inst{31-30} = 0b11;
  let Inst{25-11} = 0b111101000100000;
  let Inst{10} = 0b0;
  let Inst{9-8} = 0b01;
  let Inst{7-4} = cc{3-0};
  let Inst{3-0} = counter{3-0};
  let Payload0 = 3;
  let Payload0Bytes = 1;
  let isBranch = 1;
  let isTerminator = 1;
}

def DJcc_rel_W_I16 : BedrockForm<"DJcc", 4, (outs GPR64:$counter), (ins cc_fffd:$cc, GPR64:$counter_in, rel_i16:$target),
    "dj${cc}.w\t$counter, $target", "$counter = $counter_in"> {
  bits<4> cc;
  bits<4> counter;
  bits<0> target;
  let Inst{31-30} = 0b11;
  let Inst{25-11} = 0b111101000100000;
  let Inst{10} = 0b1;
  let Inst{9-8} = 0b01;
  let Inst{7-4} = cc{3-0};
  let Inst{3-0} = counter{3-0};
  let Payload0 = 3;
  let Payload0Bytes = 2;
  let isBranch = 1;
  let isTerminator = 1;
}

def DJcc_rel_L_I8 : BedrockForm<"DJcc", 4, (outs GPR64:$counter), (ins cc_fffd:$cc, GPR64:$counter_in, rel_i8:$target),
    "dj${cc}.l\t$counter, $target", "$counter = $counter_in"> {
  bits<4> cc;
  bits<4> counter;
  bits<0> target;
  let Inst{31-30} = 0b11;
  let Inst{25-11} = 0b111101000100000;
  let Inst{10} = 0b0;
  let Inst{9-8} = 0b10;
  let Inst{7-4} = cc{3-0};
  let Inst{3-0} = counter{3-0};
  let Payload0 = 3;
  let Payload0Bytes = 1;
  let isBranch = 1;
  let isTerminator = 1;
}

def DJcc_rel_L_I16 : BedrockForm<"DJcc", 4, (outs GPR64:$counter), (ins cc_fffd:$cc, GPR64:$counter_in, rel_i16:$target),
    "dj${cc}.l\t$counter, $target", "$counter = $counter_in"> {
  bits<4> cc;
  bits<4> counter;
  bits<0> target;
  let Inst{31-30} = 0b11;
  let Inst{25-11} = 0b111101000100000;
  let Inst{10} = 0b1;
  let Inst{9-8} = 0b10;
  let Inst{7-4} = cc{3-0};
  let Inst{3-0} = counter{3-0};
  let Payload0 = 3;
  let Payload0Bytes = 2;
  let isBranch = 1;
  let isTerminator = 1;
}

def DJcc_rel_Q_I8 : BedrockForm<"DJcc", 4, (outs GPR64:$counter), (ins cc_fffd:$cc, GPR64:$counter_in, rel_i8:$target),
    "dj${cc}.q\t$counter, $target", "$counter = $counter_in"> {
  bits<4> cc;
  bits<4> counter;
  bits<0> target;
  let Inst{31-30} = 0b11;
  let Inst{25-11} = 0b111101000100000;
  let Inst{10} = 0b0;
  let Inst{9-8} = 0b11;
  let Inst{7-4} = cc{3-0};
  let Inst{3-0} = counter{3-0};
  let Payload0 = 3;
  let Payload0Bytes = 1;
  let isBranch = 1;
  let isTerminator = 1;
}

def DJcc_rel_Q_I16 : BedrockForm<"DJcc", 4, (outs GPR64:$counter), (ins cc_fffd:$cc, GPR64:$counter_in, rel_i16:$target),
    "dj${cc}.q\t$counter, $target", "$counter = $counter_in"> {
  bits<4> cc;
  bits<4> counter;
  bits<0> target;
  let Inst{31-30} = 0b11;
  let Inst{25-11} = 0b111101000100000;
  let Inst{10} = 0b1;
  let Inst{9-8} = 0b11;
  let Inst{7-4} = cc{3-0};
  let Inst{3-0} = counter{3-0};
  let Payload0 = 3;
  let Payload0Bytes = 2;
  let isBranch = 1;
  let isTerminator = 1;
}

def ERET_eret : BedrockForm<"ERET", 1, (outs), (ins),
    "eret", ""> {
  let Inst{7-0} = 0b00000100;
  let hasSideEffects = 1;
}

def EXTRACT_regs_B : BedrockForm<"EXTRACT", 5, (outs GPR64:$dst), (ins GPR64:$high, GPR64:$dst_in, uimm7:$count),
    "extract.b\t$count, $high, $dst", "$dst = $dst_in"> {
  bits<4> high;
  bits<4> dst;
  bits<7> count;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000001;
  let Inst{19-18} = 0b00;
  let Inst{17-15} = 0b000;
  let Inst{14-11} = high{3-0};
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = count{6-0};
  let RepeatBody = RepeatBody_REPcc;
}

def EXTRACT_regs_W : BedrockForm<"EXTRACT", 5, (outs GPR64:$dst), (ins GPR64:$high, GPR64:$dst_in, uimm7:$count),
    "extract.w\t$count, $high, $dst", "$dst = $dst_in"> {
  bits<4> high;
  bits<4> dst;
  bits<7> count;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000001;
  let Inst{19-18} = 0b01;
  let Inst{17-15} = 0b000;
  let Inst{14-11} = high{3-0};
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = count{6-0};
  let RepeatBody = RepeatBody_REPcc;
}

def EXTRACT_regs_L : BedrockForm<"EXTRACT", 5, (outs GPR64:$dst), (ins GPR64:$high, GPR64:$dst_in, uimm7:$count),
    "extract.l\t$count, $high, $dst", "$dst = $dst_in"> {
  bits<4> high;
  bits<4> dst;
  bits<7> count;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000001;
  let Inst{19-18} = 0b10;
  let Inst{17-15} = 0b000;
  let Inst{14-11} = high{3-0};
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = count{6-0};
  let RepeatBody = RepeatBody_REPcc;
}

def EXTRACT_regs_Q : BedrockForm<"EXTRACT", 5, (outs GPR64:$dst), (ins GPR64:$high, GPR64:$dst_in, uimm7:$count),
    "extract.q\t$count, $high, $dst", "$dst = $dst_in"> {
  bits<4> high;
  bits<4> dst;
  bits<7> count;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000001;
  let Inst{19-18} = 0b11;
  let Inst{17-15} = 0b000;
  let Inst{14-11} = high{3-0};
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = count{6-0};
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSL_ea_ea_B : BedrockForm<"EXTSL", 4, (outs), (ins mem_1:$src, mem_4:$dst),
    "extsl.b\t$src, $dst", ""> {
  bits<7> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-15} = 0b11110000010;
  let Inst{14} = 0b0;
  let Inst{13-7} = src{6-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 5;
  let EAHigh = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSL_ea_ea_W : BedrockForm<"EXTSL", 4, (outs), (ins mem_2:$src, mem_4:$dst),
    "extsl.w\t$src, $dst", ""> {
  bits<7> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-15} = 0b11110000010;
  let Inst{14} = 0b1;
  let Inst{13-7} = src{6-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 5;
  let EAHigh = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSL_imm_ea_B_I8 : BedrockForm<"EXTSL", 5, (outs), (ins imm_i8_w8:$src, mem_4:$dst),
    "extsl.b\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-10} = 0b111111010000000001000101;
  let Inst{9} = 0b0;
  let Inst{8-7} = 0b00;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSL_imm_ea_B_I16 : BedrockForm<"EXTSL", 5, (outs), (ins imm_i16_w8:$src, mem_4:$dst),
    "extsl.b\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-10} = 0b111111010000000001000101;
  let Inst{9} = 0b0;
  let Inst{8-7} = 0b01;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSL_imm_ea_B_I32 : BedrockForm<"EXTSL", 5, (outs), (ins imm_i32_w8:$src, mem_4:$dst),
    "extsl.b\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-10} = 0b111111010000000001000101;
  let Inst{9} = 0b0;
  let Inst{8-7} = 0b10;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSL_imm_ea_B_I64 : BedrockForm<"EXTSL", 5, (outs), (ins imm_i64_w8:$src, mem_4:$dst),
    "extsl.b\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-10} = 0b111111010000000001000101;
  let Inst{9} = 0b0;
  let Inst{8-7} = 0b11;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 8;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSL_imm_ea_W_I8 : BedrockForm<"EXTSL", 5, (outs), (ins imm_i8_w16:$src, mem_4:$dst),
    "extsl.w\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-10} = 0b111111010000000001000101;
  let Inst{9} = 0b1;
  let Inst{8-7} = 0b00;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSL_imm_ea_W_I16 : BedrockForm<"EXTSL", 5, (outs), (ins imm_i16_w16:$src, mem_4:$dst),
    "extsl.w\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-10} = 0b111111010000000001000101;
  let Inst{9} = 0b1;
  let Inst{8-7} = 0b01;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSL_imm_ea_W_I32 : BedrockForm<"EXTSL", 5, (outs), (ins imm_i32_w16:$src, mem_4:$dst),
    "extsl.w\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-10} = 0b111111010000000001000101;
  let Inst{9} = 0b1;
  let Inst{8-7} = 0b10;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSL_imm_ea_W_I64 : BedrockForm<"EXTSL", 5, (outs), (ins imm_i64_w16:$src, mem_4:$dst),
    "extsl.w\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-10} = 0b111111010000000001000101;
  let Inst{9} = 0b1;
  let Inst{8-7} = 0b11;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 8;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSL_reg_ea_B : BedrockForm<"EXTSL", 4, (outs), (ins GPR64:$src, mem_4:$dst),
    "extsl.b\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-15} = 0b11110011010;
  let Inst{14} = 0b0;
  let Inst{13-11} = 0b111;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSL_reg_ea_W : BedrockForm<"EXTSL", 4, (outs), (ins GPR64:$src, mem_4:$dst),
    "extsl.w\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-15} = 0b11110011010;
  let Inst{14} = 0b1;
  let Inst{13-11} = 0b111;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSQ_ea_ea_b : BedrockForm<"EXTSQ", 4, (outs), (ins mem_1:$src, mem_8:$dst),
    "extsq.b\t$src, $dst", ""> {
  bits<7> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-14} = 0b111100000110;
  let Inst{13-7} = src{6-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 5;
  let EAHigh = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSQ_ea_ea_l : BedrockForm<"EXTSQ", 4, (outs), (ins mem_4:$src, mem_8:$dst),
    "extsq.l\t$src, $dst", ""> {
  bits<7> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-14} = 0b111100001000;
  let Inst{13-7} = src{6-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 5;
  let EAHigh = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSQ_ea_ea_w : BedrockForm<"EXTSQ", 4, (outs), (ins mem_2:$src, mem_8:$dst),
    "extsq.w\t$src, $dst", ""> {
  bits<7> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-14} = 0b111100000111;
  let Inst{13-7} = src{6-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 5;
  let EAHigh = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSQ_ea_reg_B : BedrockForm<"EXTSQ", 3, (outs GPR64:$dst), (ins mem_1:$src),
    "extsq.b\t$src, $dst", ""> {
  bits<7> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11011;
  let Inst{12-11} = 0b00;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSQ_ea_reg_W : BedrockForm<"EXTSQ", 3, (outs GPR64:$dst), (ins mem_2:$src),
    "extsq.w\t$src, $dst", ""> {
  bits<7> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11011;
  let Inst{12-11} = 0b01;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSQ_ea_reg_L : BedrockForm<"EXTSQ", 3, (outs GPR64:$dst), (ins mem_4:$src),
    "extsq.l\t$src, $dst", ""> {
  bits<7> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11011;
  let Inst{12-11} = 0b10;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSQ_imm_ea_b_I8 : BedrockForm<"EXTSQ", 5, (outs), (ins imm_i8_w8:$src, mem_8:$dst),
    "extsq.b\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-9} = 0b1111110100000000010001110;
  let Inst{8-7} = 0b00;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSQ_imm_ea_b_I16 : BedrockForm<"EXTSQ", 5, (outs), (ins imm_i16_w8:$src, mem_8:$dst),
    "extsq.b\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-9} = 0b1111110100000000010001110;
  let Inst{8-7} = 0b01;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSQ_imm_ea_b_I32 : BedrockForm<"EXTSQ", 5, (outs), (ins imm_i32_w8:$src, mem_8:$dst),
    "extsq.b\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-9} = 0b1111110100000000010001110;
  let Inst{8-7} = 0b10;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSQ_imm_ea_b_I64 : BedrockForm<"EXTSQ", 5, (outs), (ins imm_i64_w8:$src, mem_8:$dst),
    "extsq.b\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-9} = 0b1111110100000000010001110;
  let Inst{8-7} = 0b11;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 8;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSQ_imm_ea_l_I8 : BedrockForm<"EXTSQ", 5, (outs), (ins imm_i8_w32:$src, mem_8:$dst),
    "extsq.l\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-9} = 0b1111110100000000010010000;
  let Inst{8-7} = 0b00;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSQ_imm_ea_l_I16 : BedrockForm<"EXTSQ", 5, (outs), (ins imm_i16_w32:$src, mem_8:$dst),
    "extsq.l\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-9} = 0b1111110100000000010010000;
  let Inst{8-7} = 0b01;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSQ_imm_ea_l_I32 : BedrockForm<"EXTSQ", 5, (outs), (ins imm_i32_w32:$src, mem_8:$dst),
    "extsq.l\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-9} = 0b1111110100000000010010000;
  let Inst{8-7} = 0b10;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSQ_imm_ea_l_I64 : BedrockForm<"EXTSQ", 5, (outs), (ins imm_i64_w32:$src, mem_8:$dst),
    "extsq.l\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-9} = 0b1111110100000000010010000;
  let Inst{8-7} = 0b11;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 8;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSQ_imm_ea_w_I8 : BedrockForm<"EXTSQ", 5, (outs), (ins imm_i8_w16:$src, mem_8:$dst),
    "extsq.w\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-9} = 0b1111110100000000010001111;
  let Inst{8-7} = 0b00;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSQ_imm_ea_w_I16 : BedrockForm<"EXTSQ", 5, (outs), (ins imm_i16_w16:$src, mem_8:$dst),
    "extsq.w\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-9} = 0b1111110100000000010001111;
  let Inst{8-7} = 0b01;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSQ_imm_ea_w_I32 : BedrockForm<"EXTSQ", 5, (outs), (ins imm_i32_w16:$src, mem_8:$dst),
    "extsq.w\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-9} = 0b1111110100000000010001111;
  let Inst{8-7} = 0b10;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSQ_imm_ea_w_I64 : BedrockForm<"EXTSQ", 5, (outs), (ins imm_i64_w16:$src, mem_8:$dst),
    "extsq.w\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-9} = 0b1111110100000000010001111;
  let Inst{8-7} = 0b11;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 8;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSQ_imm_reg_B_I8 : BedrockForm<"EXTSQ", 5, (outs GPR64:$dst), (ins imm_i8_w8:$src),
    "extsq.b\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110101;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSQ_imm_reg_B_I16 : BedrockForm<"EXTSQ", 5, (outs GPR64:$dst), (ins imm_i16_w8:$src),
    "extsq.b\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110101;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSQ_imm_reg_B_I32 : BedrockForm<"EXTSQ", 5, (outs GPR64:$dst), (ins imm_i32_w8:$src),
    "extsq.b\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110101;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSQ_imm_reg_B_I64 : BedrockForm<"EXTSQ", 5, (outs GPR64:$dst), (ins imm_i64_w8:$src),
    "extsq.b\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110101;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSQ_imm_reg_W_I8 : BedrockForm<"EXTSQ", 5, (outs GPR64:$dst), (ins imm_i8_w16:$src),
    "extsq.w\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110101;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSQ_imm_reg_W_I16 : BedrockForm<"EXTSQ", 5, (outs GPR64:$dst), (ins imm_i16_w16:$src),
    "extsq.w\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110101;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSQ_imm_reg_W_I32 : BedrockForm<"EXTSQ", 5, (outs GPR64:$dst), (ins imm_i32_w16:$src),
    "extsq.w\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110101;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSQ_imm_reg_W_I64 : BedrockForm<"EXTSQ", 5, (outs GPR64:$dst), (ins imm_i64_w16:$src),
    "extsq.w\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110101;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSQ_imm_reg_L_I8 : BedrockForm<"EXTSQ", 5, (outs GPR64:$dst), (ins imm_i8_w32:$src),
    "extsq.l\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110101;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSQ_imm_reg_L_I16 : BedrockForm<"EXTSQ", 5, (outs GPR64:$dst), (ins imm_i16_w32:$src),
    "extsq.l\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110101;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSQ_imm_reg_L_I32 : BedrockForm<"EXTSQ", 5, (outs GPR64:$dst), (ins imm_i32_w32:$src),
    "extsq.l\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110101;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSQ_imm_reg_L_I64 : BedrockForm<"EXTSQ", 5, (outs GPR64:$dst), (ins imm_i64_w32:$src),
    "extsq.l\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110101;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSQ_reg_ea_B : BedrockForm<"EXTSQ", 4, (outs), (ins GPR64:$src, mem_8:$dst),
    "extsq.b\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001100;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b110;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSQ_reg_ea_W : BedrockForm<"EXTSQ", 4, (outs), (ins GPR64:$src, mem_8:$dst),
    "extsq.w\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001100;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b110;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSQ_reg_ea_L : BedrockForm<"EXTSQ", 4, (outs), (ins GPR64:$src, mem_8:$dst),
    "extsq.l\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001100;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b110;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSQ_reg_reg_B : BedrockForm<"EXTSQ", 3, (outs GPR64:$dst), (ins GPR64:$src),
    "extsq.b\t$src, $dst", ""> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-12} = 0b100010;
  let Inst{11} = 0b0;
  let Inst{10-8} = 0b110;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSQ_reg_reg_W : BedrockForm<"EXTSQ", 3, (outs GPR64:$dst), (ins GPR64:$src),
    "extsq.w\t$src, $dst", ""> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-12} = 0b100010;
  let Inst{11} = 0b1;
  let Inst{10-8} = 0b110;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSQ_reg_reg_l : BedrockForm<"EXTSQ", 2, (outs GPR64:$dst), (ins GPR64:$src),
    "extsq.l\t$src, $dst", ""> {
  bits<4> src;
  bits<4> dst;
  let Inst{15-8} = 0b10100010;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSW_ea_ea : BedrockForm<"EXTSW", 4, (outs), (ins mem_1:$src, mem_2:$dst),
    "extsw.b\t$src, $dst", ""> {
  bits<7> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-14} = 0b111100001001;
  let Inst{13-7} = src{6-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 5;
  let EAHigh = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSW_imm_ea_I8 : BedrockForm<"EXTSW", 5, (outs), (ins imm_i8_w8:$src, mem_2:$dst),
    "extsw.b\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-9} = 0b1111110100000000010010001;
  let Inst{8-7} = 0b00;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSW_imm_ea_I16 : BedrockForm<"EXTSW", 5, (outs), (ins imm_i16_w8:$src, mem_2:$dst),
    "extsw.b\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-9} = 0b1111110100000000010010001;
  let Inst{8-7} = 0b01;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSW_imm_ea_I32 : BedrockForm<"EXTSW", 5, (outs), (ins imm_i32_w8:$src, mem_2:$dst),
    "extsw.b\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-9} = 0b1111110100000000010010001;
  let Inst{8-7} = 0b10;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSW_imm_ea_I64 : BedrockForm<"EXTSW", 5, (outs), (ins imm_i64_w8:$src, mem_2:$dst),
    "extsw.b\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-9} = 0b1111110100000000010010001;
  let Inst{8-7} = 0b11;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 8;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTSW_reg_ea : BedrockForm<"EXTSW", 4, (outs), (ins GPR64:$src, mem_2:$dst),
    "extsw.b\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-11} = 0b111100110000111;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTZL_ea_ea_B : BedrockForm<"EXTZL", 4, (outs), (ins mem_1:$src, mem_4:$dst),
    "extzl.b\t$src, $dst", ""> {
  bits<7> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-15} = 0b11110000101;
  let Inst{14} = 0b0;
  let Inst{13-7} = src{6-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 5;
  let EAHigh = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTZL_ea_ea_W : BedrockForm<"EXTZL", 4, (outs), (ins mem_2:$src, mem_4:$dst),
    "extzl.w\t$src, $dst", ""> {
  bits<7> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-15} = 0b11110000101;
  let Inst{14} = 0b1;
  let Inst{13-7} = src{6-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 5;
  let EAHigh = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTZL_imm_ea_B_I8 : BedrockForm<"EXTZL", 5, (outs), (ins imm_i8_w8:$src, mem_4:$dst),
    "extzl.b\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-10} = 0b111111010000000001000110;
  let Inst{9} = 0b0;
  let Inst{8-7} = 0b00;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTZL_imm_ea_B_I16 : BedrockForm<"EXTZL", 5, (outs), (ins imm_i16_w8:$src, mem_4:$dst),
    "extzl.b\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-10} = 0b111111010000000001000110;
  let Inst{9} = 0b0;
  let Inst{8-7} = 0b01;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTZL_imm_ea_B_I32 : BedrockForm<"EXTZL", 5, (outs), (ins imm_i32_w8:$src, mem_4:$dst),
    "extzl.b\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-10} = 0b111111010000000001000110;
  let Inst{9} = 0b0;
  let Inst{8-7} = 0b10;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTZL_imm_ea_B_I64 : BedrockForm<"EXTZL", 5, (outs), (ins imm_i64_w8:$src, mem_4:$dst),
    "extzl.b\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-10} = 0b111111010000000001000110;
  let Inst{9} = 0b0;
  let Inst{8-7} = 0b11;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 8;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTZL_imm_ea_W_I8 : BedrockForm<"EXTZL", 5, (outs), (ins imm_i8_w16:$src, mem_4:$dst),
    "extzl.w\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-10} = 0b111111010000000001000110;
  let Inst{9} = 0b1;
  let Inst{8-7} = 0b00;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTZL_imm_ea_W_I16 : BedrockForm<"EXTZL", 5, (outs), (ins imm_i16_w16:$src, mem_4:$dst),
    "extzl.w\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-10} = 0b111111010000000001000110;
  let Inst{9} = 0b1;
  let Inst{8-7} = 0b01;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTZL_imm_ea_W_I32 : BedrockForm<"EXTZL", 5, (outs), (ins imm_i32_w16:$src, mem_4:$dst),
    "extzl.w\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-10} = 0b111111010000000001000110;
  let Inst{9} = 0b1;
  let Inst{8-7} = 0b10;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTZL_imm_ea_W_I64 : BedrockForm<"EXTZL", 5, (outs), (ins imm_i64_w16:$src, mem_4:$dst),
    "extzl.w\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-10} = 0b111111010000000001000110;
  let Inst{9} = 0b1;
  let Inst{8-7} = 0b11;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 8;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTZL_reg_ea_B : BedrockForm<"EXTZL", 4, (outs), (ins GPR64:$src, mem_4:$dst),
    "extzl.b\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-15} = 0b11110011010;
  let Inst{14} = 0b0;
  let Inst{13-11} = 0b110;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTZL_reg_ea_W : BedrockForm<"EXTZL", 4, (outs), (ins GPR64:$src, mem_4:$dst),
    "extzl.w\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-15} = 0b11110011010;
  let Inst{14} = 0b1;
  let Inst{13-11} = 0b110;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTZQ_ea_ea_B : BedrockForm<"EXTZQ", 4, (outs), (ins mem_1:$src, mem_8:$dst),
    "extzq.b\t$src, $dst", ""> {
  bits<7> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111000011;
  let Inst{15-14} = 0b00;
  let Inst{13-7} = src{6-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 5;
  let EAHigh = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTZQ_ea_ea_W : BedrockForm<"EXTZQ", 4, (outs), (ins mem_2:$src, mem_8:$dst),
    "extzq.w\t$src, $dst", ""> {
  bits<7> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111000011;
  let Inst{15-14} = 0b01;
  let Inst{13-7} = src{6-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 5;
  let EAHigh = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTZQ_ea_ea_L : BedrockForm<"EXTZQ", 4, (outs), (ins mem_4:$src, mem_8:$dst),
    "extzq.l\t$src, $dst", ""> {
  bits<7> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111000011;
  let Inst{15-14} = 0b10;
  let Inst{13-7} = src{6-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 5;
  let EAHigh = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTZQ_imm_ea_B_I8 : BedrockForm<"EXTZQ", 5, (outs), (ins imm_i8_w8:$src, mem_8:$dst),
    "extzq.b\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000100000;
  let Inst{10-9} = 0b00;
  let Inst{8-7} = 0b00;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTZQ_imm_ea_B_I16 : BedrockForm<"EXTZQ", 5, (outs), (ins imm_i16_w8:$src, mem_8:$dst),
    "extzq.b\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000100000;
  let Inst{10-9} = 0b00;
  let Inst{8-7} = 0b01;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTZQ_imm_ea_B_I32 : BedrockForm<"EXTZQ", 5, (outs), (ins imm_i32_w8:$src, mem_8:$dst),
    "extzq.b\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000100000;
  let Inst{10-9} = 0b00;
  let Inst{8-7} = 0b10;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTZQ_imm_ea_B_I64 : BedrockForm<"EXTZQ", 5, (outs), (ins imm_i64_w8:$src, mem_8:$dst),
    "extzq.b\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000100000;
  let Inst{10-9} = 0b00;
  let Inst{8-7} = 0b11;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 8;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTZQ_imm_ea_W_I8 : BedrockForm<"EXTZQ", 5, (outs), (ins imm_i8_w16:$src, mem_8:$dst),
    "extzq.w\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000100000;
  let Inst{10-9} = 0b01;
  let Inst{8-7} = 0b00;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTZQ_imm_ea_W_I16 : BedrockForm<"EXTZQ", 5, (outs), (ins imm_i16_w16:$src, mem_8:$dst),
    "extzq.w\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000100000;
  let Inst{10-9} = 0b01;
  let Inst{8-7} = 0b01;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTZQ_imm_ea_W_I32 : BedrockForm<"EXTZQ", 5, (outs), (ins imm_i32_w16:$src, mem_8:$dst),
    "extzq.w\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000100000;
  let Inst{10-9} = 0b01;
  let Inst{8-7} = 0b10;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTZQ_imm_ea_W_I64 : BedrockForm<"EXTZQ", 5, (outs), (ins imm_i64_w16:$src, mem_8:$dst),
    "extzq.w\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000100000;
  let Inst{10-9} = 0b01;
  let Inst{8-7} = 0b11;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 8;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTZQ_imm_ea_L_I8 : BedrockForm<"EXTZQ", 5, (outs), (ins imm_i8_w32:$src, mem_8:$dst),
    "extzq.l\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000100000;
  let Inst{10-9} = 0b10;
  let Inst{8-7} = 0b00;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTZQ_imm_ea_L_I16 : BedrockForm<"EXTZQ", 5, (outs), (ins imm_i16_w32:$src, mem_8:$dst),
    "extzq.l\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000100000;
  let Inst{10-9} = 0b10;
  let Inst{8-7} = 0b01;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTZQ_imm_ea_L_I32 : BedrockForm<"EXTZQ", 5, (outs), (ins imm_i32_w32:$src, mem_8:$dst),
    "extzq.l\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000100000;
  let Inst{10-9} = 0b10;
  let Inst{8-7} = 0b10;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTZQ_imm_ea_L_I64 : BedrockForm<"EXTZQ", 5, (outs), (ins imm_i64_w32:$src, mem_8:$dst),
    "extzq.l\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000100000;
  let Inst{10-9} = 0b10;
  let Inst{8-7} = 0b11;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 8;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTZQ_reg_ea_B : BedrockForm<"EXTZQ", 4, (outs), (ins GPR64:$src, mem_8:$dst),
    "extzq.b\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001101;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b000;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTZQ_reg_ea_W : BedrockForm<"EXTZQ", 4, (outs), (ins GPR64:$src, mem_8:$dst),
    "extzq.w\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001101;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b000;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTZQ_reg_ea_L : BedrockForm<"EXTZQ", 4, (outs), (ins GPR64:$src, mem_8:$dst),
    "extzq.l\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001101;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b000;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTZW_ea_ea : BedrockForm<"EXTZW", 4, (outs), (ins mem_1:$src, mem_2:$dst),
    "extzw.b\t$src, $dst", ""> {
  bits<7> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-14} = 0b111100001111;
  let Inst{13-7} = src{6-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 5;
  let EAHigh = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTZW_imm_ea_I8 : BedrockForm<"EXTZW", 5, (outs), (ins imm_i8_w8:$src, mem_2:$dst),
    "extzw.b\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-9} = 0b1111110100000000010010010;
  let Inst{8-7} = 0b00;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTZW_imm_ea_I16 : BedrockForm<"EXTZW", 5, (outs), (ins imm_i16_w8:$src, mem_2:$dst),
    "extzw.b\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-9} = 0b1111110100000000010010010;
  let Inst{8-7} = 0b01;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTZW_imm_ea_I32 : BedrockForm<"EXTZW", 5, (outs), (ins imm_i32_w8:$src, mem_2:$dst),
    "extzw.b\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-9} = 0b1111110100000000010010010;
  let Inst{8-7} = 0b10;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTZW_imm_ea_I64 : BedrockForm<"EXTZW", 5, (outs), (ins imm_i64_w8:$src, mem_2:$dst),
    "extzw.b\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-9} = 0b1111110100000000010010010;
  let Inst{8-7} = 0b11;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 8;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def EXTZW_reg_ea : BedrockForm<"EXTZW", 4, (outs), (ins GPR64:$src, mem_2:$dst),
    "extzw.b\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-11} = 0b111100110100001;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def FCALL_ea : BedrockForm<"FCALL", 3, (outs), (ins mem_8:$target),
    "fcall\t$target", ""> {
  bits<7> target;
  let Inst{23-22} = 0b11;
  let Inst{17-7} = 0b10000010001;
  let Inst{6-0} = target{6-0};
  let EALow = 0;
  let Defs = [SP];
  let Uses = [SP];
  let mayLoad = 1;
  let isCall = 1;
}

def FCALL_reg : BedrockForm<"FCALL", 3, (outs), (ins GPR64:$target),
    "fcall\t$target", ""> {
  bits<4> target;
  let Inst{23-22} = 0b11;
  let Inst{17-4} = 0b10000010010000;
  let Inst{3-0} = target{3-0};
  let Defs = [SP];
  let Uses = [SP];
  let isCall = 1;
}

def FCALL_rel_I16 : BedrockForm<"FCALL", 3, (outs), (ins rel_i16:$target),
    "fcall\t$target", ""> {
  bits<0> target;
  let Inst{23-22} = 0b11;
  let Inst{17-1} = 0b10000010010001000;
  let Inst{0} = 0b0;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let Defs = [SP];
  let Uses = [SP];
  let isCall = 1;
}

def FCALL_rel_I32 : BedrockForm<"FCALL", 3, (outs), (ins rel_i32:$target),
    "fcall\t$target", ""> {
  bits<0> target;
  let Inst{23-22} = 0b11;
  let Inst{17-1} = 0b10000010010001000;
  let Inst{0} = 0b1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let Defs = [SP];
  let Uses = [SP];
  let isCall = 1;
}

def FETCHADD_reg_ea_B : BedrockForm<"FETCHADD", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_1:$memory),
    "fetchadd.b/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b00;
  let Inst{17-14} = 0b0000;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHADD_reg_ea_W : BedrockForm<"FETCHADD", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_2:$memory),
    "fetchadd.w/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b01;
  let Inst{17-14} = 0b0000;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHADD_reg_ea_L : BedrockForm<"FETCHADD", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_4:$memory),
    "fetchadd.l/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b10;
  let Inst{17-14} = 0b0000;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHADD_reg_ea_Q : BedrockForm<"FETCHADD", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_8:$memory),
    "fetchadd.q/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b11;
  let Inst{17-14} = 0b0000;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHANDN_reg_ea_B : BedrockForm<"FETCHANDN", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_1:$memory),
    "fetchandn.b/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b00;
  let Inst{17-14} = 0b0110;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHANDN_reg_ea_W : BedrockForm<"FETCHANDN", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_2:$memory),
    "fetchandn.w/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b01;
  let Inst{17-14} = 0b0110;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHANDN_reg_ea_L : BedrockForm<"FETCHANDN", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_4:$memory),
    "fetchandn.l/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b10;
  let Inst{17-14} = 0b0110;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHANDN_reg_ea_Q : BedrockForm<"FETCHANDN", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_8:$memory),
    "fetchandn.q/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b11;
  let Inst{17-14} = 0b0110;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHAND_reg_ea_B : BedrockForm<"FETCHAND", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_1:$memory),
    "fetchand.b/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b00;
  let Inst{17-14} = 0b0001;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHAND_reg_ea_W : BedrockForm<"FETCHAND", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_2:$memory),
    "fetchand.w/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b01;
  let Inst{17-14} = 0b0001;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHAND_reg_ea_L : BedrockForm<"FETCHAND", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_4:$memory),
    "fetchand.l/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b10;
  let Inst{17-14} = 0b0001;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHAND_reg_ea_Q : BedrockForm<"FETCHAND", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_8:$memory),
    "fetchand.q/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b11;
  let Inst{17-14} = 0b0001;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHMAXS_reg_ea_B : BedrockForm<"FETCHMAXS", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_1:$memory),
    "fetchmaxs.b/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b00;
  let Inst{17-14} = 0b1001;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHMAXS_reg_ea_W : BedrockForm<"FETCHMAXS", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_2:$memory),
    "fetchmaxs.w/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b01;
  let Inst{17-14} = 0b1001;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHMAXS_reg_ea_L : BedrockForm<"FETCHMAXS", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_4:$memory),
    "fetchmaxs.l/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b10;
  let Inst{17-14} = 0b1001;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHMAXS_reg_ea_Q : BedrockForm<"FETCHMAXS", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_8:$memory),
    "fetchmaxs.q/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b11;
  let Inst{17-14} = 0b1001;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHMAXU_reg_ea_B : BedrockForm<"FETCHMAXU", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_1:$memory),
    "fetchmaxu.b/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b00;
  let Inst{17-14} = 0b1010;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHMAXU_reg_ea_W : BedrockForm<"FETCHMAXU", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_2:$memory),
    "fetchmaxu.w/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b01;
  let Inst{17-14} = 0b1010;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHMAXU_reg_ea_L : BedrockForm<"FETCHMAXU", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_4:$memory),
    "fetchmaxu.l/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b10;
  let Inst{17-14} = 0b1010;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHMAXU_reg_ea_Q : BedrockForm<"FETCHMAXU", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_8:$memory),
    "fetchmaxu.q/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b11;
  let Inst{17-14} = 0b1010;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHMINS_reg_ea_B : BedrockForm<"FETCHMINS", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_1:$memory),
    "fetchmins.b/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b00;
  let Inst{17-14} = 0b0111;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHMINS_reg_ea_W : BedrockForm<"FETCHMINS", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_2:$memory),
    "fetchmins.w/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b01;
  let Inst{17-14} = 0b0111;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHMINS_reg_ea_L : BedrockForm<"FETCHMINS", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_4:$memory),
    "fetchmins.l/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b10;
  let Inst{17-14} = 0b0111;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHMINS_reg_ea_Q : BedrockForm<"FETCHMINS", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_8:$memory),
    "fetchmins.q/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b11;
  let Inst{17-14} = 0b0111;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHMINU_reg_ea_B : BedrockForm<"FETCHMINU", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_1:$memory),
    "fetchminu.b/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b00;
  let Inst{17-14} = 0b1000;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHMINU_reg_ea_W : BedrockForm<"FETCHMINU", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_2:$memory),
    "fetchminu.w/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b01;
  let Inst{17-14} = 0b1000;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHMINU_reg_ea_L : BedrockForm<"FETCHMINU", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_4:$memory),
    "fetchminu.l/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b10;
  let Inst{17-14} = 0b1000;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHMINU_reg_ea_Q : BedrockForm<"FETCHMINU", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_8:$memory),
    "fetchminu.q/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b11;
  let Inst{17-14} = 0b1000;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHOR_reg_ea_B : BedrockForm<"FETCHOR", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_1:$memory),
    "fetchor.b/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b00;
  let Inst{17-14} = 0b0010;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHOR_reg_ea_W : BedrockForm<"FETCHOR", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_2:$memory),
    "fetchor.w/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b01;
  let Inst{17-14} = 0b0010;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHOR_reg_ea_L : BedrockForm<"FETCHOR", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_4:$memory),
    "fetchor.l/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b10;
  let Inst{17-14} = 0b0010;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHOR_reg_ea_Q : BedrockForm<"FETCHOR", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_8:$memory),
    "fetchor.q/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b11;
  let Inst{17-14} = 0b0010;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHSUB_reg_ea_B : BedrockForm<"FETCHSUB", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_1:$memory),
    "fetchsub.b/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b00;
  let Inst{17-14} = 0b0011;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHSUB_reg_ea_W : BedrockForm<"FETCHSUB", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_2:$memory),
    "fetchsub.w/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b01;
  let Inst{17-14} = 0b0011;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHSUB_reg_ea_L : BedrockForm<"FETCHSUB", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_4:$memory),
    "fetchsub.l/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b10;
  let Inst{17-14} = 0b0011;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHSUB_reg_ea_Q : BedrockForm<"FETCHSUB", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_8:$memory),
    "fetchsub.q/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b11;
  let Inst{17-14} = 0b0011;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHXCHG_reg_ea_B : BedrockForm<"FETCHXCHG", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_1:$memory),
    "fetchxchg.b/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b00;
  let Inst{17-14} = 0b0101;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHXCHG_reg_ea_W : BedrockForm<"FETCHXCHG", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_2:$memory),
    "fetchxchg.w/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b01;
  let Inst{17-14} = 0b0101;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHXCHG_reg_ea_L : BedrockForm<"FETCHXCHG", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_4:$memory),
    "fetchxchg.l/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b10;
  let Inst{17-14} = 0b0101;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHXCHG_reg_ea_Q : BedrockForm<"FETCHXCHG", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_8:$memory),
    "fetchxchg.q/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b11;
  let Inst{17-14} = 0b0101;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHXOR_reg_ea_B : BedrockForm<"FETCHXOR", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_1:$memory),
    "fetchxor.b/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b00;
  let Inst{17-14} = 0b0100;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHXOR_reg_ea_W : BedrockForm<"FETCHXOR", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_2:$memory),
    "fetchxor.w/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b01;
  let Inst{17-14} = 0b0100;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHXOR_reg_ea_L : BedrockForm<"FETCHXOR", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_4:$memory),
    "fetchxor.l/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b10;
  let Inst{17-14} = 0b0100;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FETCHXOR_reg_ea_Q : BedrockForm<"FETCHXOR", 5, (outs GPR64:$value), (ins order:$order, GPR64:$value_in, mem_8:$memory),
    "fetchxor.q/${order}\t$value, $memory", "$value = $value_in"> {
  bits<3> order;
  bits<4> value;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010010;
  let Inst{19-18} = 0b11;
  let Inst{17-14} = 0b0100;
  let Inst{13-11} = order{2-0};
  let Inst{10-7} = value{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 3;
  let mayLoad = 1;
  let mayStore = 1;
  let hasSideEffects = 1;
}

def FLSHDCACHE_ea : BedrockForm<"FLSHDCACHE", 3, (outs), (ins mem_1:$address),
    "flshdcache\t$address", ""> {
  bits<7> address;
  let Inst{23-22} = 0b11;
  let Inst{17-7} = 0b11101000011;
  let Inst{6-0} = address{6-0};
  let EALow = 0;
  let hasSideEffects = 1;
}

def HALT_halt : BedrockForm<"HALT", 2, (outs), (ins),
    "halt", ""> {
  let Inst{15-0} = 0b1010111000000000;
  let hasSideEffects = 1;
}

def IJcc_rel_B_I8 : BedrockForm<"IJcc", 4, (outs GPR64:$index), (ins cc_fffd:$cc, GPR64:$index_in, GPR64:$bound, rel_i8:$target),
    "ij${cc}.b\t$index, $bound, $target", "$index = $index_in"> {
  bits<4> cc;
  bits<4> index;
  bits<4> bound;
  bits<0> target;
  let Inst{31-30} = 0b11;
  let Inst{25-15} = 0b11110110100;
  let Inst{14} = 0b0;
  let Inst{13-12} = 0b00;
  let Inst{11-8} = cc{3-0};
  let Inst{7-4} = index{3-0};
  let Inst{3-0} = bound{3-0};
  let Payload0 = 4;
  let Payload0Bytes = 1;
  let isBranch = 1;
  let isTerminator = 1;
}

def IJcc_rel_B_I16 : BedrockForm<"IJcc", 4, (outs GPR64:$index), (ins cc_fffd:$cc, GPR64:$index_in, GPR64:$bound, rel_i16:$target),
    "ij${cc}.b\t$index, $bound, $target", "$index = $index_in"> {
  bits<4> cc;
  bits<4> index;
  bits<4> bound;
  bits<0> target;
  let Inst{31-30} = 0b11;
  let Inst{25-15} = 0b11110110100;
  let Inst{14} = 0b1;
  let Inst{13-12} = 0b00;
  let Inst{11-8} = cc{3-0};
  let Inst{7-4} = index{3-0};
  let Inst{3-0} = bound{3-0};
  let Payload0 = 4;
  let Payload0Bytes = 2;
  let isBranch = 1;
  let isTerminator = 1;
}

def IJcc_rel_W_I8 : BedrockForm<"IJcc", 4, (outs GPR64:$index), (ins cc_fffd:$cc, GPR64:$index_in, GPR64:$bound, rel_i8:$target),
    "ij${cc}.w\t$index, $bound, $target", "$index = $index_in"> {
  bits<4> cc;
  bits<4> index;
  bits<4> bound;
  bits<0> target;
  let Inst{31-30} = 0b11;
  let Inst{25-15} = 0b11110110100;
  let Inst{14} = 0b0;
  let Inst{13-12} = 0b01;
  let Inst{11-8} = cc{3-0};
  let Inst{7-4} = index{3-0};
  let Inst{3-0} = bound{3-0};
  let Payload0 = 4;
  let Payload0Bytes = 1;
  let isBranch = 1;
  let isTerminator = 1;
}

def IJcc_rel_W_I16 : BedrockForm<"IJcc", 4, (outs GPR64:$index), (ins cc_fffd:$cc, GPR64:$index_in, GPR64:$bound, rel_i16:$target),
    "ij${cc}.w\t$index, $bound, $target", "$index = $index_in"> {
  bits<4> cc;
  bits<4> index;
  bits<4> bound;
  bits<0> target;
  let Inst{31-30} = 0b11;
  let Inst{25-15} = 0b11110110100;
  let Inst{14} = 0b1;
  let Inst{13-12} = 0b01;
  let Inst{11-8} = cc{3-0};
  let Inst{7-4} = index{3-0};
  let Inst{3-0} = bound{3-0};
  let Payload0 = 4;
  let Payload0Bytes = 2;
  let isBranch = 1;
  let isTerminator = 1;
}

def IJcc_rel_L_I8 : BedrockForm<"IJcc", 4, (outs GPR64:$index), (ins cc_fffd:$cc, GPR64:$index_in, GPR64:$bound, rel_i8:$target),
    "ij${cc}.l\t$index, $bound, $target", "$index = $index_in"> {
  bits<4> cc;
  bits<4> index;
  bits<4> bound;
  bits<0> target;
  let Inst{31-30} = 0b11;
  let Inst{25-15} = 0b11110110100;
  let Inst{14} = 0b0;
  let Inst{13-12} = 0b10;
  let Inst{11-8} = cc{3-0};
  let Inst{7-4} = index{3-0};
  let Inst{3-0} = bound{3-0};
  let Payload0 = 4;
  let Payload0Bytes = 1;
  let isBranch = 1;
  let isTerminator = 1;
}

def IJcc_rel_L_I16 : BedrockForm<"IJcc", 4, (outs GPR64:$index), (ins cc_fffd:$cc, GPR64:$index_in, GPR64:$bound, rel_i16:$target),
    "ij${cc}.l\t$index, $bound, $target", "$index = $index_in"> {
  bits<4> cc;
  bits<4> index;
  bits<4> bound;
  bits<0> target;
  let Inst{31-30} = 0b11;
  let Inst{25-15} = 0b11110110100;
  let Inst{14} = 0b1;
  let Inst{13-12} = 0b10;
  let Inst{11-8} = cc{3-0};
  let Inst{7-4} = index{3-0};
  let Inst{3-0} = bound{3-0};
  let Payload0 = 4;
  let Payload0Bytes = 2;
  let isBranch = 1;
  let isTerminator = 1;
}

def IJcc_rel_Q_I8 : BedrockForm<"IJcc", 4, (outs GPR64:$index), (ins cc_fffd:$cc, GPR64:$index_in, GPR64:$bound, rel_i8:$target),
    "ij${cc}.q\t$index, $bound, $target", "$index = $index_in"> {
  bits<4> cc;
  bits<4> index;
  bits<4> bound;
  bits<0> target;
  let Inst{31-30} = 0b11;
  let Inst{25-15} = 0b11110110100;
  let Inst{14} = 0b0;
  let Inst{13-12} = 0b11;
  let Inst{11-8} = cc{3-0};
  let Inst{7-4} = index{3-0};
  let Inst{3-0} = bound{3-0};
  let Payload0 = 4;
  let Payload0Bytes = 1;
  let isBranch = 1;
  let isTerminator = 1;
}

def IJcc_rel_Q_I16 : BedrockForm<"IJcc", 4, (outs GPR64:$index), (ins cc_fffd:$cc, GPR64:$index_in, GPR64:$bound, rel_i16:$target),
    "ij${cc}.q\t$index, $bound, $target", "$index = $index_in"> {
  bits<4> cc;
  bits<4> index;
  bits<4> bound;
  bits<0> target;
  let Inst{31-30} = 0b11;
  let Inst{25-15} = 0b11110110100;
  let Inst{14} = 0b1;
  let Inst{13-12} = 0b11;
  let Inst{11-8} = cc{3-0};
  let Inst{7-4} = index{3-0};
  let Inst{3-0} = bound{3-0};
  let Payload0 = 4;
  let Payload0Bytes = 2;
  let isBranch = 1;
  let isTerminator = 1;
}

def ILLEGAL_illegal : BedrockForm<"ILLEGAL", 1, (outs), (ins),
    "illegal", ""> {
  let Inst{7-0} = 0b00000000;
  let hasSideEffects = 1;
}

def INCF_reg_B : BedrockForm<"INCF", 3, (outs GPR64:$dst), (ins GPR64:$dst_in),
    "incf.b\t$dst", "$dst = $dst_in"> {
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-8} = 0b1110110000;
  let Inst{7-6} = 0b00;
  let Inst{5-4} = 0b01;
  let Inst{3-0} = dst{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def INCF_reg_W : BedrockForm<"INCF", 3, (outs GPR64:$dst), (ins GPR64:$dst_in),
    "incf.w\t$dst", "$dst = $dst_in"> {
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-8} = 0b1110110000;
  let Inst{7-6} = 0b01;
  let Inst{5-4} = 0b01;
  let Inst{3-0} = dst{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def INCF_reg_L : BedrockForm<"INCF", 3, (outs GPR64:$dst), (ins GPR64:$dst_in),
    "incf.l\t$dst", "$dst = $dst_in"> {
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-8} = 0b1110110000;
  let Inst{7-6} = 0b10;
  let Inst{5-4} = 0b01;
  let Inst{3-0} = dst{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def INCF_reg_Q : BedrockForm<"INCF", 3, (outs GPR64:$dst), (ins GPR64:$dst_in),
    "incf.q\t$dst", "$dst = $dst_in"> {
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-8} = 0b1110110000;
  let Inst{7-6} = 0b11;
  let Inst{5-4} = 0b01;
  let Inst{3-0} = dst{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def INC_ea_B : BedrockForm<"INC", 3, (outs), (ins mem_1:$dst),
    "inc.b\t$dst", ""> {
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b00;
  let Inst{10-7} = 0b1001;
  let Inst{6-0} = dst{6-0};
  let EALow = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def INC_ea_W : BedrockForm<"INC", 3, (outs), (ins mem_2:$dst),
    "inc.w\t$dst", ""> {
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b01;
  let Inst{10-7} = 0b1001;
  let Inst{6-0} = dst{6-0};
  let EALow = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def INC_ea_L : BedrockForm<"INC", 3, (outs), (ins mem_4:$dst),
    "inc.l\t$dst", ""> {
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b10;
  let Inst{10-7} = 0b1001;
  let Inst{6-0} = dst{6-0};
  let EALow = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def INC_ea_Q : BedrockForm<"INC", 3, (outs), (ins mem_8:$dst),
    "inc.q\t$dst", ""> {
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b11;
  let Inst{10-7} = 0b1001;
  let Inst{6-0} = dst{6-0};
  let EALow = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def INC_reg_L : BedrockForm<"INC", 2, (outs GPR64:$dst), (ins GPR64:$dst_in),
    "inc.l\t$dst", "$dst = $dst_in"> {
  bits<4> dst;
  let Inst{15-9} = 0b1010100;
  let Inst{8} = 0b0;
  let Inst{7-4} = 0b0000;
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def INC_reg_Q : BedrockForm<"INC", 2, (outs GPR64:$dst), (ins GPR64:$dst_in),
    "inc.q\t$dst", "$dst = $dst_in"> {
  bits<4> dst;
  let Inst{15-9} = 0b1010100;
  let Inst{8} = 0b1;
  let Inst{7-4} = 0b0000;
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def INVASID_imm16 : BedrockForm<"INVASID", 3, (outs), (ins uimm_i16:$asid),
    "invasid\t$asid", ""> {
  bits<0> asid;
  let Inst{23-22} = 0b11;
  let Inst{17-0} = 0b111011110000000100;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let hasSideEffects = 1;
}

def INVDCACHE_ea : BedrockForm<"INVDCACHE", 3, (outs), (ins mem_1:$address),
    "invdcache\t$address", ""> {
  bits<7> address;
  let Inst{23-22} = 0b11;
  let Inst{17-7} = 0b11101000100;
  let Inst{6-0} = address{6-0};
  let EALow = 0;
  let hasSideEffects = 1;
}

def INVICACHE_ea : BedrockForm<"INVICACHE", 3, (outs), (ins mem_1:$address),
    "invicache\t$address", ""> {
  bits<7> address;
  let Inst{23-22} = 0b11;
  let Inst{17-7} = 0b11101000101;
  let Inst{6-0} = address{6-0};
  let EALow = 0;
  let hasSideEffects = 1;
}

def INVPAGE_ea : BedrockForm<"INVPAGE", 3, (outs), (ins mem_1:$address),
    "invpage\t$address", ""> {
  bits<7> address;
  let Inst{23-22} = 0b11;
  let Inst{17-7} = 0b11101000110;
  let Inst{6-0} = address{6-0};
  let EALow = 0;
  let hasSideEffects = 1;
}

def INVPAGE_reg : BedrockForm<"INVPAGE", 3, (outs), (ins GPR64:$address),
    "invpage\t$address", ""> {
  bits<4> address;
  let Inst{23-22} = 0b11;
  let Inst{17-4} = 0b11101101000110;
  let Inst{3-0} = address{3-0};
  let hasSideEffects = 1;
}

def INVTLB_none : BedrockForm<"INVTLB", 3, (outs), (ins),
    "invtlb", ""> {
  let Inst{23-22} = 0b11;
  let Inst{17-0} = 0b111011110000000101;
  let hasSideEffects = 1;
}

def JMP_ea_L : BedrockForm<"JMP", 3, (outs), (ins mem_4:$target),
    "jmp.l\t$target", ""> {
  bits<7> target;
  let Inst{23-22} = 0b11;
  let Inst{17-12} = 0b111001;
  let Inst{11} = 0b0;
  let Inst{10-7} = 0b1010;
  let Inst{6-0} = target{6-0};
  let EALow = 0;
  let mayLoad = 1;
  let isBranch = 1;
  let isTerminator = 1;
  let isBarrier = 1;
  let isIndirectBranch = 1;
}

def JMP_ea_Q : BedrockForm<"JMP", 3, (outs), (ins mem_8:$target),
    "jmp.q\t$target", ""> {
  bits<7> target;
  let Inst{23-22} = 0b11;
  let Inst{17-12} = 0b111001;
  let Inst{11} = 0b1;
  let Inst{10-7} = 0b1010;
  let Inst{6-0} = target{6-0};
  let EALow = 0;
  let mayLoad = 1;
  let isBranch = 1;
  let isTerminator = 1;
  let isBarrier = 1;
  let isIndirectBranch = 1;
}

def JMP_reg_L : BedrockForm<"JMP", 3, (outs), (ins GPR64:$target),
    "jmp.l\t$target", ""> {
  bits<4> target;
  let Inst{23-22} = 0b11;
  let Inst{17-7} = 0b11101100001;
  let Inst{6} = 0b0;
  let Inst{5-4} = 0b10;
  let Inst{3-0} = target{3-0};
  let isBranch = 1;
  let isTerminator = 1;
  let isBarrier = 1;
  let isIndirectBranch = 1;
}

def JMP_reg_Q : BedrockForm<"JMP", 3, (outs), (ins GPR64:$target),
    "jmp.q\t$target", ""> {
  bits<4> target;
  let Inst{23-22} = 0b11;
  let Inst{17-7} = 0b11101100001;
  let Inst{6} = 0b1;
  let Inst{5-4} = 0b10;
  let Inst{3-0} = target{3-0};
  let isBranch = 1;
  let isTerminator = 1;
  let isBarrier = 1;
  let isIndirectBranch = 1;
}

def JMP_rel_I16 : BedrockForm<"JMP", 3, (outs), (ins rel_i16:$target),
    "jmp\t$target", ""> {
  bits<0> target;
  let Inst{23-22} = 0b11;
  let Inst{17-1} = 0b11101111000000011;
  let Inst{0} = 0b0;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let isBranch = 1;
  let isTerminator = 1;
  let isBarrier = 1;
}

def JMP_rel_I32 : BedrockForm<"JMP", 3, (outs), (ins rel_i32:$target),
    "jmp\t$target", ""> {
  bits<0> target;
  let Inst{23-22} = 0b11;
  let Inst{17-1} = 0b11101111000000011;
  let Inst{0} = 0b1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let isBranch = 1;
  let isTerminator = 1;
  let isBarrier = 1;
}

def JMP_rel_b : BedrockForm<"JMP", 2, (outs), (ins rel_f8:$target),
    "jmp\t$target", ""> {
  bits<8> target;
  let Inst{15-8} = 0b10100100;
  let Inst{7-0} = target{7-0};
  let isBranch = 1;
  let isTerminator = 1;
  let isBarrier = 1;
}

def Jcc_ea_L : BedrockForm<"Jcc", 4, (outs), (ins cc_fffc:$cc, mem_4:$target),
    "j${cc}.l\t$target", ""> {
  bits<4> cc;
  bits<7> target;
  let Inst{31-30} = 0b11;
  let Inst{25-12} = 0b11110110001001;
  let Inst{11} = 0b0;
  let Inst{10-7} = cc{3-0};
  let Inst{6-0} = target{6-0};
  let EALow = 1;
  let Uses = [FLAGS];
  let mayLoad = 1;
  let isBranch = 1;
  let isTerminator = 1;
  let isIndirectBranch = 1;
}

def Jcc_ea_Q : BedrockForm<"Jcc", 4, (outs), (ins cc_fffc:$cc, mem_8:$target),
    "j${cc}.q\t$target", ""> {
  bits<4> cc;
  bits<7> target;
  let Inst{31-30} = 0b11;
  let Inst{25-12} = 0b11110110001001;
  let Inst{11} = 0b1;
  let Inst{10-7} = cc{3-0};
  let Inst{6-0} = target{6-0};
  let EALow = 1;
  let Uses = [FLAGS];
  let mayLoad = 1;
  let isBranch = 1;
  let isTerminator = 1;
  let isIndirectBranch = 1;
}

def Jcc_reg_L : BedrockForm<"Jcc", 4, (outs), (ins cc_fffc:$cc, GPR64:$target),
    "j${cc}.l\t$target", ""> {
  bits<4> cc;
  bits<4> target;
  let Inst{31-30} = 0b11;
  let Inst{25-9} = 0b11110110011000001;
  let Inst{8} = 0b0;
  let Inst{7-4} = cc{3-0};
  let Inst{3-0} = target{3-0};
  let Uses = [FLAGS];
  let isBranch = 1;
  let isTerminator = 1;
  let isIndirectBranch = 1;
}

def Jcc_reg_Q : BedrockForm<"Jcc", 4, (outs), (ins cc_fffc:$cc, GPR64:$target),
    "j${cc}.q\t$target", ""> {
  bits<4> cc;
  bits<4> target;
  let Inst{31-30} = 0b11;
  let Inst{25-9} = 0b11110110011000001;
  let Inst{8} = 0b1;
  let Inst{7-4} = cc{3-0};
  let Inst{3-0} = target{3-0};
  let Uses = [FLAGS];
  let isBranch = 1;
  let isTerminator = 1;
  let isIndirectBranch = 1;
}

def Jcc_rel_I16 : BedrockForm<"Jcc", 3, (outs), (ins cc_fffc:$cc, rel_i16:$target),
    "j${cc}\t$target", ""> {
  bits<4> cc;
  bits<0> target;
  let Inst{23-22} = 0b11;
  let Inst{17-5} = 0b1110111000001;
  let Inst{4} = 0b0;
  let Inst{3-0} = cc{3-0};
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let Uses = [FLAGS];
  let isBranch = 1;
  let isTerminator = 1;
}

def Jcc_rel_I32 : BedrockForm<"Jcc", 3, (outs), (ins cc_fffc:$cc, rel_i32:$target),
    "j${cc}\t$target", ""> {
  bits<4> cc;
  bits<0> target;
  let Inst{23-22} = 0b11;
  let Inst{17-5} = 0b1110111000001;
  let Inst{4} = 0b1;
  let Inst{3-0} = cc{3-0};
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let Uses = [FLAGS];
  let isBranch = 1;
  let isTerminator = 1;
}

def Jcc_rel_b : BedrockForm<"Jcc", 2, (outs), (ins cc_fffc:$cc, rel_f8:$target),
    "j${cc}\t$target", ""> {
  bits<4> cc;
  bits<8> target;
  let Inst{15-12} = 0b1011;
  let Inst{11-8} = cc{3-0};
  let Inst{7-0} = target{7-0};
  let Uses = [FLAGS];
  let isBranch = 1;
  let isTerminator = 1;
}

def LCALL_ea : BedrockForm<"LCALL", 4, (outs), (ins GPR64:$segment, mem_8:$target),
    "lcall\t$segment, $target", ""> {
  bits<4> segment;
  bits<7> target;
  let Inst{31-30} = 0b11;
  let Inst{25-11} = 0b111100111000010;
  let Inst{10-7} = segment{3-0};
  let Inst{6-0} = target{6-0};
  let EALow = 1;
  let Defs = [SP];
  let Uses = [SP];
  let mayLoad = 1;
  let mayStore = 1;
  let isCall = 1;
}

def LCALL_imm_I8 : BedrockForm<"LCALL", 5, (outs), (ins GPR64:$segment, imm_i8_w64:$target),
    "lcall\t$segment, $target", ""> {
  bits<4> segment;
  bits<0> target;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011011;
  let Inst{5-2} = segment{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let Defs = [SP];
  let Uses = [SP];
  let mayStore = 1;
  let isCall = 1;
}

def LCALL_imm_I16 : BedrockForm<"LCALL", 5, (outs), (ins GPR64:$segment, imm_i16_w64:$target),
    "lcall\t$segment, $target", ""> {
  bits<4> segment;
  bits<0> target;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011011;
  let Inst{5-2} = segment{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let Defs = [SP];
  let Uses = [SP];
  let mayStore = 1;
  let isCall = 1;
}

def LCALL_imm_I32 : BedrockForm<"LCALL", 5, (outs), (ins GPR64:$segment, imm_i32_w64:$target),
    "lcall\t$segment, $target", ""> {
  bits<4> segment;
  bits<0> target;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011011;
  let Inst{5-2} = segment{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let Defs = [SP];
  let Uses = [SP];
  let mayStore = 1;
  let isCall = 1;
}

def LCALL_imm_I64 : BedrockForm<"LCALL", 5, (outs), (ins GPR64:$segment, imm_i64_w64:$target),
    "lcall\t$segment, $target", ""> {
  bits<4> segment;
  bits<0> target;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011011;
  let Inst{5-2} = segment{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let Defs = [SP];
  let Uses = [SP];
  let mayStore = 1;
  let isCall = 1;
}

def LCALL_reg : BedrockForm<"LCALL", 3, (outs), (ins GPR64:$segment, GPR64:$target),
    "lcall\t$segment, $target", ""> {
  bits<4> segment;
  bits<4> target;
  let Inst{23-22} = 0b11;
  let Inst{17-8} = 0b1100000001;
  let Inst{7-4} = segment{3-0};
  let Inst{3-0} = target{3-0};
  let Defs = [SP];
  let Uses = [SP];
  let mayStore = 1;
  let isCall = 1;
}

def LDP_ea_pair : BedrockForm<"LDP", 5, (outs GPRPairOp:$dst), (ins mem_16:$memory),
    "ldp\t$memory, $dst", ""> {
  bits<7> memory;
  bits<3> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-10} = 0b111111000101010111000000;
  let Inst{9-7} = dst{2-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 1;
  let mayLoad = 1;
}

def LEA_ea_reg_B : BedrockForm<"LEA", 3, (outs GPR64:$dst), (ins mem_1:$address),
    "lea.b\t$address, $dst", ""> {
  bits<7> address;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b00111;
  let Inst{12-11} = 0b00;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = address{6-0};
  let EALow = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def LEA_ea_reg_W : BedrockForm<"LEA", 3, (outs GPR64:$dst), (ins mem_2:$address),
    "lea.w\t$address, $dst", ""> {
  bits<7> address;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b00111;
  let Inst{12-11} = 0b01;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = address{6-0};
  let EALow = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def LEA_ea_reg_L : BedrockForm<"LEA", 3, (outs GPR64:$dst), (ins mem_4:$address),
    "lea.l\t$address, $dst", ""> {
  bits<7> address;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b00111;
  let Inst{12-11} = 0b10;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = address{6-0};
  let EALow = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def LEA_ea_reg_Q : BedrockForm<"LEA", 3, (outs GPR64:$dst), (ins mem_8:$address),
    "lea.q\t$address, $dst", ""> {
  bits<7> address;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b00111;
  let Inst{12-11} = 0b11;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = address{6-0};
  let EALow = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def LEA_reg_reg_B : BedrockForm<"LEA", 3, (outs GPR64:$dst), (ins GPR64:$address),
    "lea.b\t$address, $dst", ""> {
  bits<4> address;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10011;
  let Inst{12-11} = 0b00;
  let Inst{10-8} = 0b010;
  let Inst{7-4} = address{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def LEA_reg_reg_W : BedrockForm<"LEA", 3, (outs GPR64:$dst), (ins GPR64:$address),
    "lea.w\t$address, $dst", ""> {
  bits<4> address;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10011;
  let Inst{12-11} = 0b01;
  let Inst{10-8} = 0b010;
  let Inst{7-4} = address{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def LEA_reg_reg_L : BedrockForm<"LEA", 3, (outs GPR64:$dst), (ins GPR64:$address),
    "lea.l\t$address, $dst", ""> {
  bits<4> address;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10011;
  let Inst{12-11} = 0b10;
  let Inst{10-8} = 0b010;
  let Inst{7-4} = address{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def LEA_reg_reg_Q : BedrockForm<"LEA", 3, (outs GPR64:$dst), (ins GPR64:$address),
    "lea.q\t$address, $dst", ""> {
  bits<4> address;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10011;
  let Inst{12-11} = 0b11;
  let Inst{10-8} = 0b010;
  let Inst{7-4} = address{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def LJMP_ea : BedrockForm<"LJMP", 4, (outs), (ins GPR64:$segment, mem_8:$target),
    "ljmp\t$segment, $target", ""> {
  bits<4> segment;
  bits<7> target;
  let Inst{31-30} = 0b11;
  let Inst{25-11} = 0b111100111000011;
  let Inst{10-7} = segment{3-0};
  let Inst{6-0} = target{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let isBranch = 1;
  let isTerminator = 1;
  let isBarrier = 1;
  let isIndirectBranch = 1;
}

def LJMP_imm_I8 : BedrockForm<"LJMP", 5, (outs), (ins GPR64:$segment, imm_i8_w64:$target),
    "ljmp\t$segment, $target", ""> {
  bits<4> segment;
  bits<0> target;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011100;
  let Inst{5-2} = segment{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let isBranch = 1;
  let isTerminator = 1;
  let isBarrier = 1;
  let isIndirectBranch = 1;
}

def LJMP_imm_I16 : BedrockForm<"LJMP", 5, (outs), (ins GPR64:$segment, imm_i16_w64:$target),
    "ljmp\t$segment, $target", ""> {
  bits<4> segment;
  bits<0> target;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011100;
  let Inst{5-2} = segment{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let isBranch = 1;
  let isTerminator = 1;
  let isBarrier = 1;
  let isIndirectBranch = 1;
}

def LJMP_imm_I32 : BedrockForm<"LJMP", 5, (outs), (ins GPR64:$segment, imm_i32_w64:$target),
    "ljmp\t$segment, $target", ""> {
  bits<4> segment;
  bits<0> target;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011100;
  let Inst{5-2} = segment{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let isBranch = 1;
  let isTerminator = 1;
  let isBarrier = 1;
  let isIndirectBranch = 1;
}

def LJMP_imm_I64 : BedrockForm<"LJMP", 5, (outs), (ins GPR64:$segment, imm_i64_w64:$target),
    "ljmp\t$segment, $target", ""> {
  bits<4> segment;
  bits<0> target;
  let Inst{39-38} = 0b11;
  let Inst{33-6} = 0b1111110100000000010100011100;
  let Inst{5-2} = segment{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let isBranch = 1;
  let isTerminator = 1;
  let isBarrier = 1;
  let isIndirectBranch = 1;
}

def LJMP_reg : BedrockForm<"LJMP", 3, (outs), (ins GPR64:$segment, GPR64:$target),
    "ljmp\t$segment, $target", ""> {
  bits<4> segment;
  bits<4> target;
  let Inst{23-22} = 0b11;
  let Inst{17-8} = 0b1100000010;
  let Inst{7-4} = segment{3-0};
  let Inst{3-0} = target{3-0};
  let isBranch = 1;
  let isTerminator = 1;
  let isBarrier = 1;
  let isIndirectBranch = 1;
}

def LRET_lret : BedrockForm<"LRET", 1, (outs), (ins),
    "lret", ""> {
  let Inst{7-0} = 0b00000011;
  let Defs = [SP];
  let Uses = [SP];
  let mayLoad = 1;
  let isReturn = 1;
  let isTerminator = 1;
  let isBarrier = 1;
}

def MADD_regs_B : BedrockForm<"MADD", 5, (outs GPR64:$dst), (ins GPR64:$lhs, GPR64:$rhs, GPR64:$dst_in),
    "madd.b\t$lhs, $rhs, $dst", "$dst = $dst_in"> {
  bits<4> lhs;
  bits<4> rhs;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-16} = 0b111111000101010100;
  let Inst{15-14} = 0b00;
  let Inst{13-12} = 0b00;
  let Inst{11-8} = lhs{3-0};
  let Inst{7-4} = rhs{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MADD_regs_W : BedrockForm<"MADD", 5, (outs GPR64:$dst), (ins GPR64:$lhs, GPR64:$rhs, GPR64:$dst_in),
    "madd.w\t$lhs, $rhs, $dst", "$dst = $dst_in"> {
  bits<4> lhs;
  bits<4> rhs;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-16} = 0b111111000101010100;
  let Inst{15-14} = 0b01;
  let Inst{13-12} = 0b00;
  let Inst{11-8} = lhs{3-0};
  let Inst{7-4} = rhs{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MADD_regs_L : BedrockForm<"MADD", 5, (outs GPR64:$dst), (ins GPR64:$lhs, GPR64:$rhs, GPR64:$dst_in),
    "madd.l\t$lhs, $rhs, $dst", "$dst = $dst_in"> {
  bits<4> lhs;
  bits<4> rhs;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-16} = 0b111111000101010100;
  let Inst{15-14} = 0b10;
  let Inst{13-12} = 0b00;
  let Inst{11-8} = lhs{3-0};
  let Inst{7-4} = rhs{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MADD_regs_Q : BedrockForm<"MADD", 5, (outs GPR64:$dst), (ins GPR64:$lhs, GPR64:$rhs, GPR64:$dst_in),
    "madd.q\t$lhs, $rhs, $dst", "$dst = $dst_in"> {
  bits<4> lhs;
  bits<4> rhs;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-16} = 0b111111000101010100;
  let Inst{15-14} = 0b11;
  let Inst{13-12} = 0b00;
  let Inst{11-8} = lhs{3-0};
  let Inst{7-4} = rhs{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MAXS_ea_reg_B : BedrockForm<"MAXS", 4, (outs GPR64:$dst), (ins mem_1:$src, GPR64:$dst_in),
    "maxs.b\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001001;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b010;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXS_ea_reg_W : BedrockForm<"MAXS", 4, (outs GPR64:$dst), (ins mem_2:$src, GPR64:$dst_in),
    "maxs.w\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001001;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b010;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXS_ea_reg_L : BedrockForm<"MAXS", 4, (outs GPR64:$dst), (ins mem_4:$src, GPR64:$dst_in),
    "maxs.l\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001001;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b010;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXS_ea_reg_Q : BedrockForm<"MAXS", 4, (outs GPR64:$dst), (ins mem_8:$src, GPR64:$dst_in),
    "maxs.q\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001001;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b010;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXS_imm_reg_B_I8 : BedrockForm<"MAXS", 5, (outs GPR64:$dst), (ins imm_i8_w8:$src, GPR64:$dst_in),
    "maxs.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110110;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXS_imm_reg_B_I16 : BedrockForm<"MAXS", 5, (outs GPR64:$dst), (ins imm_i16_w8:$src, GPR64:$dst_in),
    "maxs.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110110;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXS_imm_reg_B_I32 : BedrockForm<"MAXS", 5, (outs GPR64:$dst), (ins imm_i32_w8:$src, GPR64:$dst_in),
    "maxs.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110110;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXS_imm_reg_B_I64 : BedrockForm<"MAXS", 5, (outs GPR64:$dst), (ins imm_i64_w8:$src, GPR64:$dst_in),
    "maxs.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110110;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXS_imm_reg_W_I8 : BedrockForm<"MAXS", 5, (outs GPR64:$dst), (ins imm_i8_w16:$src, GPR64:$dst_in),
    "maxs.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110110;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXS_imm_reg_W_I16 : BedrockForm<"MAXS", 5, (outs GPR64:$dst), (ins imm_i16_w16:$src, GPR64:$dst_in),
    "maxs.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110110;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXS_imm_reg_W_I32 : BedrockForm<"MAXS", 5, (outs GPR64:$dst), (ins imm_i32_w16:$src, GPR64:$dst_in),
    "maxs.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110110;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXS_imm_reg_W_I64 : BedrockForm<"MAXS", 5, (outs GPR64:$dst), (ins imm_i64_w16:$src, GPR64:$dst_in),
    "maxs.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110110;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXS_imm_reg_L_I8 : BedrockForm<"MAXS", 5, (outs GPR64:$dst), (ins imm_i8_w32:$src, GPR64:$dst_in),
    "maxs.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110110;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXS_imm_reg_L_I16 : BedrockForm<"MAXS", 5, (outs GPR64:$dst), (ins imm_i16_w32:$src, GPR64:$dst_in),
    "maxs.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110110;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXS_imm_reg_L_I32 : BedrockForm<"MAXS", 5, (outs GPR64:$dst), (ins imm_i32_w32:$src, GPR64:$dst_in),
    "maxs.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110110;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXS_imm_reg_L_I64 : BedrockForm<"MAXS", 5, (outs GPR64:$dst), (ins imm_i64_w32:$src, GPR64:$dst_in),
    "maxs.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110110;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXS_imm_reg_Q_I8 : BedrockForm<"MAXS", 5, (outs GPR64:$dst), (ins imm_i8_w64:$src, GPR64:$dst_in),
    "maxs.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110110;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXS_imm_reg_Q_I16 : BedrockForm<"MAXS", 5, (outs GPR64:$dst), (ins imm_i16_w64:$src, GPR64:$dst_in),
    "maxs.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110110;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXS_imm_reg_Q_I32 : BedrockForm<"MAXS", 5, (outs GPR64:$dst), (ins imm_i32_w64:$src, GPR64:$dst_in),
    "maxs.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110110;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXS_imm_reg_Q_I64 : BedrockForm<"MAXS", 5, (outs GPR64:$dst), (ins imm_i64_w64:$src, GPR64:$dst_in),
    "maxs.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110110;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXS_reg_ea_B : BedrockForm<"MAXS", 4, (outs), (ins GPR64:$src, mem_1:$dst),
    "maxs.b\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001101;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b010;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXS_reg_ea_W : BedrockForm<"MAXS", 4, (outs), (ins GPR64:$src, mem_2:$dst),
    "maxs.w\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001101;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b010;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXS_reg_ea_L : BedrockForm<"MAXS", 4, (outs), (ins GPR64:$src, mem_4:$dst),
    "maxs.l\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001101;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b010;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXS_reg_ea_Q : BedrockForm<"MAXS", 4, (outs), (ins GPR64:$src, mem_8:$dst),
    "maxs.q\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001101;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b010;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXS_reg_reg_B : BedrockForm<"MAXS", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "maxs.b\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10001;
  let Inst{12-11} = 0b00;
  let Inst{10-8} = 0b010;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MAXS_reg_reg_W : BedrockForm<"MAXS", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "maxs.w\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10001;
  let Inst{12-11} = 0b01;
  let Inst{10-8} = 0b010;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MAXS_reg_reg_L : BedrockForm<"MAXS", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "maxs.l\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10001;
  let Inst{12-11} = 0b10;
  let Inst{10-8} = 0b010;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MAXS_reg_reg_Q : BedrockForm<"MAXS", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "maxs.q\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10001;
  let Inst{12-11} = 0b11;
  let Inst{10-8} = 0b010;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MAXU_ea_reg_B : BedrockForm<"MAXU", 4, (outs GPR64:$dst), (ins mem_1:$src, GPR64:$dst_in),
    "maxu.b\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001001;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b011;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXU_ea_reg_W : BedrockForm<"MAXU", 4, (outs GPR64:$dst), (ins mem_2:$src, GPR64:$dst_in),
    "maxu.w\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001001;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b011;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXU_ea_reg_L : BedrockForm<"MAXU", 4, (outs GPR64:$dst), (ins mem_4:$src, GPR64:$dst_in),
    "maxu.l\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001001;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b011;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXU_ea_reg_Q : BedrockForm<"MAXU", 4, (outs GPR64:$dst), (ins mem_8:$src, GPR64:$dst_in),
    "maxu.q\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001001;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b011;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXU_imm_reg_B_I8 : BedrockForm<"MAXU", 5, (outs GPR64:$dst), (ins imm_i8_w8:$src, GPR64:$dst_in),
    "maxu.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110111;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXU_imm_reg_B_I16 : BedrockForm<"MAXU", 5, (outs GPR64:$dst), (ins imm_i16_w8:$src, GPR64:$dst_in),
    "maxu.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110111;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXU_imm_reg_B_I32 : BedrockForm<"MAXU", 5, (outs GPR64:$dst), (ins imm_i32_w8:$src, GPR64:$dst_in),
    "maxu.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110111;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXU_imm_reg_B_I64 : BedrockForm<"MAXU", 5, (outs GPR64:$dst), (ins imm_i64_w8:$src, GPR64:$dst_in),
    "maxu.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110111;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXU_imm_reg_W_I8 : BedrockForm<"MAXU", 5, (outs GPR64:$dst), (ins imm_i8_w16:$src, GPR64:$dst_in),
    "maxu.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110111;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXU_imm_reg_W_I16 : BedrockForm<"MAXU", 5, (outs GPR64:$dst), (ins imm_i16_w16:$src, GPR64:$dst_in),
    "maxu.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110111;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXU_imm_reg_W_I32 : BedrockForm<"MAXU", 5, (outs GPR64:$dst), (ins imm_i32_w16:$src, GPR64:$dst_in),
    "maxu.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110111;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXU_imm_reg_W_I64 : BedrockForm<"MAXU", 5, (outs GPR64:$dst), (ins imm_i64_w16:$src, GPR64:$dst_in),
    "maxu.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110111;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXU_imm_reg_L_I8 : BedrockForm<"MAXU", 5, (outs GPR64:$dst), (ins imm_i8_w32:$src, GPR64:$dst_in),
    "maxu.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110111;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXU_imm_reg_L_I16 : BedrockForm<"MAXU", 5, (outs GPR64:$dst), (ins imm_i16_w32:$src, GPR64:$dst_in),
    "maxu.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110111;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXU_imm_reg_L_I32 : BedrockForm<"MAXU", 5, (outs GPR64:$dst), (ins imm_i32_w32:$src, GPR64:$dst_in),
    "maxu.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110111;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXU_imm_reg_L_I64 : BedrockForm<"MAXU", 5, (outs GPR64:$dst), (ins imm_i64_w32:$src, GPR64:$dst_in),
    "maxu.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110111;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXU_imm_reg_Q_I8 : BedrockForm<"MAXU", 5, (outs GPR64:$dst), (ins imm_i8_w64:$src, GPR64:$dst_in),
    "maxu.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110111;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXU_imm_reg_Q_I16 : BedrockForm<"MAXU", 5, (outs GPR64:$dst), (ins imm_i16_w64:$src, GPR64:$dst_in),
    "maxu.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110111;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXU_imm_reg_Q_I32 : BedrockForm<"MAXU", 5, (outs GPR64:$dst), (ins imm_i32_w64:$src, GPR64:$dst_in),
    "maxu.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110111;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXU_imm_reg_Q_I64 : BedrockForm<"MAXU", 5, (outs GPR64:$dst), (ins imm_i64_w64:$src, GPR64:$dst_in),
    "maxu.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100110111;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXU_reg_ea_B : BedrockForm<"MAXU", 4, (outs), (ins GPR64:$src, mem_1:$dst),
    "maxu.b\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001101;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b011;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXU_reg_ea_W : BedrockForm<"MAXU", 4, (outs), (ins GPR64:$src, mem_2:$dst),
    "maxu.w\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001101;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b011;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXU_reg_ea_L : BedrockForm<"MAXU", 4, (outs), (ins GPR64:$src, mem_4:$dst),
    "maxu.l\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001101;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b011;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXU_reg_ea_Q : BedrockForm<"MAXU", 4, (outs), (ins GPR64:$src, mem_8:$dst),
    "maxu.q\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001101;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b011;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MAXU_reg_reg_B : BedrockForm<"MAXU", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "maxu.b\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10001;
  let Inst{12-11} = 0b00;
  let Inst{10-8} = 0b011;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MAXU_reg_reg_W : BedrockForm<"MAXU", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "maxu.w\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10001;
  let Inst{12-11} = 0b01;
  let Inst{10-8} = 0b011;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MAXU_reg_reg_L : BedrockForm<"MAXU", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "maxu.l\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10001;
  let Inst{12-11} = 0b10;
  let Inst{10-8} = 0b011;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MAXU_reg_reg_Q : BedrockForm<"MAXU", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "maxu.q\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10001;
  let Inst{12-11} = 0b11;
  let Inst{10-8} = 0b011;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MINS_ea_reg_B : BedrockForm<"MINS", 4, (outs GPR64:$dst), (ins mem_1:$src, GPR64:$dst_in),
    "mins.b\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001001;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b100;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MINS_ea_reg_W : BedrockForm<"MINS", 4, (outs GPR64:$dst), (ins mem_2:$src, GPR64:$dst_in),
    "mins.w\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001001;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b100;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MINS_ea_reg_L : BedrockForm<"MINS", 4, (outs GPR64:$dst), (ins mem_4:$src, GPR64:$dst_in),
    "mins.l\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001001;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b100;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MINS_ea_reg_Q : BedrockForm<"MINS", 4, (outs GPR64:$dst), (ins mem_8:$src, GPR64:$dst_in),
    "mins.q\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001001;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b100;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MINS_imm_reg_B_I8 : BedrockForm<"MINS", 5, (outs GPR64:$dst), (ins imm_i8_w8:$src, GPR64:$dst_in),
    "mins.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111000;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MINS_imm_reg_B_I16 : BedrockForm<"MINS", 5, (outs GPR64:$dst), (ins imm_i16_w8:$src, GPR64:$dst_in),
    "mins.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111000;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def MINS_imm_reg_B_I32 : BedrockForm<"MINS", 5, (outs GPR64:$dst), (ins imm_i32_w8:$src, GPR64:$dst_in),
    "mins.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111000;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def MINS_imm_reg_B_I64 : BedrockForm<"MINS", 5, (outs GPR64:$dst), (ins imm_i64_w8:$src, GPR64:$dst_in),
    "mins.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111000;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def MINS_imm_reg_W_I8 : BedrockForm<"MINS", 5, (outs GPR64:$dst), (ins imm_i8_w16:$src, GPR64:$dst_in),
    "mins.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111000;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MINS_imm_reg_W_I16 : BedrockForm<"MINS", 5, (outs GPR64:$dst), (ins imm_i16_w16:$src, GPR64:$dst_in),
    "mins.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111000;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def MINS_imm_reg_W_I32 : BedrockForm<"MINS", 5, (outs GPR64:$dst), (ins imm_i32_w16:$src, GPR64:$dst_in),
    "mins.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111000;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def MINS_imm_reg_W_I64 : BedrockForm<"MINS", 5, (outs GPR64:$dst), (ins imm_i64_w16:$src, GPR64:$dst_in),
    "mins.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111000;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def MINS_imm_reg_L_I8 : BedrockForm<"MINS", 5, (outs GPR64:$dst), (ins imm_i8_w32:$src, GPR64:$dst_in),
    "mins.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111000;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MINS_imm_reg_L_I16 : BedrockForm<"MINS", 5, (outs GPR64:$dst), (ins imm_i16_w32:$src, GPR64:$dst_in),
    "mins.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111000;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def MINS_imm_reg_L_I32 : BedrockForm<"MINS", 5, (outs GPR64:$dst), (ins imm_i32_w32:$src, GPR64:$dst_in),
    "mins.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111000;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def MINS_imm_reg_L_I64 : BedrockForm<"MINS", 5, (outs GPR64:$dst), (ins imm_i64_w32:$src, GPR64:$dst_in),
    "mins.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111000;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def MINS_imm_reg_Q_I8 : BedrockForm<"MINS", 5, (outs GPR64:$dst), (ins imm_i8_w64:$src, GPR64:$dst_in),
    "mins.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111000;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MINS_imm_reg_Q_I16 : BedrockForm<"MINS", 5, (outs GPR64:$dst), (ins imm_i16_w64:$src, GPR64:$dst_in),
    "mins.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111000;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def MINS_imm_reg_Q_I32 : BedrockForm<"MINS", 5, (outs GPR64:$dst), (ins imm_i32_w64:$src, GPR64:$dst_in),
    "mins.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111000;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def MINS_imm_reg_Q_I64 : BedrockForm<"MINS", 5, (outs GPR64:$dst), (ins imm_i64_w64:$src, GPR64:$dst_in),
    "mins.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111000;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def MINS_reg_ea_B : BedrockForm<"MINS", 4, (outs), (ins GPR64:$src, mem_1:$dst),
    "mins.b\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001101;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b100;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MINS_reg_ea_W : BedrockForm<"MINS", 4, (outs), (ins GPR64:$src, mem_2:$dst),
    "mins.w\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001101;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b100;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MINS_reg_ea_L : BedrockForm<"MINS", 4, (outs), (ins GPR64:$src, mem_4:$dst),
    "mins.l\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001101;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b100;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MINS_reg_ea_Q : BedrockForm<"MINS", 4, (outs), (ins GPR64:$src, mem_8:$dst),
    "mins.q\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001101;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b100;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MINS_reg_reg_B : BedrockForm<"MINS", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "mins.b\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10001;
  let Inst{12-11} = 0b00;
  let Inst{10-8} = 0b100;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MINS_reg_reg_W : BedrockForm<"MINS", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "mins.w\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10001;
  let Inst{12-11} = 0b01;
  let Inst{10-8} = 0b100;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MINS_reg_reg_L : BedrockForm<"MINS", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "mins.l\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10001;
  let Inst{12-11} = 0b10;
  let Inst{10-8} = 0b100;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MINS_reg_reg_Q : BedrockForm<"MINS", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "mins.q\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10001;
  let Inst{12-11} = 0b11;
  let Inst{10-8} = 0b100;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MINU_ea_reg_B : BedrockForm<"MINU", 4, (outs GPR64:$dst), (ins mem_1:$src, GPR64:$dst_in),
    "minu.b\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001001;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b101;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MINU_ea_reg_W : BedrockForm<"MINU", 4, (outs GPR64:$dst), (ins mem_2:$src, GPR64:$dst_in),
    "minu.w\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001001;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b101;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MINU_ea_reg_L : BedrockForm<"MINU", 4, (outs GPR64:$dst), (ins mem_4:$src, GPR64:$dst_in),
    "minu.l\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001001;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b101;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MINU_ea_reg_Q : BedrockForm<"MINU", 4, (outs GPR64:$dst), (ins mem_8:$src, GPR64:$dst_in),
    "minu.q\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001001;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b101;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MINU_imm_reg_B_I8 : BedrockForm<"MINU", 5, (outs GPR64:$dst), (ins imm_i8_w8:$src, GPR64:$dst_in),
    "minu.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111001;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MINU_imm_reg_B_I16 : BedrockForm<"MINU", 5, (outs GPR64:$dst), (ins imm_i16_w8:$src, GPR64:$dst_in),
    "minu.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111001;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def MINU_imm_reg_B_I32 : BedrockForm<"MINU", 5, (outs GPR64:$dst), (ins imm_i32_w8:$src, GPR64:$dst_in),
    "minu.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111001;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def MINU_imm_reg_B_I64 : BedrockForm<"MINU", 5, (outs GPR64:$dst), (ins imm_i64_w8:$src, GPR64:$dst_in),
    "minu.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111001;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def MINU_imm_reg_W_I8 : BedrockForm<"MINU", 5, (outs GPR64:$dst), (ins imm_i8_w16:$src, GPR64:$dst_in),
    "minu.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111001;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MINU_imm_reg_W_I16 : BedrockForm<"MINU", 5, (outs GPR64:$dst), (ins imm_i16_w16:$src, GPR64:$dst_in),
    "minu.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111001;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def MINU_imm_reg_W_I32 : BedrockForm<"MINU", 5, (outs GPR64:$dst), (ins imm_i32_w16:$src, GPR64:$dst_in),
    "minu.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111001;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def MINU_imm_reg_W_I64 : BedrockForm<"MINU", 5, (outs GPR64:$dst), (ins imm_i64_w16:$src, GPR64:$dst_in),
    "minu.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111001;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def MINU_imm_reg_L_I8 : BedrockForm<"MINU", 5, (outs GPR64:$dst), (ins imm_i8_w32:$src, GPR64:$dst_in),
    "minu.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111001;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MINU_imm_reg_L_I16 : BedrockForm<"MINU", 5, (outs GPR64:$dst), (ins imm_i16_w32:$src, GPR64:$dst_in),
    "minu.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111001;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def MINU_imm_reg_L_I32 : BedrockForm<"MINU", 5, (outs GPR64:$dst), (ins imm_i32_w32:$src, GPR64:$dst_in),
    "minu.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111001;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def MINU_imm_reg_L_I64 : BedrockForm<"MINU", 5, (outs GPR64:$dst), (ins imm_i64_w32:$src, GPR64:$dst_in),
    "minu.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111001;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def MINU_imm_reg_Q_I8 : BedrockForm<"MINU", 5, (outs GPR64:$dst), (ins imm_i8_w64:$src, GPR64:$dst_in),
    "minu.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111001;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MINU_imm_reg_Q_I16 : BedrockForm<"MINU", 5, (outs GPR64:$dst), (ins imm_i16_w64:$src, GPR64:$dst_in),
    "minu.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111001;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def MINU_imm_reg_Q_I32 : BedrockForm<"MINU", 5, (outs GPR64:$dst), (ins imm_i32_w64:$src, GPR64:$dst_in),
    "minu.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111001;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def MINU_imm_reg_Q_I64 : BedrockForm<"MINU", 5, (outs GPR64:$dst), (ins imm_i64_w64:$src, GPR64:$dst_in),
    "minu.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111001;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def MINU_reg_ea_B : BedrockForm<"MINU", 4, (outs), (ins GPR64:$src, mem_1:$dst),
    "minu.b\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001101;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b101;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MINU_reg_ea_W : BedrockForm<"MINU", 4, (outs), (ins GPR64:$src, mem_2:$dst),
    "minu.w\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001101;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b101;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MINU_reg_ea_L : BedrockForm<"MINU", 4, (outs), (ins GPR64:$src, mem_4:$dst),
    "minu.l\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001101;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b101;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MINU_reg_ea_Q : BedrockForm<"MINU", 4, (outs), (ins GPR64:$src, mem_8:$dst),
    "minu.q\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001101;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b101;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MINU_reg_reg_B : BedrockForm<"MINU", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "minu.b\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10001;
  let Inst{12-11} = 0b00;
  let Inst{10-8} = 0b101;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MINU_reg_reg_W : BedrockForm<"MINU", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "minu.w\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10001;
  let Inst{12-11} = 0b01;
  let Inst{10-8} = 0b101;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MINU_reg_reg_L : BedrockForm<"MINU", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "minu.l\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10001;
  let Inst{12-11} = 0b10;
  let Inst{10-8} = 0b101;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MINU_reg_reg_Q : BedrockForm<"MINU", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "minu.q\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10001;
  let Inst{12-11} = 0b11;
  let Inst{10-8} = 0b101;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MODS_ea_reg_B : BedrockForm<"MODS", 4, (outs GPR64:$dst), (ins mem_1:$src, GPR64:$dst_in),
    "mods.b\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001011;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b011;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MODS_ea_reg_W : BedrockForm<"MODS", 4, (outs GPR64:$dst), (ins mem_2:$src, GPR64:$dst_in),
    "mods.w\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001011;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b011;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MODS_ea_reg_L : BedrockForm<"MODS", 4, (outs GPR64:$dst), (ins mem_4:$src, GPR64:$dst_in),
    "mods.l\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001011;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b011;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MODS_ea_reg_Q : BedrockForm<"MODS", 4, (outs GPR64:$dst), (ins mem_8:$src, GPR64:$dst_in),
    "mods.q\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001011;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b011;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MODS_imm_reg_B_I8 : BedrockForm<"MODS", 5, (outs GPR64:$dst), (ins imm_i8_w8:$src, GPR64:$dst_in),
    "mods.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111010;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MODS_imm_reg_B_I16 : BedrockForm<"MODS", 5, (outs GPR64:$dst), (ins imm_i16_w8:$src, GPR64:$dst_in),
    "mods.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111010;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def MODS_imm_reg_B_I32 : BedrockForm<"MODS", 5, (outs GPR64:$dst), (ins imm_i32_w8:$src, GPR64:$dst_in),
    "mods.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111010;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def MODS_imm_reg_B_I64 : BedrockForm<"MODS", 5, (outs GPR64:$dst), (ins imm_i64_w8:$src, GPR64:$dst_in),
    "mods.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111010;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def MODS_imm_reg_W_I8 : BedrockForm<"MODS", 5, (outs GPR64:$dst), (ins imm_i8_w16:$src, GPR64:$dst_in),
    "mods.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111010;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MODS_imm_reg_W_I16 : BedrockForm<"MODS", 5, (outs GPR64:$dst), (ins imm_i16_w16:$src, GPR64:$dst_in),
    "mods.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111010;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def MODS_imm_reg_W_I32 : BedrockForm<"MODS", 5, (outs GPR64:$dst), (ins imm_i32_w16:$src, GPR64:$dst_in),
    "mods.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111010;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def MODS_imm_reg_W_I64 : BedrockForm<"MODS", 5, (outs GPR64:$dst), (ins imm_i64_w16:$src, GPR64:$dst_in),
    "mods.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111010;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def MODS_imm_reg_L_I8 : BedrockForm<"MODS", 5, (outs GPR64:$dst), (ins imm_i8_w32:$src, GPR64:$dst_in),
    "mods.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111010;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MODS_imm_reg_L_I16 : BedrockForm<"MODS", 5, (outs GPR64:$dst), (ins imm_i16_w32:$src, GPR64:$dst_in),
    "mods.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111010;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def MODS_imm_reg_L_I32 : BedrockForm<"MODS", 5, (outs GPR64:$dst), (ins imm_i32_w32:$src, GPR64:$dst_in),
    "mods.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111010;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def MODS_imm_reg_L_I64 : BedrockForm<"MODS", 5, (outs GPR64:$dst), (ins imm_i64_w32:$src, GPR64:$dst_in),
    "mods.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111010;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def MODS_imm_reg_Q_I8 : BedrockForm<"MODS", 5, (outs GPR64:$dst), (ins imm_i8_w64:$src, GPR64:$dst_in),
    "mods.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111010;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MODS_imm_reg_Q_I16 : BedrockForm<"MODS", 5, (outs GPR64:$dst), (ins imm_i16_w64:$src, GPR64:$dst_in),
    "mods.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111010;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def MODS_imm_reg_Q_I32 : BedrockForm<"MODS", 5, (outs GPR64:$dst), (ins imm_i32_w64:$src, GPR64:$dst_in),
    "mods.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111010;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def MODS_imm_reg_Q_I64 : BedrockForm<"MODS", 5, (outs GPR64:$dst), (ins imm_i64_w64:$src, GPR64:$dst_in),
    "mods.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111010;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def MODS_reg_reg_B : BedrockForm<"MODS", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "mods.b\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10011;
  let Inst{12-11} = 0b00;
  let Inst{10-8} = 0b011;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MODS_reg_reg_W : BedrockForm<"MODS", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "mods.w\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10011;
  let Inst{12-11} = 0b01;
  let Inst{10-8} = 0b011;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MODS_reg_reg_L : BedrockForm<"MODS", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "mods.l\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10011;
  let Inst{12-11} = 0b10;
  let Inst{10-8} = 0b011;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MODS_reg_reg_Q : BedrockForm<"MODS", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "mods.q\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10011;
  let Inst{12-11} = 0b11;
  let Inst{10-8} = 0b011;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MODU_ea_reg_B : BedrockForm<"MODU", 4, (outs GPR64:$dst), (ins mem_1:$src, GPR64:$dst_in),
    "modu.b\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001011;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b100;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MODU_ea_reg_W : BedrockForm<"MODU", 4, (outs GPR64:$dst), (ins mem_2:$src, GPR64:$dst_in),
    "modu.w\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001011;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b100;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MODU_ea_reg_L : BedrockForm<"MODU", 4, (outs GPR64:$dst), (ins mem_4:$src, GPR64:$dst_in),
    "modu.l\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001011;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b100;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MODU_ea_reg_Q : BedrockForm<"MODU", 4, (outs GPR64:$dst), (ins mem_8:$src, GPR64:$dst_in),
    "modu.q\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001011;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b100;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MODU_imm_reg_B_I8 : BedrockForm<"MODU", 5, (outs GPR64:$dst), (ins imm_i8_w8:$src, GPR64:$dst_in),
    "modu.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111011;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MODU_imm_reg_B_I16 : BedrockForm<"MODU", 5, (outs GPR64:$dst), (ins imm_i16_w8:$src, GPR64:$dst_in),
    "modu.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111011;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def MODU_imm_reg_B_I32 : BedrockForm<"MODU", 5, (outs GPR64:$dst), (ins imm_i32_w8:$src, GPR64:$dst_in),
    "modu.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111011;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def MODU_imm_reg_B_I64 : BedrockForm<"MODU", 5, (outs GPR64:$dst), (ins imm_i64_w8:$src, GPR64:$dst_in),
    "modu.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111011;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def MODU_imm_reg_W_I8 : BedrockForm<"MODU", 5, (outs GPR64:$dst), (ins imm_i8_w16:$src, GPR64:$dst_in),
    "modu.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111011;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MODU_imm_reg_W_I16 : BedrockForm<"MODU", 5, (outs GPR64:$dst), (ins imm_i16_w16:$src, GPR64:$dst_in),
    "modu.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111011;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def MODU_imm_reg_W_I32 : BedrockForm<"MODU", 5, (outs GPR64:$dst), (ins imm_i32_w16:$src, GPR64:$dst_in),
    "modu.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111011;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def MODU_imm_reg_W_I64 : BedrockForm<"MODU", 5, (outs GPR64:$dst), (ins imm_i64_w16:$src, GPR64:$dst_in),
    "modu.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111011;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def MODU_imm_reg_L_I8 : BedrockForm<"MODU", 5, (outs GPR64:$dst), (ins imm_i8_w32:$src, GPR64:$dst_in),
    "modu.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111011;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MODU_imm_reg_L_I16 : BedrockForm<"MODU", 5, (outs GPR64:$dst), (ins imm_i16_w32:$src, GPR64:$dst_in),
    "modu.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111011;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def MODU_imm_reg_L_I32 : BedrockForm<"MODU", 5, (outs GPR64:$dst), (ins imm_i32_w32:$src, GPR64:$dst_in),
    "modu.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111011;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def MODU_imm_reg_L_I64 : BedrockForm<"MODU", 5, (outs GPR64:$dst), (ins imm_i64_w32:$src, GPR64:$dst_in),
    "modu.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111011;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def MODU_imm_reg_Q_I8 : BedrockForm<"MODU", 5, (outs GPR64:$dst), (ins imm_i8_w64:$src, GPR64:$dst_in),
    "modu.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111011;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MODU_imm_reg_Q_I16 : BedrockForm<"MODU", 5, (outs GPR64:$dst), (ins imm_i16_w64:$src, GPR64:$dst_in),
    "modu.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111011;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def MODU_imm_reg_Q_I32 : BedrockForm<"MODU", 5, (outs GPR64:$dst), (ins imm_i32_w64:$src, GPR64:$dst_in),
    "modu.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111011;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def MODU_imm_reg_Q_I64 : BedrockForm<"MODU", 5, (outs GPR64:$dst), (ins imm_i64_w64:$src, GPR64:$dst_in),
    "modu.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111011;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def MODU_reg_reg_B : BedrockForm<"MODU", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "modu.b\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10011;
  let Inst{12-11} = 0b00;
  let Inst{10-8} = 0b100;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MODU_reg_reg_W : BedrockForm<"MODU", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "modu.w\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10011;
  let Inst{12-11} = 0b01;
  let Inst{10-8} = 0b100;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MODU_reg_reg_L : BedrockForm<"MODU", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "modu.l\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10011;
  let Inst{12-11} = 0b10;
  let Inst{10-8} = 0b100;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MODU_reg_reg_Q : BedrockForm<"MODU", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "modu.q\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10011;
  let Inst{12-11} = 0b11;
  let Inst{10-8} = 0b100;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MOVACQ_ea_reg_B : BedrockForm<"MOVACQ", 5, (outs GPR64:$dst), (ins mem_1:$memory),
    "movacq.b\t$memory, $dst", ""> {
  bits<7> memory;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-16} = 0b111111000101010000;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b000;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 1;
  let mayLoad = 1;
}

def MOVACQ_ea_reg_W : BedrockForm<"MOVACQ", 5, (outs GPR64:$dst), (ins mem_2:$memory),
    "movacq.w\t$memory, $dst", ""> {
  bits<7> memory;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-16} = 0b111111000101010000;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b000;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 1;
  let mayLoad = 1;
}

def MOVACQ_ea_reg_L : BedrockForm<"MOVACQ", 5, (outs GPR64:$dst), (ins mem_4:$memory),
    "movacq.l\t$memory, $dst", ""> {
  bits<7> memory;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-16} = 0b111111000101010000;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b000;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 1;
  let mayLoad = 1;
}

def MOVACQ_ea_reg_Q : BedrockForm<"MOVACQ", 5, (outs GPR64:$dst), (ins mem_8:$memory),
    "movacq.q\t$memory, $dst", ""> {
  bits<7> memory;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-16} = 0b111111000101010000;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b000;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 1;
  let mayLoad = 1;
}

def MOVCU_ea_ea_B : BedrockForm<"MOVCU", 4, (outs), (ins mem_1:$src, mem_1:$dst),
    "movcu.b\t$src, $dst", ""> {
  bits<7> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111000101;
  let Inst{15-14} = 0b00;
  let Inst{13-7} = src{6-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 5;
  let EAHigh = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVCU_ea_ea_W : BedrockForm<"MOVCU", 4, (outs), (ins mem_2:$src, mem_2:$dst),
    "movcu.w\t$src, $dst", ""> {
  bits<7> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111000101;
  let Inst{15-14} = 0b01;
  let Inst{13-7} = src{6-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 5;
  let EAHigh = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVCU_ea_ea_L : BedrockForm<"MOVCU", 4, (outs), (ins mem_4:$src, mem_4:$dst),
    "movcu.l\t$src, $dst", ""> {
  bits<7> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111000101;
  let Inst{15-14} = 0b10;
  let Inst{13-7} = src{6-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 5;
  let EAHigh = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVCU_ea_ea_Q : BedrockForm<"MOVCU", 4, (outs), (ins mem_8:$src, mem_8:$dst),
    "movcu.q\t$src, $dst", ""> {
  bits<7> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111000101;
  let Inst{15-14} = 0b11;
  let Inst{13-7} = src{6-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 5;
  let EAHigh = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVCU_imm_ea_B_I8 : BedrockForm<"MOVCU", 5, (outs), (ins imm_i8_w8:$src, mem_1:$dst),
    "movcu.b\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000101001;
  let Inst{10-9} = 0b00;
  let Inst{8-7} = 0b00;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVCU_imm_ea_B_I16 : BedrockForm<"MOVCU", 5, (outs), (ins imm_i16_w8:$src, mem_1:$dst),
    "movcu.b\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000101001;
  let Inst{10-9} = 0b00;
  let Inst{8-7} = 0b01;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVCU_imm_ea_B_I32 : BedrockForm<"MOVCU", 5, (outs), (ins imm_i32_w8:$src, mem_1:$dst),
    "movcu.b\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000101001;
  let Inst{10-9} = 0b00;
  let Inst{8-7} = 0b10;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVCU_imm_ea_B_I64 : BedrockForm<"MOVCU", 5, (outs), (ins imm_i64_w8:$src, mem_1:$dst),
    "movcu.b\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000101001;
  let Inst{10-9} = 0b00;
  let Inst{8-7} = 0b11;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 8;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVCU_imm_ea_W_I8 : BedrockForm<"MOVCU", 5, (outs), (ins imm_i8_w16:$src, mem_2:$dst),
    "movcu.w\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000101001;
  let Inst{10-9} = 0b01;
  let Inst{8-7} = 0b00;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVCU_imm_ea_W_I16 : BedrockForm<"MOVCU", 5, (outs), (ins imm_i16_w16:$src, mem_2:$dst),
    "movcu.w\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000101001;
  let Inst{10-9} = 0b01;
  let Inst{8-7} = 0b01;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVCU_imm_ea_W_I32 : BedrockForm<"MOVCU", 5, (outs), (ins imm_i32_w16:$src, mem_2:$dst),
    "movcu.w\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000101001;
  let Inst{10-9} = 0b01;
  let Inst{8-7} = 0b10;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVCU_imm_ea_W_I64 : BedrockForm<"MOVCU", 5, (outs), (ins imm_i64_w16:$src, mem_2:$dst),
    "movcu.w\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000101001;
  let Inst{10-9} = 0b01;
  let Inst{8-7} = 0b11;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 8;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVCU_imm_ea_L_I8 : BedrockForm<"MOVCU", 5, (outs), (ins imm_i8_w32:$src, mem_4:$dst),
    "movcu.l\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000101001;
  let Inst{10-9} = 0b10;
  let Inst{8-7} = 0b00;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVCU_imm_ea_L_I16 : BedrockForm<"MOVCU", 5, (outs), (ins imm_i16_w32:$src, mem_4:$dst),
    "movcu.l\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000101001;
  let Inst{10-9} = 0b10;
  let Inst{8-7} = 0b01;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVCU_imm_ea_L_I32 : BedrockForm<"MOVCU", 5, (outs), (ins imm_i32_w32:$src, mem_4:$dst),
    "movcu.l\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000101001;
  let Inst{10-9} = 0b10;
  let Inst{8-7} = 0b10;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVCU_imm_ea_L_I64 : BedrockForm<"MOVCU", 5, (outs), (ins imm_i64_w32:$src, mem_4:$dst),
    "movcu.l\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000101001;
  let Inst{10-9} = 0b10;
  let Inst{8-7} = 0b11;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 8;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVCU_imm_ea_Q_I8 : BedrockForm<"MOVCU", 5, (outs), (ins imm_i8_w64:$src, mem_8:$dst),
    "movcu.q\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000101001;
  let Inst{10-9} = 0b11;
  let Inst{8-7} = 0b00;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVCU_imm_ea_Q_I16 : BedrockForm<"MOVCU", 5, (outs), (ins imm_i16_w64:$src, mem_8:$dst),
    "movcu.q\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000101001;
  let Inst{10-9} = 0b11;
  let Inst{8-7} = 0b01;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVCU_imm_ea_Q_I32 : BedrockForm<"MOVCU", 5, (outs), (ins imm_i32_w64:$src, mem_8:$dst),
    "movcu.q\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000101001;
  let Inst{10-9} = 0b11;
  let Inst{8-7} = 0b10;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVCU_imm_ea_Q_I64 : BedrockForm<"MOVCU", 5, (outs), (ins imm_i64_w64:$src, mem_8:$dst),
    "movcu.q\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000101001;
  let Inst{10-9} = 0b11;
  let Inst{8-7} = 0b11;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 8;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVCU_reg_ea_B : BedrockForm<"MOVCU", 4, (outs), (ins GPR64:$src, mem_1:$dst),
    "movcu.b\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001110;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b000;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVCU_reg_ea_W : BedrockForm<"MOVCU", 4, (outs), (ins GPR64:$src, mem_2:$dst),
    "movcu.w\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001110;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b000;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVCU_reg_ea_L : BedrockForm<"MOVCU", 4, (outs), (ins GPR64:$src, mem_4:$dst),
    "movcu.l\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001110;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b000;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVCU_reg_ea_Q : BedrockForm<"MOVCU", 4, (outs), (ins GPR64:$src, mem_8:$dst),
    "movcu.q\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001110;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b000;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVNT_reg_ea_B : BedrockForm<"MOVNT", 4, (outs), (ins GPR64:$src, mem_1:$dst),
    "movnt.b\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001110;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b100;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVNT_reg_ea_W : BedrockForm<"MOVNT", 4, (outs), (ins GPR64:$src, mem_2:$dst),
    "movnt.w\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001110;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b100;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVNT_reg_ea_L : BedrockForm<"MOVNT", 4, (outs), (ins GPR64:$src, mem_4:$dst),
    "movnt.l\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001110;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b100;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVNT_reg_ea_Q : BedrockForm<"MOVNT", 4, (outs), (ins GPR64:$src, mem_8:$dst),
    "movnt.q\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001110;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b100;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVREL_reg_ea_B : BedrockForm<"MOVREL", 5, (outs), (ins GPR64:$src, mem_1:$memory),
    "movrel.b\t$src, $memory", ""> {
  bits<4> src;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-16} = 0b111111000101010001;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b000;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 1;
  let mayStore = 1;
}

def MOVREL_reg_ea_W : BedrockForm<"MOVREL", 5, (outs), (ins GPR64:$src, mem_2:$memory),
    "movrel.w\t$src, $memory", ""> {
  bits<4> src;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-16} = 0b111111000101010001;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b000;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 1;
  let mayStore = 1;
}

def MOVREL_reg_ea_L : BedrockForm<"MOVREL", 5, (outs), (ins GPR64:$src, mem_4:$memory),
    "movrel.l\t$src, $memory", ""> {
  bits<4> src;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-16} = 0b111111000101010001;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b000;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 1;
  let mayStore = 1;
}

def MOVREL_reg_ea_Q : BedrockForm<"MOVREL", 5, (outs), (ins GPR64:$src, mem_8:$memory),
    "movrel.q\t$src, $memory", ""> {
  bits<4> src;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-16} = 0b111111000101010001;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b000;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 1;
  let mayStore = 1;
}

def MOVUC_ea_ea_B : BedrockForm<"MOVUC", 4, (outs), (ins mem_1:$src, mem_1:$dst),
    "movuc.b\t$src, $dst", ""> {
  bits<7> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111000110;
  let Inst{15-14} = 0b00;
  let Inst{13-7} = src{6-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 5;
  let EAHigh = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVUC_ea_ea_W : BedrockForm<"MOVUC", 4, (outs), (ins mem_2:$src, mem_2:$dst),
    "movuc.w\t$src, $dst", ""> {
  bits<7> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111000110;
  let Inst{15-14} = 0b01;
  let Inst{13-7} = src{6-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 5;
  let EAHigh = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVUC_ea_ea_L : BedrockForm<"MOVUC", 4, (outs), (ins mem_4:$src, mem_4:$dst),
    "movuc.l\t$src, $dst", ""> {
  bits<7> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111000110;
  let Inst{15-14} = 0b10;
  let Inst{13-7} = src{6-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 5;
  let EAHigh = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVUC_ea_ea_Q : BedrockForm<"MOVUC", 4, (outs), (ins mem_8:$src, mem_8:$dst),
    "movuc.q\t$src, $dst", ""> {
  bits<7> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111000110;
  let Inst{15-14} = 0b11;
  let Inst{13-7} = src{6-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 5;
  let EAHigh = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVUC_ea_reg_B : BedrockForm<"MOVUC", 4, (outs GPR64:$dst), (ins mem_1:$src),
    "movuc.b\t$src, $dst", ""> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001010;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b001;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVUC_ea_reg_W : BedrockForm<"MOVUC", 4, (outs GPR64:$dst), (ins mem_2:$src),
    "movuc.w\t$src, $dst", ""> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001010;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b001;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVUC_ea_reg_L : BedrockForm<"MOVUC", 4, (outs GPR64:$dst), (ins mem_4:$src),
    "movuc.l\t$src, $dst", ""> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001010;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b001;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVUC_ea_reg_Q : BedrockForm<"MOVUC", 4, (outs GPR64:$dst), (ins mem_8:$src),
    "movuc.q\t$src, $dst", ""> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001010;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b001;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVUC_reg_ea_B : BedrockForm<"MOVUC", 4, (outs), (ins GPR64:$src, mem_1:$dst),
    "movuc.b\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001110;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b001;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVUC_reg_ea_W : BedrockForm<"MOVUC", 4, (outs), (ins GPR64:$src, mem_2:$dst),
    "movuc.w\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001110;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b001;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVUC_reg_ea_L : BedrockForm<"MOVUC", 4, (outs), (ins GPR64:$src, mem_4:$dst),
    "movuc.l\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001110;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b001;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVUC_reg_ea_Q : BedrockForm<"MOVUC", 4, (outs), (ins GPR64:$src, mem_8:$dst),
    "movuc.q\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001110;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b001;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVUC_reg_reg_B : BedrockForm<"MOVUC", 3, (outs GPR64:$dst), (ins GPR64:$src),
    "movuc.b\t$src, $dst", ""> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10010;
  let Inst{12-11} = 0b00;
  let Inst{10-8} = 0b001;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MOVUC_reg_reg_W : BedrockForm<"MOVUC", 3, (outs GPR64:$dst), (ins GPR64:$src),
    "movuc.w\t$src, $dst", ""> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10010;
  let Inst{12-11} = 0b01;
  let Inst{10-8} = 0b001;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MOVUC_reg_reg_L : BedrockForm<"MOVUC", 3, (outs GPR64:$dst), (ins GPR64:$src),
    "movuc.l\t$src, $dst", ""> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10010;
  let Inst{12-11} = 0b10;
  let Inst{10-8} = 0b001;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MOVUC_reg_reg_Q : BedrockForm<"MOVUC", 3, (outs GPR64:$dst), (ins GPR64:$src),
    "movuc.q\t$src, $dst", ""> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10010;
  let Inst{12-11} = 0b11;
  let Inst{10-8} = 0b001;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MOVUU_ea_ea_B : BedrockForm<"MOVUU", 4, (outs), (ins mem_1:$src, mem_1:$dst),
    "movuu.b\t$src, $dst", ""> {
  bits<7> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111000111;
  let Inst{15-14} = 0b00;
  let Inst{13-7} = src{6-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 5;
  let EAHigh = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVUU_ea_ea_W : BedrockForm<"MOVUU", 4, (outs), (ins mem_2:$src, mem_2:$dst),
    "movuu.w\t$src, $dst", ""> {
  bits<7> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111000111;
  let Inst{15-14} = 0b01;
  let Inst{13-7} = src{6-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 5;
  let EAHigh = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVUU_ea_ea_L : BedrockForm<"MOVUU", 4, (outs), (ins mem_4:$src, mem_4:$dst),
    "movuu.l\t$src, $dst", ""> {
  bits<7> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111000111;
  let Inst{15-14} = 0b10;
  let Inst{13-7} = src{6-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 5;
  let EAHigh = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOVUU_ea_ea_Q : BedrockForm<"MOVUU", 4, (outs), (ins mem_8:$src, mem_8:$dst),
    "movuu.q\t$src, $dst", ""> {
  bits<7> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111000111;
  let Inst{15-14} = 0b11;
  let Inst{13-7} = src{6-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 5;
  let EAHigh = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_ea_ea_B : BedrockForm<"MOV", 4, (outs), (ins mem_1:$src, mem_1:$dst),
    "mov.b\t$src, $dst", ""> {
  bits<7> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111000100;
  let Inst{15-14} = 0b00;
  let Inst{13-7} = src{6-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 5;
  let EAHigh = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_ea_ea_W : BedrockForm<"MOV", 4, (outs), (ins mem_2:$src, mem_2:$dst),
    "mov.w\t$src, $dst", ""> {
  bits<7> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111000100;
  let Inst{15-14} = 0b01;
  let Inst{13-7} = src{6-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 5;
  let EAHigh = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_ea_ea_L : BedrockForm<"MOV", 4, (outs), (ins mem_4:$src, mem_4:$dst),
    "mov.l\t$src, $dst", ""> {
  bits<7> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111000100;
  let Inst{15-14} = 0b10;
  let Inst{13-7} = src{6-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 5;
  let EAHigh = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_ea_ea_Q : BedrockForm<"MOV", 4, (outs), (ins mem_8:$src, mem_8:$dst),
    "mov.q\t$src, $dst", ""> {
  bits<7> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111000100;
  let Inst{15-14} = 0b11;
  let Inst{13-7} = src{6-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 5;
  let EAHigh = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_ea_reg_B : BedrockForm<"MOV", 3, (outs GPR64:$dst), (ins mem_1:$src),
    "mov.b\t$src, $dst", ""> {
  bits<7> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b01000;
  let Inst{12-11} = 0b00;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_ea_reg_W : BedrockForm<"MOV", 3, (outs GPR64:$dst), (ins mem_2:$src),
    "mov.w\t$src, $dst", ""> {
  bits<7> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b01000;
  let Inst{12-11} = 0b01;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_ea_reg_L : BedrockForm<"MOV", 3, (outs GPR64:$dst), (ins mem_4:$src),
    "mov.l\t$src, $dst", ""> {
  bits<7> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b01000;
  let Inst{12-11} = 0b10;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_ea_reg_Q : BedrockForm<"MOV", 3, (outs GPR64:$dst), (ins mem_8:$src),
    "mov.q\t$src, $dst", ""> {
  bits<7> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b01000;
  let Inst{12-11} = 0b11;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_from_sp : BedrockForm<"MOV", 1, (outs GPR64:$dst), (ins),
    "mov.q\tsp, $dst", ""> {
  bits<4> dst;
  let Inst{7-4} = 0b0110;
  let Inst{3-0} = dst{3-0};
  let Uses = [SP];
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_imm_ea_B_I8 : BedrockForm<"MOV", 5, (outs), (ins imm_i8_w8:$src, mem_1:$dst),
    "mov.b\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000100001;
  let Inst{10-9} = 0b00;
  let Inst{8-7} = 0b00;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_imm_ea_B_I16 : BedrockForm<"MOV", 5, (outs), (ins imm_i16_w8:$src, mem_1:$dst),
    "mov.b\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000100001;
  let Inst{10-9} = 0b00;
  let Inst{8-7} = 0b01;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_imm_ea_B_I32 : BedrockForm<"MOV", 5, (outs), (ins imm_i32_w8:$src, mem_1:$dst),
    "mov.b\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000100001;
  let Inst{10-9} = 0b00;
  let Inst{8-7} = 0b10;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_imm_ea_B_I64 : BedrockForm<"MOV", 5, (outs), (ins imm_i64_w8:$src, mem_1:$dst),
    "mov.b\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000100001;
  let Inst{10-9} = 0b00;
  let Inst{8-7} = 0b11;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 8;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_imm_ea_W_I8 : BedrockForm<"MOV", 5, (outs), (ins imm_i8_w16:$src, mem_2:$dst),
    "mov.w\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000100001;
  let Inst{10-9} = 0b01;
  let Inst{8-7} = 0b00;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_imm_ea_W_I16 : BedrockForm<"MOV", 5, (outs), (ins imm_i16_w16:$src, mem_2:$dst),
    "mov.w\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000100001;
  let Inst{10-9} = 0b01;
  let Inst{8-7} = 0b01;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_imm_ea_W_I32 : BedrockForm<"MOV", 5, (outs), (ins imm_i32_w16:$src, mem_2:$dst),
    "mov.w\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000100001;
  let Inst{10-9} = 0b01;
  let Inst{8-7} = 0b10;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_imm_ea_W_I64 : BedrockForm<"MOV", 5, (outs), (ins imm_i64_w16:$src, mem_2:$dst),
    "mov.w\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000100001;
  let Inst{10-9} = 0b01;
  let Inst{8-7} = 0b11;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 8;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_imm_ea_L_I8 : BedrockForm<"MOV", 5, (outs), (ins imm_i8_w32:$src, mem_4:$dst),
    "mov.l\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000100001;
  let Inst{10-9} = 0b10;
  let Inst{8-7} = 0b00;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_imm_ea_L_I16 : BedrockForm<"MOV", 5, (outs), (ins imm_i16_w32:$src, mem_4:$dst),
    "mov.l\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000100001;
  let Inst{10-9} = 0b10;
  let Inst{8-7} = 0b01;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_imm_ea_L_I32 : BedrockForm<"MOV", 5, (outs), (ins imm_i32_w32:$src, mem_4:$dst),
    "mov.l\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000100001;
  let Inst{10-9} = 0b10;
  let Inst{8-7} = 0b10;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_imm_ea_L_I64 : BedrockForm<"MOV", 5, (outs), (ins imm_i64_w32:$src, mem_4:$dst),
    "mov.l\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000100001;
  let Inst{10-9} = 0b10;
  let Inst{8-7} = 0b11;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 8;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_imm_ea_Q_I8 : BedrockForm<"MOV", 5, (outs), (ins imm_i8_w64:$src, mem_8:$dst),
    "mov.q\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000100001;
  let Inst{10-9} = 0b11;
  let Inst{8-7} = 0b00;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_imm_ea_Q_I16 : BedrockForm<"MOV", 5, (outs), (ins imm_i16_w64:$src, mem_8:$dst),
    "mov.q\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000100001;
  let Inst{10-9} = 0b11;
  let Inst{8-7} = 0b01;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_imm_ea_Q_I32 : BedrockForm<"MOV", 5, (outs), (ins imm_i32_w64:$src, mem_8:$dst),
    "mov.q\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000100001;
  let Inst{10-9} = 0b11;
  let Inst{8-7} = 0b10;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_imm_ea_Q_I64 : BedrockForm<"MOV", 5, (outs), (ins imm_i64_w64:$src, mem_8:$dst),
    "mov.q\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-11} = 0b11111101000000000100001;
  let Inst{10-9} = 0b11;
  let Inst{8-7} = 0b11;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 8;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_imm_reg_B_I8 : BedrockForm<"MOV", 5, (outs GPR64:$dst), (ins imm_i8_w8:$src),
    "mov.b\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111100;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_imm_reg_B_I16 : BedrockForm<"MOV", 5, (outs GPR64:$dst), (ins imm_i16_w8:$src),
    "mov.b\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111100;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_imm_reg_B_I32 : BedrockForm<"MOV", 5, (outs GPR64:$dst), (ins imm_i32_w8:$src),
    "mov.b\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111100;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_imm_reg_B_I64 : BedrockForm<"MOV", 5, (outs GPR64:$dst), (ins imm_i64_w8:$src),
    "mov.b\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111100;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_imm_reg_W_I8 : BedrockForm<"MOV", 5, (outs GPR64:$dst), (ins imm_i8_w16:$src),
    "mov.w\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111100;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_imm_reg_W_I16 : BedrockForm<"MOV", 5, (outs GPR64:$dst), (ins imm_i16_w16:$src),
    "mov.w\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111100;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_imm_reg_W_I32 : BedrockForm<"MOV", 5, (outs GPR64:$dst), (ins imm_i32_w16:$src),
    "mov.w\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111100;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_imm_reg_W_I64 : BedrockForm<"MOV", 5, (outs GPR64:$dst), (ins imm_i64_w16:$src),
    "mov.w\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111100;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_imm_reg_L_I8 : BedrockForm<"MOV", 5, (outs GPR64:$dst), (ins imm_i8_w32:$src),
    "mov.l\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111100;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_imm_reg_L_I16 : BedrockForm<"MOV", 5, (outs GPR64:$dst), (ins imm_i16_w32:$src),
    "mov.l\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111100;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_imm_reg_L_I32 : BedrockForm<"MOV", 5, (outs GPR64:$dst), (ins imm_i32_w32:$src),
    "mov.l\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111100;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_imm_reg_L_I64 : BedrockForm<"MOV", 5, (outs GPR64:$dst), (ins imm_i64_w32:$src),
    "mov.l\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111100;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_imm_reg_Q_I8 : BedrockForm<"MOV", 5, (outs GPR64:$dst), (ins imm_i8_w64:$src),
    "mov.q\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111100;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_imm_reg_Q_I16 : BedrockForm<"MOV", 5, (outs GPR64:$dst), (ins imm_i16_w64:$src),
    "mov.q\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111100;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_imm_reg_Q_I32 : BedrockForm<"MOV", 5, (outs GPR64:$dst), (ins imm_i32_w64:$src),
    "mov.q\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111100;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_imm_reg_Q_I64 : BedrockForm<"MOV", 5, (outs GPR64:$dst), (ins imm_i64_w64:$src),
    "mov.q\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111100;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_reg_ea_B : BedrockForm<"MOV", 3, (outs), (ins GPR64:$src, mem_1:$dst),
    "mov.b\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b00000;
  let Inst{12-11} = 0b00;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_reg_ea_W : BedrockForm<"MOV", 3, (outs), (ins GPR64:$src, mem_2:$dst),
    "mov.w\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b00000;
  let Inst{12-11} = 0b01;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_reg_ea_L : BedrockForm<"MOV", 3, (outs), (ins GPR64:$src, mem_4:$dst),
    "mov.l\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b00000;
  let Inst{12-11} = 0b10;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_reg_ea_Q : BedrockForm<"MOV", 3, (outs), (ins GPR64:$src, mem_8:$dst),
    "mov.q\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b00000;
  let Inst{12-11} = 0b11;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_reg_reg_L : BedrockForm<"MOV", 2, (outs GPR64:$dst), (ins GPR64:$src),
    "mov.l\t$src, $dst", ""> {
  bits<4> src;
  bits<4> dst;
  let Inst{15-9} = 0b1000000;
  let Inst{8} = 0b0;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_reg_reg_Q : BedrockForm<"MOV", 2, (outs GPR64:$dst), (ins GPR64:$src),
    "mov.q\t$src, $dst", ""> {
  bits<4> src;
  bits<4> dst;
  let Inst{15-9} = 0b1000000;
  let Inst{8} = 0b1;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_reg_reg_bw_B : BedrockForm<"MOV", 2, (outs GPR64:$dst), (ins GPR64:$src),
    "mov.b\t$src, $dst", ""> {
  bits<4> src;
  bits<4> dst;
  let Inst{15-9} = 0b1010011;
  let Inst{8} = 0b0;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_reg_reg_bw_W : BedrockForm<"MOV", 2, (outs GPR64:$dst), (ins GPR64:$src),
    "mov.w\t$src, $dst", ""> {
  bits<4> src;
  bits<4> dst;
  let Inst{15-9} = 0b1010011;
  let Inst{8} = 0b1;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MOV_to_sp : BedrockForm<"MOV", 1, (outs), (ins GPR64:$src),
    "mov.q\t$src, sp", ""> {
  bits<4> src;
  let Inst{7-4} = 0b0101;
  let Inst{3-0} = src{3-0};
  let Defs = [SP];
  let RepeatBody = RepeatBody_REPcc;
}

def MOVcc_ea_reg_B : BedrockForm<"MOVcc", 5, (outs GPR64:$dst), (ins cc_ffff:$cc, mem_1:$src, GPR64:$dst_in),
    "mov${cc}.b\t$src, $dst", "$dst = $dst_in"> {
  bits<4> cc;
  bits<7> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010001;
  let Inst{19-18} = 0b00;
  let Inst{17-15} = 0b010;
  let Inst{14-11} = cc{3-0};
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 2;
  let Uses = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REP;
}

def MOVcc_ea_reg_W : BedrockForm<"MOVcc", 5, (outs GPR64:$dst), (ins cc_ffff:$cc, mem_2:$src, GPR64:$dst_in),
    "mov${cc}.w\t$src, $dst", "$dst = $dst_in"> {
  bits<4> cc;
  bits<7> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010001;
  let Inst{19-18} = 0b01;
  let Inst{17-15} = 0b010;
  let Inst{14-11} = cc{3-0};
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 2;
  let Uses = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REP;
}

def MOVcc_ea_reg_L : BedrockForm<"MOVcc", 5, (outs GPR64:$dst), (ins cc_ffff:$cc, mem_4:$src, GPR64:$dst_in),
    "mov${cc}.l\t$src, $dst", "$dst = $dst_in"> {
  bits<4> cc;
  bits<7> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010001;
  let Inst{19-18} = 0b10;
  let Inst{17-15} = 0b010;
  let Inst{14-11} = cc{3-0};
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 2;
  let Uses = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REP;
}

def MOVcc_ea_reg_Q : BedrockForm<"MOVcc", 5, (outs GPR64:$dst), (ins cc_ffff:$cc, mem_8:$src, GPR64:$dst_in),
    "mov${cc}.q\t$src, $dst", "$dst = $dst_in"> {
  bits<4> cc;
  bits<7> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010001;
  let Inst{19-18} = 0b11;
  let Inst{17-15} = 0b010;
  let Inst{14-11} = cc{3-0};
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 2;
  let Uses = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REP;
}

def MOVcc_imm_reg_B_I8 : BedrockForm<"MOVcc", 5, (outs GPR64:$dst), (ins cc_ffff:$cc, imm_i8_w8:$src, GPR64:$dst_in),
    "mov${cc}.b\t$src, $dst", "$dst = $dst_in"> {
  bits<4> cc;
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001110;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = cc{3-0};
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REP;
}

def MOVcc_imm_reg_B_I16 : BedrockForm<"MOVcc", 5, (outs GPR64:$dst), (ins cc_ffff:$cc, imm_i16_w8:$src, GPR64:$dst_in),
    "mov${cc}.b\t$src, $dst", "$dst = $dst_in"> {
  bits<4> cc;
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001110;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = cc{3-0};
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REP;
}

def MOVcc_imm_reg_B_I32 : BedrockForm<"MOVcc", 5, (outs GPR64:$dst), (ins cc_ffff:$cc, imm_i32_w8:$src, GPR64:$dst_in),
    "mov${cc}.b\t$src, $dst", "$dst = $dst_in"> {
  bits<4> cc;
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001110;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = cc{3-0};
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REP;
}

def MOVcc_imm_reg_B_I64 : BedrockForm<"MOVcc", 5, (outs GPR64:$dst), (ins cc_ffff:$cc, imm_i64_w8:$src, GPR64:$dst_in),
    "mov${cc}.b\t$src, $dst", "$dst = $dst_in"> {
  bits<4> cc;
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001110;
  let Inst{11-10} = 0b00;
  let Inst{9-6} = cc{3-0};
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REP;
}

def MOVcc_imm_reg_W_I8 : BedrockForm<"MOVcc", 5, (outs GPR64:$dst), (ins cc_ffff:$cc, imm_i8_w16:$src, GPR64:$dst_in),
    "mov${cc}.w\t$src, $dst", "$dst = $dst_in"> {
  bits<4> cc;
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001110;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = cc{3-0};
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REP;
}

def MOVcc_imm_reg_W_I16 : BedrockForm<"MOVcc", 5, (outs GPR64:$dst), (ins cc_ffff:$cc, imm_i16_w16:$src, GPR64:$dst_in),
    "mov${cc}.w\t$src, $dst", "$dst = $dst_in"> {
  bits<4> cc;
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001110;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = cc{3-0};
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REP;
}

def MOVcc_imm_reg_W_I32 : BedrockForm<"MOVcc", 5, (outs GPR64:$dst), (ins cc_ffff:$cc, imm_i32_w16:$src, GPR64:$dst_in),
    "mov${cc}.w\t$src, $dst", "$dst = $dst_in"> {
  bits<4> cc;
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001110;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = cc{3-0};
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REP;
}

def MOVcc_imm_reg_W_I64 : BedrockForm<"MOVcc", 5, (outs GPR64:$dst), (ins cc_ffff:$cc, imm_i64_w16:$src, GPR64:$dst_in),
    "mov${cc}.w\t$src, $dst", "$dst = $dst_in"> {
  bits<4> cc;
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001110;
  let Inst{11-10} = 0b01;
  let Inst{9-6} = cc{3-0};
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REP;
}

def MOVcc_imm_reg_L_I8 : BedrockForm<"MOVcc", 5, (outs GPR64:$dst), (ins cc_ffff:$cc, imm_i8_w32:$src, GPR64:$dst_in),
    "mov${cc}.l\t$src, $dst", "$dst = $dst_in"> {
  bits<4> cc;
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001110;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = cc{3-0};
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REP;
}

def MOVcc_imm_reg_L_I16 : BedrockForm<"MOVcc", 5, (outs GPR64:$dst), (ins cc_ffff:$cc, imm_i16_w32:$src, GPR64:$dst_in),
    "mov${cc}.l\t$src, $dst", "$dst = $dst_in"> {
  bits<4> cc;
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001110;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = cc{3-0};
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REP;
}

def MOVcc_imm_reg_L_I32 : BedrockForm<"MOVcc", 5, (outs GPR64:$dst), (ins cc_ffff:$cc, imm_i32_w32:$src, GPR64:$dst_in),
    "mov${cc}.l\t$src, $dst", "$dst = $dst_in"> {
  bits<4> cc;
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001110;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = cc{3-0};
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REP;
}

def MOVcc_imm_reg_L_I64 : BedrockForm<"MOVcc", 5, (outs GPR64:$dst), (ins cc_ffff:$cc, imm_i64_w32:$src, GPR64:$dst_in),
    "mov${cc}.l\t$src, $dst", "$dst = $dst_in"> {
  bits<4> cc;
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001110;
  let Inst{11-10} = 0b10;
  let Inst{9-6} = cc{3-0};
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REP;
}

def MOVcc_imm_reg_Q_I8 : BedrockForm<"MOVcc", 5, (outs GPR64:$dst), (ins cc_ffff:$cc, imm_i8_w64:$src, GPR64:$dst_in),
    "mov${cc}.q\t$src, $dst", "$dst = $dst_in"> {
  bits<4> cc;
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001110;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = cc{3-0};
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 2;
  let Payload0Bytes = 1;
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REP;
}

def MOVcc_imm_reg_Q_I16 : BedrockForm<"MOVcc", 5, (outs GPR64:$dst), (ins cc_ffff:$cc, imm_i16_w64:$src, GPR64:$dst_in),
    "mov${cc}.q\t$src, $dst", "$dst = $dst_in"> {
  bits<4> cc;
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001110;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = cc{3-0};
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 2;
  let Payload0Bytes = 2;
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REP;
}

def MOVcc_imm_reg_Q_I32 : BedrockForm<"MOVcc", 5, (outs GPR64:$dst), (ins cc_ffff:$cc, imm_i32_w64:$src, GPR64:$dst_in),
    "mov${cc}.q\t$src, $dst", "$dst = $dst_in"> {
  bits<4> cc;
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001110;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = cc{3-0};
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 2;
  let Payload0Bytes = 4;
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REP;
}

def MOVcc_imm_reg_Q_I64 : BedrockForm<"MOVcc", 5, (outs GPR64:$dst), (ins cc_ffff:$cc, imm_i64_w64:$src, GPR64:$dst_in),
    "mov${cc}.q\t$src, $dst", "$dst = $dst_in"> {
  bits<4> cc;
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-12} = 0b1111110100000000001110;
  let Inst{11-10} = 0b11;
  let Inst{9-6} = cc{3-0};
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 2;
  let Payload0Bytes = 8;
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REP;
}

def MOVcc_reg_ea_B : BedrockForm<"MOVcc", 5, (outs), (ins cc_ffff:$cc, GPR64:$src, mem_1:$dst),
    "mov${cc}.b\t$src, $dst", ""> {
  bits<4> cc;
  bits<4> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010001;
  let Inst{19-18} = 0b00;
  let Inst{17-15} = 0b011;
  let Inst{14-11} = cc{3-0};
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 2;
  let Uses = [FLAGS];
  let mayStore = 1;
  let RepeatBody = RepeatBody_REP;
}

def MOVcc_reg_ea_W : BedrockForm<"MOVcc", 5, (outs), (ins cc_ffff:$cc, GPR64:$src, mem_2:$dst),
    "mov${cc}.w\t$src, $dst", ""> {
  bits<4> cc;
  bits<4> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010001;
  let Inst{19-18} = 0b01;
  let Inst{17-15} = 0b011;
  let Inst{14-11} = cc{3-0};
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 2;
  let Uses = [FLAGS];
  let mayStore = 1;
  let RepeatBody = RepeatBody_REP;
}

def MOVcc_reg_ea_L : BedrockForm<"MOVcc", 5, (outs), (ins cc_ffff:$cc, GPR64:$src, mem_4:$dst),
    "mov${cc}.l\t$src, $dst", ""> {
  bits<4> cc;
  bits<4> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010001;
  let Inst{19-18} = 0b10;
  let Inst{17-15} = 0b011;
  let Inst{14-11} = cc{3-0};
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 2;
  let Uses = [FLAGS];
  let mayStore = 1;
  let RepeatBody = RepeatBody_REP;
}

def MOVcc_reg_ea_Q : BedrockForm<"MOVcc", 5, (outs), (ins cc_ffff:$cc, GPR64:$src, mem_8:$dst),
    "mov${cc}.q\t$src, $dst", ""> {
  bits<4> cc;
  bits<4> src;
  bits<7> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100010001;
  let Inst{19-18} = 0b11;
  let Inst{17-15} = 0b011;
  let Inst{14-11} = cc{3-0};
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 2;
  let Uses = [FLAGS];
  let mayStore = 1;
  let RepeatBody = RepeatBody_REP;
}

def MOVcc_reg_reg_B : BedrockForm<"MOVcc", 4, (outs GPR64:$dst), (ins cc_ffff:$cc, GPR64:$src, GPR64:$dst_in),
    "mov${cc}.b\t$src, $dst", "$dst = $dst_in"> {
  bits<4> cc;
  bits<4> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-14} = 0b111101000101;
  let Inst{13-12} = 0b00;
  let Inst{11-8} = cc{3-0};
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REP;
}

def MOVcc_reg_reg_W : BedrockForm<"MOVcc", 4, (outs GPR64:$dst), (ins cc_ffff:$cc, GPR64:$src, GPR64:$dst_in),
    "mov${cc}.w\t$src, $dst", "$dst = $dst_in"> {
  bits<4> cc;
  bits<4> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-14} = 0b111101000101;
  let Inst{13-12} = 0b01;
  let Inst{11-8} = cc{3-0};
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REP;
}

def MOVcc_reg_reg_L : BedrockForm<"MOVcc", 4, (outs GPR64:$dst), (ins cc_ffff:$cc, GPR64:$src, GPR64:$dst_in),
    "mov${cc}.l\t$src, $dst", "$dst = $dst_in"> {
  bits<4> cc;
  bits<4> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-14} = 0b111101000101;
  let Inst{13-12} = 0b10;
  let Inst{11-8} = cc{3-0};
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REP;
}

def MOVcc_reg_reg_Q : BedrockForm<"MOVcc", 4, (outs GPR64:$dst), (ins cc_ffff:$cc, GPR64:$src, GPR64:$dst_in),
    "mov${cc}.q\t$src, $dst", "$dst = $dst_in"> {
  bits<4> cc;
  bits<4> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-14} = 0b111101000101;
  let Inst{13-12} = 0b11;
  let Inst{11-8} = cc{3-0};
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REP;
}

def MSUB_regs_B : BedrockForm<"MSUB", 5, (outs GPR64:$dst), (ins GPR64:$lhs, GPR64:$rhs, GPR64:$dst_in),
    "msub.b\t$lhs, $rhs, $dst", "$dst = $dst_in"> {
  bits<4> lhs;
  bits<4> rhs;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-16} = 0b111111000101010101;
  let Inst{15-14} = 0b00;
  let Inst{13-12} = 0b00;
  let Inst{11-8} = lhs{3-0};
  let Inst{7-4} = rhs{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MSUB_regs_W : BedrockForm<"MSUB", 5, (outs GPR64:$dst), (ins GPR64:$lhs, GPR64:$rhs, GPR64:$dst_in),
    "msub.w\t$lhs, $rhs, $dst", "$dst = $dst_in"> {
  bits<4> lhs;
  bits<4> rhs;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-16} = 0b111111000101010101;
  let Inst{15-14} = 0b01;
  let Inst{13-12} = 0b00;
  let Inst{11-8} = lhs{3-0};
  let Inst{7-4} = rhs{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MSUB_regs_L : BedrockForm<"MSUB", 5, (outs GPR64:$dst), (ins GPR64:$lhs, GPR64:$rhs, GPR64:$dst_in),
    "msub.l\t$lhs, $rhs, $dst", "$dst = $dst_in"> {
  bits<4> lhs;
  bits<4> rhs;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-16} = 0b111111000101010101;
  let Inst{15-14} = 0b10;
  let Inst{13-12} = 0b00;
  let Inst{11-8} = lhs{3-0};
  let Inst{7-4} = rhs{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MSUB_regs_Q : BedrockForm<"MSUB", 5, (outs GPR64:$dst), (ins GPR64:$lhs, GPR64:$rhs, GPR64:$dst_in),
    "msub.q\t$lhs, $rhs, $dst", "$dst = $dst_in"> {
  bits<4> lhs;
  bits<4> rhs;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-16} = 0b111111000101010101;
  let Inst{15-14} = 0b11;
  let Inst{13-12} = 0b00;
  let Inst{11-8} = lhs{3-0};
  let Inst{7-4} = rhs{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MULHSU_reg_reg : BedrockForm<"MULHSU", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "mulhsu.q\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-8} = 0b1100011100;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MULHS_reg_reg : BedrockForm<"MULHS", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "mulhs.q\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-8} = 0b1100011011;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MULHU_reg_reg : BedrockForm<"MULHU", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "mulhu.q\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-8} = 0b1100011101;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MUL_ea_reg_B : BedrockForm<"MUL", 4, (outs GPR64:$dst), (ins mem_1:$src, GPR64:$dst_in),
    "mul.b\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001011;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b101;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MUL_ea_reg_W : BedrockForm<"MUL", 4, (outs GPR64:$dst), (ins mem_2:$src, GPR64:$dst_in),
    "mul.w\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001011;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b101;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MUL_ea_reg_L : BedrockForm<"MUL", 4, (outs GPR64:$dst), (ins mem_4:$src, GPR64:$dst_in),
    "mul.l\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001011;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b101;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MUL_ea_reg_Q : BedrockForm<"MUL", 4, (outs GPR64:$dst), (ins mem_8:$src, GPR64:$dst_in),
    "mul.q\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001011;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b101;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MUL_imm_reg_B_I8 : BedrockForm<"MUL", 5, (outs GPR64:$dst), (ins imm_i8_w8:$src, GPR64:$dst_in),
    "mul.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111101;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MUL_imm_reg_B_I16 : BedrockForm<"MUL", 5, (outs GPR64:$dst), (ins imm_i16_w8:$src, GPR64:$dst_in),
    "mul.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111101;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def MUL_imm_reg_B_I32 : BedrockForm<"MUL", 5, (outs GPR64:$dst), (ins imm_i32_w8:$src, GPR64:$dst_in),
    "mul.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111101;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def MUL_imm_reg_B_I64 : BedrockForm<"MUL", 5, (outs GPR64:$dst), (ins imm_i64_w8:$src, GPR64:$dst_in),
    "mul.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111101;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def MUL_imm_reg_W_I8 : BedrockForm<"MUL", 5, (outs GPR64:$dst), (ins imm_i8_w16:$src, GPR64:$dst_in),
    "mul.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111101;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MUL_imm_reg_W_I16 : BedrockForm<"MUL", 5, (outs GPR64:$dst), (ins imm_i16_w16:$src, GPR64:$dst_in),
    "mul.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111101;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def MUL_imm_reg_W_I32 : BedrockForm<"MUL", 5, (outs GPR64:$dst), (ins imm_i32_w16:$src, GPR64:$dst_in),
    "mul.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111101;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def MUL_imm_reg_W_I64 : BedrockForm<"MUL", 5, (outs GPR64:$dst), (ins imm_i64_w16:$src, GPR64:$dst_in),
    "mul.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111101;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def MUL_imm_reg_L_I8 : BedrockForm<"MUL", 5, (outs GPR64:$dst), (ins imm_i8_w32:$src, GPR64:$dst_in),
    "mul.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111101;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MUL_imm_reg_L_I16 : BedrockForm<"MUL", 5, (outs GPR64:$dst), (ins imm_i16_w32:$src, GPR64:$dst_in),
    "mul.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111101;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def MUL_imm_reg_L_I32 : BedrockForm<"MUL", 5, (outs GPR64:$dst), (ins imm_i32_w32:$src, GPR64:$dst_in),
    "mul.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111101;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def MUL_imm_reg_L_I64 : BedrockForm<"MUL", 5, (outs GPR64:$dst), (ins imm_i64_w32:$src, GPR64:$dst_in),
    "mul.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111101;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def MUL_imm_reg_Q_I8 : BedrockForm<"MUL", 5, (outs GPR64:$dst), (ins imm_i8_w64:$src, GPR64:$dst_in),
    "mul.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111101;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def MUL_imm_reg_Q_I16 : BedrockForm<"MUL", 5, (outs GPR64:$dst), (ins imm_i16_w64:$src, GPR64:$dst_in),
    "mul.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111101;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def MUL_imm_reg_Q_I32 : BedrockForm<"MUL", 5, (outs GPR64:$dst), (ins imm_i32_w64:$src, GPR64:$dst_in),
    "mul.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111101;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def MUL_imm_reg_Q_I64 : BedrockForm<"MUL", 5, (outs GPR64:$dst), (ins imm_i64_w64:$src, GPR64:$dst_in),
    "mul.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111101;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def MUL_reg_reg_B : BedrockForm<"MUL", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "mul.b\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10011;
  let Inst{12-11} = 0b00;
  let Inst{10-8} = 0b101;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MUL_reg_reg_W : BedrockForm<"MUL", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "mul.w\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10011;
  let Inst{12-11} = 0b01;
  let Inst{10-8} = 0b101;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MUL_reg_reg_L : BedrockForm<"MUL", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "mul.l\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10011;
  let Inst{12-11} = 0b10;
  let Inst{10-8} = 0b101;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def MUL_reg_reg_Q : BedrockForm<"MUL", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "mul.q\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10011;
  let Inst{12-11} = 0b11;
  let Inst{10-8} = 0b101;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def NEG_ea_B : BedrockForm<"NEG", 3, (outs), (ins mem_1:$dst),
    "neg.b\t$dst", ""> {
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b00;
  let Inst{10-7} = 0b1011;
  let Inst{6-0} = dst{6-0};
  let EALow = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def NEG_ea_W : BedrockForm<"NEG", 3, (outs), (ins mem_2:$dst),
    "neg.w\t$dst", ""> {
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b01;
  let Inst{10-7} = 0b1011;
  let Inst{6-0} = dst{6-0};
  let EALow = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def NEG_ea_L : BedrockForm<"NEG", 3, (outs), (ins mem_4:$dst),
    "neg.l\t$dst", ""> {
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b10;
  let Inst{10-7} = 0b1011;
  let Inst{6-0} = dst{6-0};
  let EALow = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def NEG_ea_Q : BedrockForm<"NEG", 3, (outs), (ins mem_8:$dst),
    "neg.q\t$dst", ""> {
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b11;
  let Inst{10-7} = 0b1011;
  let Inst{6-0} = dst{6-0};
  let EALow = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def NEG_reg_L : BedrockForm<"NEG", 2, (outs GPR64:$dst), (ins GPR64:$dst_in),
    "neg.l\t$dst", "$dst = $dst_in"> {
  bits<4> dst;
  let Inst{15-9} = 0b1010100;
  let Inst{8} = 0b0;
  let Inst{7-4} = 0b0010;
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def NEG_reg_Q : BedrockForm<"NEG", 2, (outs GPR64:$dst), (ins GPR64:$dst_in),
    "neg.q\t$dst", "$dst = $dst_in"> {
  bits<4> dst;
  let Inst{15-9} = 0b1010100;
  let Inst{8} = 0b1;
  let Inst{7-4} = 0b0010;
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def NOP_none : BedrockForm<"NOP", 1, (outs), (ins),
    "nop", ""> {
  let Inst{7-0} = 0b00000001;
}

def NOT_ea_B : BedrockForm<"NOT", 3, (outs), (ins mem_1:$dst),
    "not.b\t$dst", ""> {
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b00;
  let Inst{10-7} = 0b1100;
  let Inst{6-0} = dst{6-0};
  let EALow = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def NOT_ea_W : BedrockForm<"NOT", 3, (outs), (ins mem_2:$dst),
    "not.w\t$dst", ""> {
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b01;
  let Inst{10-7} = 0b1100;
  let Inst{6-0} = dst{6-0};
  let EALow = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def NOT_ea_L : BedrockForm<"NOT", 3, (outs), (ins mem_4:$dst),
    "not.l\t$dst", ""> {
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b10;
  let Inst{10-7} = 0b1100;
  let Inst{6-0} = dst{6-0};
  let EALow = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def NOT_ea_Q : BedrockForm<"NOT", 3, (outs), (ins mem_8:$dst),
    "not.q\t$dst", ""> {
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b11;
  let Inst{10-7} = 0b1100;
  let Inst{6-0} = dst{6-0};
  let EALow = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def NOT_reg_L : BedrockForm<"NOT", 2, (outs GPR64:$dst), (ins GPR64:$dst_in),
    "not.l\t$dst", "$dst = $dst_in"> {
  bits<4> dst;
  let Inst{15-9} = 0b1010100;
  let Inst{8} = 0b0;
  let Inst{7-4} = 0b0101;
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def NOT_reg_Q : BedrockForm<"NOT", 2, (outs GPR64:$dst), (ins GPR64:$dst_in),
    "not.q\t$dst", "$dst = $dst_in"> {
  bits<4> dst;
  let Inst{15-9} = 0b1010100;
  let Inst{8} = 0b1;
  let Inst{7-4} = 0b0101;
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def OR_ea_reg_B : BedrockForm<"OR", 3, (outs GPR64:$dst), (ins mem_1:$src, GPR64:$dst_in),
    "or.b\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b01101;
  let Inst{12-11} = 0b00;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def OR_ea_reg_W : BedrockForm<"OR", 3, (outs GPR64:$dst), (ins mem_2:$src, GPR64:$dst_in),
    "or.w\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b01101;
  let Inst{12-11} = 0b01;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def OR_ea_reg_L : BedrockForm<"OR", 3, (outs GPR64:$dst), (ins mem_4:$src, GPR64:$dst_in),
    "or.l\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b01101;
  let Inst{12-11} = 0b10;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def OR_ea_reg_Q : BedrockForm<"OR", 3, (outs GPR64:$dst), (ins mem_8:$src, GPR64:$dst_in),
    "or.q\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b01101;
  let Inst{12-11} = 0b11;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def OR_imm16_ea_W : BedrockForm<"OR", 3, (outs), (ins imm_i16_w16:$src, mem_2:$dst),
    "or.w\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b01;
  let Inst{10-7} = 0b1110;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def OR_imm16_ea_L : BedrockForm<"OR", 3, (outs), (ins imm_i16_w32:$src, mem_4:$dst),
    "or.l\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b10;
  let Inst{10-7} = 0b1110;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def OR_imm16_ea_Q : BedrockForm<"OR", 3, (outs), (ins imm_i16_w64:$src, mem_8:$dst),
    "or.q\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b11;
  let Inst{10-7} = 0b1110;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def OR_imm32_ea_L : BedrockForm<"OR", 3, (outs), (ins imm_i32_w32:$src, mem_4:$dst),
    "or.l\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-12} = 0b111001;
  let Inst{11} = 0b0;
  let Inst{10-7} = 0b1111;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def OR_imm32_ea_Q : BedrockForm<"OR", 3, (outs), (ins imm_i32_w64:$src, mem_8:$dst),
    "or.q\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-12} = 0b111001;
  let Inst{11} = 0b1;
  let Inst{10-7} = 0b1111;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def OR_imm64_ea : BedrockForm<"OR", 3, (outs), (ins imm_i64_w64:$src, mem_8:$dst),
    "or.q\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-7} = 0b11101000111;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 8;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def OR_imm8_ea_B : BedrockForm<"OR", 3, (outs), (ins imm_i8_w8:$src, mem_1:$dst),
    "or.b\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b00;
  let Inst{10-7} = 0b1101;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def OR_imm8_ea_W : BedrockForm<"OR", 3, (outs), (ins imm_i8_w16:$src, mem_2:$dst),
    "or.w\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b01;
  let Inst{10-7} = 0b1101;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def OR_imm8_ea_L : BedrockForm<"OR", 3, (outs), (ins imm_i8_w32:$src, mem_4:$dst),
    "or.l\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b10;
  let Inst{10-7} = 0b1101;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def OR_imm8_ea_Q : BedrockForm<"OR", 3, (outs), (ins imm_i8_w64:$src, mem_8:$dst),
    "or.q\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11100;
  let Inst{12-11} = 0b11;
  let Inst{10-7} = 0b1101;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def OR_imm_reg_B_I8 : BedrockForm<"OR", 5, (outs GPR64:$dst), (ins imm_i8_w8:$src, GPR64:$dst_in),
    "or.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111110;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def OR_imm_reg_B_I16 : BedrockForm<"OR", 5, (outs GPR64:$dst), (ins imm_i16_w8:$src, GPR64:$dst_in),
    "or.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111110;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def OR_imm_reg_B_I32 : BedrockForm<"OR", 5, (outs GPR64:$dst), (ins imm_i32_w8:$src, GPR64:$dst_in),
    "or.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111110;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def OR_imm_reg_B_I64 : BedrockForm<"OR", 5, (outs GPR64:$dst), (ins imm_i64_w8:$src, GPR64:$dst_in),
    "or.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111110;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def OR_imm_reg_W_I8 : BedrockForm<"OR", 5, (outs GPR64:$dst), (ins imm_i8_w16:$src, GPR64:$dst_in),
    "or.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111110;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def OR_imm_reg_W_I16 : BedrockForm<"OR", 5, (outs GPR64:$dst), (ins imm_i16_w16:$src, GPR64:$dst_in),
    "or.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111110;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def OR_imm_reg_W_I32 : BedrockForm<"OR", 5, (outs GPR64:$dst), (ins imm_i32_w16:$src, GPR64:$dst_in),
    "or.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111110;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def OR_imm_reg_W_I64 : BedrockForm<"OR", 5, (outs GPR64:$dst), (ins imm_i64_w16:$src, GPR64:$dst_in),
    "or.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111110;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def OR_imm_reg_L_I8 : BedrockForm<"OR", 5, (outs GPR64:$dst), (ins imm_i8_w32:$src, GPR64:$dst_in),
    "or.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111110;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def OR_imm_reg_L_I16 : BedrockForm<"OR", 5, (outs GPR64:$dst), (ins imm_i16_w32:$src, GPR64:$dst_in),
    "or.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111110;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def OR_imm_reg_L_I32 : BedrockForm<"OR", 5, (outs GPR64:$dst), (ins imm_i32_w32:$src, GPR64:$dst_in),
    "or.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111110;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def OR_imm_reg_L_I64 : BedrockForm<"OR", 5, (outs GPR64:$dst), (ins imm_i64_w32:$src, GPR64:$dst_in),
    "or.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111110;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def OR_imm_reg_Q_I8 : BedrockForm<"OR", 5, (outs GPR64:$dst), (ins imm_i8_w64:$src, GPR64:$dst_in),
    "or.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111110;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def OR_imm_reg_Q_I16 : BedrockForm<"OR", 5, (outs GPR64:$dst), (ins imm_i16_w64:$src, GPR64:$dst_in),
    "or.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111110;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def OR_imm_reg_Q_I32 : BedrockForm<"OR", 5, (outs GPR64:$dst), (ins imm_i32_w64:$src, GPR64:$dst_in),
    "or.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111110;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def OR_imm_reg_Q_I64 : BedrockForm<"OR", 5, (outs GPR64:$dst), (ins imm_i64_w64:$src, GPR64:$dst_in),
    "or.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111110;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def OR_reg_ea_B : BedrockForm<"OR", 3, (outs), (ins GPR64:$src, mem_1:$dst),
    "or.b\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b00101;
  let Inst{12-11} = 0b00;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def OR_reg_ea_W : BedrockForm<"OR", 3, (outs), (ins GPR64:$src, mem_2:$dst),
    "or.w\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b00101;
  let Inst{12-11} = 0b01;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def OR_reg_ea_L : BedrockForm<"OR", 3, (outs), (ins GPR64:$src, mem_4:$dst),
    "or.l\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b00101;
  let Inst{12-11} = 0b10;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def OR_reg_ea_Q : BedrockForm<"OR", 3, (outs), (ins GPR64:$src, mem_8:$dst),
    "or.q\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b00101;
  let Inst{12-11} = 0b11;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def OR_reg_reg_L : BedrockForm<"OR", 2, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "or.l\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{15-9} = 0b1000101;
  let Inst{8} = 0b0;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def OR_reg_reg_Q : BedrockForm<"OR", 2, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "or.q\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{15-9} = 0b1000101;
  let Inst{8} = 0b1;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def PARITY_ea_reg_B : BedrockForm<"PARITY", 4, (outs GPR64:$dst), (ins mem_1:$src),
    "parity.b\t$src, $dst", ""> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001011;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b110;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def PARITY_ea_reg_W : BedrockForm<"PARITY", 4, (outs GPR64:$dst), (ins mem_2:$src),
    "parity.w\t$src, $dst", ""> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001011;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b110;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def PARITY_ea_reg_L : BedrockForm<"PARITY", 4, (outs GPR64:$dst), (ins mem_4:$src),
    "parity.l\t$src, $dst", ""> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001011;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b110;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def PARITY_ea_reg_Q : BedrockForm<"PARITY", 4, (outs GPR64:$dst), (ins mem_8:$src),
    "parity.q\t$src, $dst", ""> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001011;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b110;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def PARITY_imm_reg_B_I8 : BedrockForm<"PARITY", 5, (outs GPR64:$dst), (ins imm_i8_w8:$src),
    "parity.b\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111111;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def PARITY_imm_reg_B_I16 : BedrockForm<"PARITY", 5, (outs GPR64:$dst), (ins imm_i16_w8:$src),
    "parity.b\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111111;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def PARITY_imm_reg_B_I32 : BedrockForm<"PARITY", 5, (outs GPR64:$dst), (ins imm_i32_w8:$src),
    "parity.b\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111111;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def PARITY_imm_reg_B_I64 : BedrockForm<"PARITY", 5, (outs GPR64:$dst), (ins imm_i64_w8:$src),
    "parity.b\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111111;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def PARITY_imm_reg_W_I8 : BedrockForm<"PARITY", 5, (outs GPR64:$dst), (ins imm_i8_w16:$src),
    "parity.w\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111111;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def PARITY_imm_reg_W_I16 : BedrockForm<"PARITY", 5, (outs GPR64:$dst), (ins imm_i16_w16:$src),
    "parity.w\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111111;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def PARITY_imm_reg_W_I32 : BedrockForm<"PARITY", 5, (outs GPR64:$dst), (ins imm_i32_w16:$src),
    "parity.w\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111111;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def PARITY_imm_reg_W_I64 : BedrockForm<"PARITY", 5, (outs GPR64:$dst), (ins imm_i64_w16:$src),
    "parity.w\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111111;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def PARITY_imm_reg_L_I8 : BedrockForm<"PARITY", 5, (outs GPR64:$dst), (ins imm_i8_w32:$src),
    "parity.l\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111111;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def PARITY_imm_reg_L_I16 : BedrockForm<"PARITY", 5, (outs GPR64:$dst), (ins imm_i16_w32:$src),
    "parity.l\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111111;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def PARITY_imm_reg_L_I32 : BedrockForm<"PARITY", 5, (outs GPR64:$dst), (ins imm_i32_w32:$src),
    "parity.l\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111111;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def PARITY_imm_reg_L_I64 : BedrockForm<"PARITY", 5, (outs GPR64:$dst), (ins imm_i64_w32:$src),
    "parity.l\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111111;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def PARITY_imm_reg_Q_I8 : BedrockForm<"PARITY", 5, (outs GPR64:$dst), (ins imm_i8_w64:$src),
    "parity.q\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111111;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def PARITY_imm_reg_Q_I16 : BedrockForm<"PARITY", 5, (outs GPR64:$dst), (ins imm_i16_w64:$src),
    "parity.q\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111111;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def PARITY_imm_reg_Q_I32 : BedrockForm<"PARITY", 5, (outs GPR64:$dst), (ins imm_i32_w64:$src),
    "parity.q\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111111;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def PARITY_imm_reg_Q_I64 : BedrockForm<"PARITY", 5, (outs GPR64:$dst), (ins imm_i64_w64:$src),
    "parity.q\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000100111111;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def PARITY_reg_reg_B : BedrockForm<"PARITY", 3, (outs GPR64:$dst), (ins GPR64:$src),
    "parity.b\t$src, $dst", ""> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10011;
  let Inst{12-11} = 0b00;
  let Inst{10-8} = 0b110;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def PARITY_reg_reg_W : BedrockForm<"PARITY", 3, (outs GPR64:$dst), (ins GPR64:$src),
    "parity.w\t$src, $dst", ""> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10011;
  let Inst{12-11} = 0b01;
  let Inst{10-8} = 0b110;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def PARITY_reg_reg_L : BedrockForm<"PARITY", 3, (outs GPR64:$dst), (ins GPR64:$src),
    "parity.l\t$src, $dst", ""> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10011;
  let Inst{12-11} = 0b10;
  let Inst{10-8} = 0b110;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def PARITY_reg_reg_Q : BedrockForm<"PARITY", 3, (outs GPR64:$dst), (ins GPR64:$src),
    "parity.q\t$src, $dst", ""> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10011;
  let Inst{12-11} = 0b11;
  let Inst{10-8} = 0b110;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def PMOV_ea_reg : BedrockForm<"PMOV", 6, (outs), (ins mem_2:$src, PR:$dst),
    "pmov\t$src, $dst", ""> {
  bits<7> src;
  bits<4> dst;
  let Inst{47-46} = 0b11;
  let Inst{41-11} = 0b1111111000000011000000000000000;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 0;
  let hasSideEffects = 1;
}

def PMOV_reg_ea : BedrockForm<"PMOV", 6, (outs), (ins PR:$src, mem_2:$dst),
    "pmov\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{47-46} = 0b11;
  let Inst{41-11} = 0b1111111000000011000000000000001;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let hasSideEffects = 1;
}

def POPCNT_ea_reg_B : BedrockForm<"POPCNT", 4, (outs GPR64:$dst), (ins mem_1:$src),
    "popcnt.b\t$src, $dst", ""> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001011;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b111;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def POPCNT_ea_reg_W : BedrockForm<"POPCNT", 4, (outs GPR64:$dst), (ins mem_2:$src),
    "popcnt.w\t$src, $dst", ""> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001011;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b111;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def POPCNT_ea_reg_L : BedrockForm<"POPCNT", 4, (outs GPR64:$dst), (ins mem_4:$src),
    "popcnt.l\t$src, $dst", ""> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001011;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b111;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def POPCNT_ea_reg_Q : BedrockForm<"POPCNT", 4, (outs GPR64:$dst), (ins mem_8:$src),
    "popcnt.q\t$src, $dst", ""> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001011;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b111;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def POPCNT_imm_reg_B_I8 : BedrockForm<"POPCNT", 5, (outs GPR64:$dst), (ins imm_i8_w8:$src),
    "popcnt.b\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000000;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def POPCNT_imm_reg_B_I16 : BedrockForm<"POPCNT", 5, (outs GPR64:$dst), (ins imm_i16_w8:$src),
    "popcnt.b\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000000;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def POPCNT_imm_reg_B_I32 : BedrockForm<"POPCNT", 5, (outs GPR64:$dst), (ins imm_i32_w8:$src),
    "popcnt.b\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000000;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def POPCNT_imm_reg_B_I64 : BedrockForm<"POPCNT", 5, (outs GPR64:$dst), (ins imm_i64_w8:$src),
    "popcnt.b\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000000;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def POPCNT_imm_reg_W_I8 : BedrockForm<"POPCNT", 5, (outs GPR64:$dst), (ins imm_i8_w16:$src),
    "popcnt.w\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000000;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def POPCNT_imm_reg_W_I16 : BedrockForm<"POPCNT", 5, (outs GPR64:$dst), (ins imm_i16_w16:$src),
    "popcnt.w\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000000;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def POPCNT_imm_reg_W_I32 : BedrockForm<"POPCNT", 5, (outs GPR64:$dst), (ins imm_i32_w16:$src),
    "popcnt.w\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000000;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def POPCNT_imm_reg_W_I64 : BedrockForm<"POPCNT", 5, (outs GPR64:$dst), (ins imm_i64_w16:$src),
    "popcnt.w\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000000;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def POPCNT_imm_reg_L_I8 : BedrockForm<"POPCNT", 5, (outs GPR64:$dst), (ins imm_i8_w32:$src),
    "popcnt.l\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000000;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def POPCNT_imm_reg_L_I16 : BedrockForm<"POPCNT", 5, (outs GPR64:$dst), (ins imm_i16_w32:$src),
    "popcnt.l\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000000;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def POPCNT_imm_reg_L_I32 : BedrockForm<"POPCNT", 5, (outs GPR64:$dst), (ins imm_i32_w32:$src),
    "popcnt.l\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000000;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def POPCNT_imm_reg_L_I64 : BedrockForm<"POPCNT", 5, (outs GPR64:$dst), (ins imm_i64_w32:$src),
    "popcnt.l\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000000;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def POPCNT_imm_reg_Q_I8 : BedrockForm<"POPCNT", 5, (outs GPR64:$dst), (ins imm_i8_w64:$src),
    "popcnt.q\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000000;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def POPCNT_imm_reg_Q_I16 : BedrockForm<"POPCNT", 5, (outs GPR64:$dst), (ins imm_i16_w64:$src),
    "popcnt.q\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000000;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def POPCNT_imm_reg_Q_I32 : BedrockForm<"POPCNT", 5, (outs GPR64:$dst), (ins imm_i32_w64:$src),
    "popcnt.q\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000000;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def POPCNT_imm_reg_Q_I64 : BedrockForm<"POPCNT", 5, (outs GPR64:$dst), (ins imm_i64_w64:$src),
    "popcnt.q\t$src, $dst", ""> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000000;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def POPCNT_reg_reg_B : BedrockForm<"POPCNT", 3, (outs GPR64:$dst), (ins GPR64:$src),
    "popcnt.b\t$src, $dst", ""> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10011;
  let Inst{12-11} = 0b00;
  let Inst{10-8} = 0b111;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def POPCNT_reg_reg_W : BedrockForm<"POPCNT", 3, (outs GPR64:$dst), (ins GPR64:$src),
    "popcnt.w\t$src, $dst", ""> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10011;
  let Inst{12-11} = 0b01;
  let Inst{10-8} = 0b111;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def POPCNT_reg_reg_L : BedrockForm<"POPCNT", 3, (outs GPR64:$dst), (ins GPR64:$src),
    "popcnt.l\t$src, $dst", ""> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10011;
  let Inst{12-11} = 0b10;
  let Inst{10-8} = 0b111;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def POPCNT_reg_reg_Q : BedrockForm<"POPCNT", 3, (outs GPR64:$dst), (ins GPR64:$src),
    "popcnt.q\t$src, $dst", ""> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10011;
  let Inst{12-11} = 0b11;
  let Inst{10-8} = 0b111;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def POPP_pair : BedrockForm<"POPP", 1, (outs GPRPairOp:$dst), (ins),
    "popp\t$dst", ""> {
  bits<3> dst;
  let Inst{7-3} = 0b00011;
  let Inst{2-0} = dst{2-0};
  let Defs = [SP];
  let Uses = [SP];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REP;
}

def POP_reg : BedrockForm<"POP", 1, (outs GPR64:$dst), (ins),
    "pop\t$dst", ""> {
  bits<4> dst;
  let Inst{7-4} = 0b0100;
  let Inst{3-0} = dst{3-0};
  let Defs = [SP];
  let Uses = [SP];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def POP_seg : BedrockForm<"POP", 2, (outs SREG:$dst), (ins),
    "pop\t$dst", ""> {
  bits<3> dst;
  let Inst{15-3} = 0b1010111000010;
  let Inst{2-0} = dst{2-0};
  let Defs = [SP];
  let Uses = [SP];
  let mayLoad = 1;
  let hasSideEffects = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def PREFETCHNT_ea : BedrockForm<"PREFETCHNT", 3, (outs), (ins mem_1:$address),
    "prefetchnt\t$address", ""> {
  bits<7> address;
  let Inst{23-22} = 0b11;
  let Inst{17-7} = 0b11101001001;
  let Inst{6-0} = address{6-0};
  let EALow = 0;
  let hasSideEffects = 1;
  let RepeatBody = RepeatBody_REP;
}

def PREFETCH_ea : BedrockForm<"PREFETCH", 3, (outs), (ins mem_1:$address),
    "prefetch\t$address", ""> {
  bits<7> address;
  let Inst{23-22} = 0b11;
  let Inst{17-7} = 0b11101001000;
  let Inst{6-0} = address{6-0};
  let EALow = 0;
  let hasSideEffects = 1;
  let RepeatBody = RepeatBody_REP;
}

def PTQUERY_level_ea_reg : BedrockForm<"PTQUERY", 4, (outs GPR64:$dst), (ins page_level:$pt_level, mem_1:$address),
    "ptquery\t$pt_level, $address, $dst", ""> {
  bits<3> pt_level;
  bits<7> address;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-14} = 0b111101101100;
  let Inst{13-11} = pt_level{2-0};
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = address{6-0};
  let EALow = 2;
  let Defs = [FLAGS];
  let hasSideEffects = 1;
}

def PTQUERY_level_reg_reg : BedrockForm<"PTQUERY", 4, (outs GPR64:$dst), (ins page_level:$pt_level, GPR64:$address),
    "ptquery\t$pt_level, $address, $dst", ""> {
  bits<3> pt_level;
  bits<4> address;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-11} = 0b111101100111000;
  let Inst{10-8} = pt_level{2-0};
  let Inst{7-4} = address{3-0};
  let Inst{3-0} = dst{3-0};
  let Defs = [FLAGS];
  let hasSideEffects = 1;
}

def PUSHP_pair : BedrockForm<"PUSHP", 1, (outs), (ins GPRPairOp:$src),
    "pushp\t$src", ""> {
  bits<3> src;
  let Inst{7-3} = 0b00010;
  let Inst{2-0} = src{2-0};
  let Defs = [SP];
  let Uses = [SP];
  let mayStore = 1;
  let RepeatBody = RepeatBody_REP;
}

def PUSH_cs : BedrockForm<"PUSH", 1, (outs), (ins),
    "push\tcs", ""> {
  let Inst{7-0} = 0b00001101;
  let Defs = [SP];
  let Uses = [SP];
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def PUSH_reg : BedrockForm<"PUSH", 1, (outs), (ins GPR64:$src),
    "push\t$src", ""> {
  bits<4> src;
  let Inst{7-4} = 0b0011;
  let Inst{3-0} = src{3-0};
  let Defs = [SP];
  let Uses = [SP];
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def PUSH_seg : BedrockForm<"PUSH", 2, (outs), (ins SREG:$src),
    "push\t$src", ""> {
  bits<3> src;
  let Inst{15-3} = 0b1010111000001;
  let Inst{2-0} = src{2-0};
  let Defs = [SP];
  let Uses = [SP];
  let mayStore = 1;
  let hasSideEffects = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def RDCR_selector_reg : BedrockForm<"RDCR", 5, (outs GPR64:$dst), (ins selector16:$src),
    "rdcr\t$src, $dst", ""> {
  bits<16> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000011;
  let Inst{19-4} = src{15-0};
  let Inst{3-0} = dst{3-0};
  let hasSideEffects = 1;
}

def RDFLAGS_reg : BedrockForm<"RDFLAGS", 3, (outs GPR64:$dst), (ins),
    "rdflags\t$dst", ""> {
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-4} = 0b11101101000011;
  let Inst{3-0} = dst{3-0};
  let Uses = [FLAGS];
}

def RDPMC_imm16_reg : BedrockForm<"RDPMC", 3, (outs GPR64:$dst), (ins uimm_i16:$counter_id),
    "rdpmc\t$counter_id, $dst", ""> {
  bits<0> counter_id;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-4} = 0b11101101000101;
  let Inst{3-0} = dst{3-0};
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let hasSideEffects = 1;
}

def RDSEG_cs : BedrockForm<"RDSEG", 3, (outs GPR64:$dst), (ins),
    "rdseg\tcs, $dst", ""> {
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-4} = 0b11101101010000;
  let Inst{3-0} = dst{3-0};
}

def RDSEG_sreg : BedrockForm<"RDSEG", 3, (outs GPR64:$dst), (ins SREG:$src),
    "rdseg\t$src, $dst", ""> {
  bits<3> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-7} = 0b11101111111;
  let Inst{6-4} = src{2-0};
  let Inst{3-0} = dst{3-0};
  let hasSideEffects = 1;
}

def RDSTATUS_reg : BedrockForm<"RDSTATUS", 3, (outs GPR64:$dst), (ins),
    "rdstatus\t$dst", ""> {
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-4} = 0b11101101000111;
  let Inst{3-0} = dst{3-0};
  let hasSideEffects = 1;
}

def RDTIME_reg : BedrockForm<"RDTIME", 3, (outs GPR64:$dst), (ins),
    "rdtime\t$dst", ""> {
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-4} = 0b11101101001000;
  let Inst{3-0} = dst{3-0};
  let hasSideEffects = 1;
}

def RELAX_relax : BedrockForm<"RELAX", 1, (outs), (ins),
    "relax", ""> {
  let Inst{7-0} = 0b00001000;
  let hasSideEffects = 1;
}

def REPcc_reg : BedrockForm<"REPcc", 3, (outs), (ins cc_fffd:$cc, GPR64:$counter, repeat_body:$body),
    "rep${cc}\t$counter, $body", ""> {
  bits<4> cc;
  bits<4> counter;
  bits<0> body;
  let Inst{23-22} = 0b11;
  let Inst{17-8} = 0b1110111110;
  let Inst{7-4} = cc{3-0};
  let Inst{3-0} = counter{3-0};
  let hasSideEffects = 1;
}

def RESET_reset : BedrockForm<"RESET", 2, (outs), (ins),
    "reset", ""> {
  let Inst{15-0} = 0b1010111000000001;
  let hasSideEffects = 1;
}

def RESTORE_reg : BedrockForm<"RESTORE", 3, (outs), (ins GPR64:$record),
    "restore\t$record", ""> {
  bits<4> record;
  let Inst{23-22} = 0b11;
  let Inst{17-4} = 0b11101101011001;
  let Inst{3-0} = record{3-0};
  let hasSideEffects = 1;
}

def RET_ret : BedrockForm<"RET", 1, (outs), (ins),
    "ret", ""> {
  let Inst{7-0} = 0b00000010;
  let Defs = [SP];
  let Uses = [SP];
  let mayLoad = 1;
  let isReturn = 1;
  let isTerminator = 1;
  let isBarrier = 1;
}

def REVBIT_reg_B : BedrockForm<"REVBIT", 5, (outs GPR64:$dst), (ins GPR64:$dst_in),
    "revbit.b\t$dst", "$dst = $dst_in"> {
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-16} = 0b111111000101010110;
  let Inst{15-14} = 0b00;
  let Inst{13-4} = 0b0000000000;
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def REVBIT_reg_W : BedrockForm<"REVBIT", 5, (outs GPR64:$dst), (ins GPR64:$dst_in),
    "revbit.w\t$dst", "$dst = $dst_in"> {
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-16} = 0b111111000101010110;
  let Inst{15-14} = 0b01;
  let Inst{13-4} = 0b0000000000;
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def REVBIT_reg_L : BedrockForm<"REVBIT", 5, (outs GPR64:$dst), (ins GPR64:$dst_in),
    "revbit.l\t$dst", "$dst = $dst_in"> {
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-16} = 0b111111000101010110;
  let Inst{15-14} = 0b10;
  let Inst{13-4} = 0b0000000000;
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def REVBIT_reg_Q : BedrockForm<"REVBIT", 5, (outs GPR64:$dst), (ins GPR64:$dst_in),
    "revbit.q\t$dst", "$dst = $dst_in"> {
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-16} = 0b111111000101010110;
  let Inst{15-14} = 0b11;
  let Inst{13-4} = 0b0000000000;
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def REVBYTE_ea_l : BedrockForm<"REVBYTE", 3, (outs), (ins mem_4:$dst),
    "revbyte.l\t$dst", ""> {
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-7} = 0b11101001100;
  let Inst{6-0} = dst{6-0};
  let EALow = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def REVBYTE_ea_q : BedrockForm<"REVBYTE", 3, (outs), (ins mem_8:$dst),
    "revbyte.q\t$dst", ""> {
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-7} = 0b11101001101;
  let Inst{6-0} = dst{6-0};
  let EALow = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def REVBYTE_ea_w : BedrockForm<"REVBYTE", 3, (outs), (ins mem_2:$dst),
    "revbyte.w\t$dst", ""> {
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-7} = 0b11101001011;
  let Inst{6-0} = dst{6-0};
  let EALow = 0;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def REVBYTE_reg_W : BedrockForm<"REVBYTE", 2, (outs GPR64:$dst), (ins GPR64:$dst_in),
    "revbyte.w\t$dst", "$dst = $dst_in"> {
  bits<4> dst;
  let Inst{15-6} = 0b1010110000;
  let Inst{5-4} = 0b01;
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def REVBYTE_reg_L : BedrockForm<"REVBYTE", 2, (outs GPR64:$dst), (ins GPR64:$dst_in),
    "revbyte.l\t$dst", "$dst = $dst_in"> {
  bits<4> dst;
  let Inst{15-6} = 0b1010110000;
  let Inst{5-4} = 0b10;
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def REVBYTE_reg_Q : BedrockForm<"REVBYTE", 2, (outs GPR64:$dst), (ins GPR64:$dst_in),
    "revbyte.q\t$dst", "$dst = $dst_in"> {
  bits<4> dst;
  let Inst{15-6} = 0b1010110000;
  let Inst{5-4} = 0b11;
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def RFENCE_none : BedrockForm<"RFENCE", 1, (outs), (ins),
    "rfence", ""> {
  let Inst{7-0} = 0b00001010;
  let hasSideEffects = 1;
}

def ROL_imm_ea_B : BedrockForm<"ROL", 4, (outs), (ins uimm6:$src, mem_1:$dst),
    "rol.b\t$src, $dst", ""> {
  bits<6> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111010100;
  let Inst{15-14} = 0b00;
  let Inst{13} = 0b0;
  let Inst{12-7} = src{5-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ROL_imm_ea_W : BedrockForm<"ROL", 4, (outs), (ins uimm6:$src, mem_2:$dst),
    "rol.w\t$src, $dst", ""> {
  bits<6> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111010100;
  let Inst{15-14} = 0b01;
  let Inst{13} = 0b0;
  let Inst{12-7} = src{5-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ROL_imm_ea_L : BedrockForm<"ROL", 4, (outs), (ins uimm6:$src, mem_4:$dst),
    "rol.l\t$src, $dst", ""> {
  bits<6> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111010100;
  let Inst{15-14} = 0b10;
  let Inst{13} = 0b0;
  let Inst{12-7} = src{5-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ROL_imm_ea_Q : BedrockForm<"ROL", 4, (outs), (ins uimm6:$src, mem_8:$dst),
    "rol.q\t$src, $dst", ""> {
  bits<6> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111010100;
  let Inst{15-14} = 0b11;
  let Inst{13} = 0b0;
  let Inst{12-7} = src{5-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ROL_reg_ea_B : BedrockForm<"ROL", 4, (outs), (ins GPR64:$src, mem_1:$dst),
    "rol.b\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001110;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b101;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ROL_reg_ea_W : BedrockForm<"ROL", 4, (outs), (ins GPR64:$src, mem_2:$dst),
    "rol.w\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001110;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b101;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ROL_reg_ea_L : BedrockForm<"ROL", 4, (outs), (ins GPR64:$src, mem_4:$dst),
    "rol.l\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001110;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b101;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ROL_reg_ea_Q : BedrockForm<"ROL", 4, (outs), (ins GPR64:$src, mem_8:$dst),
    "rol.q\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001110;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b101;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ROL_reg_reg_L : BedrockForm<"ROL", 2, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "rol.l\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{15-9} = 0b1001100;
  let Inst{8} = 0b0;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def ROL_reg_reg_Q : BedrockForm<"ROL", 2, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "rol.q\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{15-9} = 0b1001100;
  let Inst{8} = 0b1;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def ROR_imm_ea_B : BedrockForm<"ROR", 4, (outs), (ins uimm6:$src, mem_1:$dst),
    "ror.b\t$src, $dst", ""> {
  bits<6> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111010100;
  let Inst{15-14} = 0b00;
  let Inst{13} = 0b1;
  let Inst{12-7} = src{5-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ROR_imm_ea_W : BedrockForm<"ROR", 4, (outs), (ins uimm6:$src, mem_2:$dst),
    "ror.w\t$src, $dst", ""> {
  bits<6> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111010100;
  let Inst{15-14} = 0b01;
  let Inst{13} = 0b1;
  let Inst{12-7} = src{5-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ROR_imm_ea_L : BedrockForm<"ROR", 4, (outs), (ins uimm6:$src, mem_4:$dst),
    "ror.l\t$src, $dst", ""> {
  bits<6> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111010100;
  let Inst{15-14} = 0b10;
  let Inst{13} = 0b1;
  let Inst{12-7} = src{5-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ROR_imm_ea_Q : BedrockForm<"ROR", 4, (outs), (ins uimm6:$src, mem_8:$dst),
    "ror.q\t$src, $dst", ""> {
  bits<6> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111010100;
  let Inst{15-14} = 0b11;
  let Inst{13} = 0b1;
  let Inst{12-7} = src{5-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ROR_reg_ea_B : BedrockForm<"ROR", 4, (outs), (ins GPR64:$src, mem_1:$dst),
    "ror.b\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001110;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b110;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ROR_reg_ea_W : BedrockForm<"ROR", 4, (outs), (ins GPR64:$src, mem_2:$dst),
    "ror.w\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001110;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b110;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ROR_reg_ea_L : BedrockForm<"ROR", 4, (outs), (ins GPR64:$src, mem_4:$dst),
    "ror.l\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001110;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b110;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ROR_reg_ea_Q : BedrockForm<"ROR", 4, (outs), (ins GPR64:$src, mem_8:$dst),
    "ror.q\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001110;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b110;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def ROR_reg_reg_L : BedrockForm<"ROR", 2, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "ror.l\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{15-9} = 0b1001011;
  let Inst{8} = 0b0;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def ROR_reg_reg_Q : BedrockForm<"ROR", 2, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "ror.q\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{15-9} = 0b1001011;
  let Inst{8} = 0b1;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def SAR_imm_ea_B : BedrockForm<"SAR", 4, (outs), (ins uimm6:$src, mem_1:$dst),
    "sar.b\t$src, $dst", ""> {
  bits<6> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111010101;
  let Inst{15-14} = 0b00;
  let Inst{13} = 0b0;
  let Inst{12-7} = src{5-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SAR_imm_ea_W : BedrockForm<"SAR", 4, (outs), (ins uimm6:$src, mem_2:$dst),
    "sar.w\t$src, $dst", ""> {
  bits<6> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111010101;
  let Inst{15-14} = 0b01;
  let Inst{13} = 0b0;
  let Inst{12-7} = src{5-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SAR_imm_ea_L : BedrockForm<"SAR", 4, (outs), (ins uimm6:$src, mem_4:$dst),
    "sar.l\t$src, $dst", ""> {
  bits<6> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111010101;
  let Inst{15-14} = 0b10;
  let Inst{13} = 0b0;
  let Inst{12-7} = src{5-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SAR_imm_ea_Q : BedrockForm<"SAR", 4, (outs), (ins uimm6:$src, mem_8:$dst),
    "sar.q\t$src, $dst", ""> {
  bits<6> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111010101;
  let Inst{15-14} = 0b11;
  let Inst{13} = 0b0;
  let Inst{12-7} = src{5-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SAR_reg_ea_B : BedrockForm<"SAR", 4, (outs), (ins GPR64:$src, mem_1:$dst),
    "sar.b\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001110;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b111;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SAR_reg_ea_W : BedrockForm<"SAR", 4, (outs), (ins GPR64:$src, mem_2:$dst),
    "sar.w\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001110;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b111;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SAR_reg_ea_L : BedrockForm<"SAR", 4, (outs), (ins GPR64:$src, mem_4:$dst),
    "sar.l\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001110;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b111;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SAR_reg_ea_Q : BedrockForm<"SAR", 4, (outs), (ins GPR64:$src, mem_8:$dst),
    "sar.q\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001110;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b111;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SAR_reg_reg_L : BedrockForm<"SAR", 2, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "sar.l\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{15-9} = 0b1001101;
  let Inst{8} = 0b0;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def SAR_reg_reg_Q : BedrockForm<"SAR", 2, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "sar.q\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{15-9} = 0b1001101;
  let Inst{8} = 0b1;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def SAVE_reg : BedrockForm<"SAVE", 3, (outs), (ins GPR64:$record),
    "save\t$record", ""> {
  bits<4> record;
  let Inst{23-22} = 0b11;
  let Inst{17-4} = 0b11101101011000;
  let Inst{3-0} = record{3-0};
  let hasSideEffects = 1;
}

def SBB_ea_reg_B : BedrockForm<"SBB", 4, (outs GPR64:$dst), (ins mem_1:$src, GPR64:$dst_in),
    "sbb.b\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001000;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b101;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SBB_ea_reg_W : BedrockForm<"SBB", 4, (outs GPR64:$dst), (ins mem_2:$src, GPR64:$dst_in),
    "sbb.w\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001000;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b101;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SBB_ea_reg_L : BedrockForm<"SBB", 4, (outs GPR64:$dst), (ins mem_4:$src, GPR64:$dst_in),
    "sbb.l\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001000;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b101;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SBB_ea_reg_Q : BedrockForm<"SBB", 4, (outs GPR64:$dst), (ins mem_8:$src, GPR64:$dst_in),
    "sbb.q\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001000;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b101;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SBB_imm_reg_B_I8 : BedrockForm<"SBB", 5, (outs GPR64:$dst), (ins imm_i8_w8:$src, GPR64:$dst_in),
    "sbb.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000001;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def SBB_imm_reg_B_I16 : BedrockForm<"SBB", 5, (outs GPR64:$dst), (ins imm_i16_w8:$src, GPR64:$dst_in),
    "sbb.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000001;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def SBB_imm_reg_B_I32 : BedrockForm<"SBB", 5, (outs GPR64:$dst), (ins imm_i32_w8:$src, GPR64:$dst_in),
    "sbb.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000001;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def SBB_imm_reg_B_I64 : BedrockForm<"SBB", 5, (outs GPR64:$dst), (ins imm_i64_w8:$src, GPR64:$dst_in),
    "sbb.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000001;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def SBB_imm_reg_W_I8 : BedrockForm<"SBB", 5, (outs GPR64:$dst), (ins imm_i8_w16:$src, GPR64:$dst_in),
    "sbb.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000001;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def SBB_imm_reg_W_I16 : BedrockForm<"SBB", 5, (outs GPR64:$dst), (ins imm_i16_w16:$src, GPR64:$dst_in),
    "sbb.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000001;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def SBB_imm_reg_W_I32 : BedrockForm<"SBB", 5, (outs GPR64:$dst), (ins imm_i32_w16:$src, GPR64:$dst_in),
    "sbb.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000001;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def SBB_imm_reg_W_I64 : BedrockForm<"SBB", 5, (outs GPR64:$dst), (ins imm_i64_w16:$src, GPR64:$dst_in),
    "sbb.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000001;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def SBB_imm_reg_L_I8 : BedrockForm<"SBB", 5, (outs GPR64:$dst), (ins imm_i8_w32:$src, GPR64:$dst_in),
    "sbb.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000001;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def SBB_imm_reg_L_I16 : BedrockForm<"SBB", 5, (outs GPR64:$dst), (ins imm_i16_w32:$src, GPR64:$dst_in),
    "sbb.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000001;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def SBB_imm_reg_L_I32 : BedrockForm<"SBB", 5, (outs GPR64:$dst), (ins imm_i32_w32:$src, GPR64:$dst_in),
    "sbb.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000001;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def SBB_imm_reg_L_I64 : BedrockForm<"SBB", 5, (outs GPR64:$dst), (ins imm_i64_w32:$src, GPR64:$dst_in),
    "sbb.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000001;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def SBB_imm_reg_Q_I8 : BedrockForm<"SBB", 5, (outs GPR64:$dst), (ins imm_i8_w64:$src, GPR64:$dst_in),
    "sbb.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000001;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def SBB_imm_reg_Q_I16 : BedrockForm<"SBB", 5, (outs GPR64:$dst), (ins imm_i16_w64:$src, GPR64:$dst_in),
    "sbb.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000001;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def SBB_imm_reg_Q_I32 : BedrockForm<"SBB", 5, (outs GPR64:$dst), (ins imm_i32_w64:$src, GPR64:$dst_in),
    "sbb.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000001;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def SBB_imm_reg_Q_I64 : BedrockForm<"SBB", 5, (outs GPR64:$dst), (ins imm_i64_w64:$src, GPR64:$dst_in),
    "sbb.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000001;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def SBB_reg_ea_B : BedrockForm<"SBB", 4, (outs), (ins GPR64:$src, mem_1:$dst),
    "sbb.b\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001100;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b101;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SBB_reg_ea_W : BedrockForm<"SBB", 4, (outs), (ins GPR64:$src, mem_2:$dst),
    "sbb.w\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001100;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b101;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SBB_reg_ea_L : BedrockForm<"SBB", 4, (outs), (ins GPR64:$src, mem_4:$dst),
    "sbb.l\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001100;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b101;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SBB_reg_ea_Q : BedrockForm<"SBB", 4, (outs), (ins GPR64:$src, mem_8:$dst),
    "sbb.q\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001100;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b101;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SBB_reg_reg_B : BedrockForm<"SBB", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "sbb.b\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10000;
  let Inst{12-11} = 0b00;
  let Inst{10-8} = 0b101;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def SBB_reg_reg_W : BedrockForm<"SBB", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "sbb.w\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10000;
  let Inst{12-11} = 0b01;
  let Inst{10-8} = 0b101;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def SBB_reg_reg_L : BedrockForm<"SBB", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "sbb.l\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10000;
  let Inst{12-11} = 0b10;
  let Inst{10-8} = 0b101;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def SBB_reg_reg_Q : BedrockForm<"SBB", 3, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "sbb.q\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b10000;
  let Inst{12-11} = 0b11;
  let Inst{10-8} = 0b101;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let Defs = [FLAGS];
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def SEGLEA_ea_reg_B : BedrockForm<"SEGLEA", 4, (outs GPR64:$dst), (ins mem_1:$address),
    "seglea.b\t$address, $dst", ""> {
  bits<7> address;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001000;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b000;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = address{6-0};
  let EALow = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def SEGLEA_ea_reg_W : BedrockForm<"SEGLEA", 4, (outs GPR64:$dst), (ins mem_2:$address),
    "seglea.w\t$address, $dst", ""> {
  bits<7> address;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001000;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b000;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = address{6-0};
  let EALow = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def SEGLEA_ea_reg_L : BedrockForm<"SEGLEA", 4, (outs GPR64:$dst), (ins mem_4:$address),
    "seglea.l\t$address, $dst", ""> {
  bits<7> address;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001000;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b000;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = address{6-0};
  let EALow = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def SEGLEA_ea_reg_Q : BedrockForm<"SEGLEA", 4, (outs GPR64:$dst), (ins mem_8:$address),
    "seglea.q\t$address, $dst", ""> {
  bits<7> address;
  bits<4> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001000;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b000;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = address{6-0};
  let EALow = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def SEGLEA_reg_reg_B : BedrockForm<"SEGLEA", 3, (outs GPR64:$dst), (ins GPR64:$address),
    "seglea.b\t$address, $dst", ""> {
  bits<4> address;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11000;
  let Inst{12-11} = 0b00;
  let Inst{10-8} = 0b000;
  let Inst{7-4} = address{3-0};
  let Inst{3-0} = dst{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def SEGLEA_reg_reg_W : BedrockForm<"SEGLEA", 3, (outs GPR64:$dst), (ins GPR64:$address),
    "seglea.w\t$address, $dst", ""> {
  bits<4> address;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11000;
  let Inst{12-11} = 0b01;
  let Inst{10-8} = 0b000;
  let Inst{7-4} = address{3-0};
  let Inst{3-0} = dst{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def SEGLEA_reg_reg_L : BedrockForm<"SEGLEA", 3, (outs GPR64:$dst), (ins GPR64:$address),
    "seglea.l\t$address, $dst", ""> {
  bits<4> address;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11000;
  let Inst{12-11} = 0b10;
  let Inst{10-8} = 0b000;
  let Inst{7-4} = address{3-0};
  let Inst{3-0} = dst{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def SEGLEA_reg_reg_Q : BedrockForm<"SEGLEA", 3, (outs GPR64:$dst), (ins GPR64:$address),
    "seglea.q\t$address, $dst", ""> {
  bits<4> address;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b11000;
  let Inst{12-11} = 0b11;
  let Inst{10-8} = 0b000;
  let Inst{7-4} = address{3-0};
  let Inst{3-0} = dst{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def SETF_imm : BedrockForm<"SETF", 3, (outs), (ins uimm4:$flags_bitmap),
    "setf\t$flags_bitmap", ""> {
  bits<4> flags_bitmap;
  let Inst{23-22} = 0b11;
  let Inst{17-4} = 0b11101110010001;
  let Inst{3-0} = flags_bitmap{3-0};
  let Defs = [FLAGS];
}

def SET_reg : BedrockForm<"SET", 2, (outs GPR64:$dst), (ins),
    "set\t$dst", ""> {
  bits<4> dst;
  let Inst{15-4} = 0b101000000000;
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def SETcc_reg : BedrockForm<"SETcc", 2, (outs GPR64:$dst), (ins cc_fffc:$cc),
    "set${cc}\t$dst", ""> {
  bits<4> cc;
  bits<4> dst;
  let Inst{15-8} = 0b10100000;
  let Inst{7-4} = cc{3-0};
  let Inst{3-0} = dst{3-0};
  let Uses = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def SHL_imm_ea_B : BedrockForm<"SHL", 4, (outs), (ins uimm6:$src, mem_1:$dst),
    "shl.b\t$src, $dst", ""> {
  bits<6> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111010101;
  let Inst{15-14} = 0b00;
  let Inst{13} = 0b1;
  let Inst{12-7} = src{5-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SHL_imm_ea_W : BedrockForm<"SHL", 4, (outs), (ins uimm6:$src, mem_2:$dst),
    "shl.w\t$src, $dst", ""> {
  bits<6> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111010101;
  let Inst{15-14} = 0b01;
  let Inst{13} = 0b1;
  let Inst{12-7} = src{5-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SHL_imm_ea_L : BedrockForm<"SHL", 4, (outs), (ins uimm6:$src, mem_4:$dst),
    "shl.l\t$src, $dst", ""> {
  bits<6> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111010101;
  let Inst{15-14} = 0b10;
  let Inst{13} = 0b1;
  let Inst{12-7} = src{5-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SHL_imm_ea_Q : BedrockForm<"SHL", 4, (outs), (ins uimm6:$src, mem_8:$dst),
    "shl.q\t$src, $dst", ""> {
  bits<6> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111010101;
  let Inst{15-14} = 0b11;
  let Inst{13} = 0b1;
  let Inst{12-7} = src{5-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SHL_reg_ea_B : BedrockForm<"SHL", 4, (outs), (ins GPR64:$src, mem_1:$dst),
    "shl.b\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001111;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b000;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SHL_reg_ea_W : BedrockForm<"SHL", 4, (outs), (ins GPR64:$src, mem_2:$dst),
    "shl.w\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001111;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b000;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SHL_reg_ea_L : BedrockForm<"SHL", 4, (outs), (ins GPR64:$src, mem_4:$dst),
    "shl.l\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001111;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b000;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SHL_reg_ea_Q : BedrockForm<"SHL", 4, (outs), (ins GPR64:$src, mem_8:$dst),
    "shl.q\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001111;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b000;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SHL_reg_reg_L : BedrockForm<"SHL", 2, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "shl.l\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{15-9} = 0b1001010;
  let Inst{8} = 0b0;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def SHL_reg_reg_Q : BedrockForm<"SHL", 2, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "shl.q\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{15-9} = 0b1001010;
  let Inst{8} = 0b1;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def SHR_imm_ea_B : BedrockForm<"SHR", 4, (outs), (ins uimm6:$src, mem_1:$dst),
    "shr.b\t$src, $dst", ""> {
  bits<6> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111010110;
  let Inst{15-14} = 0b00;
  let Inst{13} = 0b0;
  let Inst{12-7} = src{5-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SHR_imm_ea_W : BedrockForm<"SHR", 4, (outs), (ins uimm6:$src, mem_2:$dst),
    "shr.w\t$src, $dst", ""> {
  bits<6> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111010110;
  let Inst{15-14} = 0b01;
  let Inst{13} = 0b0;
  let Inst{12-7} = src{5-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SHR_imm_ea_L : BedrockForm<"SHR", 4, (outs), (ins uimm6:$src, mem_4:$dst),
    "shr.l\t$src, $dst", ""> {
  bits<6> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111010110;
  let Inst{15-14} = 0b10;
  let Inst{13} = 0b0;
  let Inst{12-7} = src{5-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SHR_imm_ea_Q : BedrockForm<"SHR", 4, (outs), (ins uimm6:$src, mem_8:$dst),
    "shr.q\t$src, $dst", ""> {
  bits<6> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111010110;
  let Inst{15-14} = 0b11;
  let Inst{13} = 0b0;
  let Inst{12-7} = src{5-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SHR_reg_ea_B : BedrockForm<"SHR", 4, (outs), (ins GPR64:$src, mem_1:$dst),
    "shr.b\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001111;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b001;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SHR_reg_ea_W : BedrockForm<"SHR", 4, (outs), (ins GPR64:$src, mem_2:$dst),
    "shr.w\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001111;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b001;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SHR_reg_ea_L : BedrockForm<"SHR", 4, (outs), (ins GPR64:$src, mem_4:$dst),
    "shr.l\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001111;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b001;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SHR_reg_ea_Q : BedrockForm<"SHR", 4, (outs), (ins GPR64:$src, mem_8:$dst),
    "shr.q\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001111;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b001;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SHR_reg_reg_L : BedrockForm<"SHR", 2, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "shr.l\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{15-9} = 0b1001001;
  let Inst{8} = 0b0;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def SHR_reg_reg_Q : BedrockForm<"SHR", 2, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "shr.q\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{15-9} = 0b1001001;
  let Inst{8} = 0b1;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def SPECFENCE_none : BedrockForm<"SPECFENCE", 5, (outs), (ins),
    "specfence", ""> {
  let Inst{39-38} = 0b11;
  let Inst{33-0} = 0b1111110001010100100000000000000000;
  let hasSideEffects = 1;
}

def SRESTORE_reg : BedrockForm<"SRESTORE", 3, (outs), (ins GPR64:$record),
    "srestore\t$record", ""> {
  bits<4> record;
  let Inst{23-22} = 0b11;
  let Inst{17-4} = 0b11101101011011;
  let Inst{3-0} = record{3-0};
  let hasSideEffects = 1;
}

def SSAVE_reg : BedrockForm<"SSAVE", 3, (outs), (ins GPR64:$record),
    "ssave\t$record", ""> {
  bits<4> record;
  let Inst{23-22} = 0b11;
  let Inst{17-4} = 0b11101101011010;
  let Inst{3-0} = record{3-0};
  let hasSideEffects = 1;
}

def STP_pair_ea : BedrockForm<"STP", 5, (outs), (ins GPRPairOp:$src, mem_16:$memory),
    "stp\t$src, $memory", ""> {
  bits<3> src;
  bits<7> memory;
  let Inst{39-38} = 0b11;
  let Inst{33-10} = 0b111111000101011000000000;
  let Inst{9-7} = src{2-0};
  let Inst{6-0} = memory{6-0};
  let EALow = 1;
  let mayStore = 1;
}

def SUB_ea_reg_B : BedrockForm<"SUB", 3, (outs GPR64:$dst), (ins mem_1:$src, GPR64:$dst_in),
    "sub.b\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b01010;
  let Inst{12-11} = 0b00;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_ea_reg_W : BedrockForm<"SUB", 3, (outs GPR64:$dst), (ins mem_2:$src, GPR64:$dst_in),
    "sub.w\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b01010;
  let Inst{12-11} = 0b01;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_ea_reg_L : BedrockForm<"SUB", 3, (outs GPR64:$dst), (ins mem_4:$src, GPR64:$dst_in),
    "sub.l\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b01010;
  let Inst{12-11} = 0b10;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_ea_reg_Q : BedrockForm<"SUB", 3, (outs GPR64:$dst), (ins mem_8:$src, GPR64:$dst_in),
    "sub.q\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b01010;
  let Inst{12-11} = 0b11;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_imm16_ea_W : BedrockForm<"SUB", 4, (outs), (ins imm_i16_w16:$src, mem_2:$dst),
    "sub.w\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-9} = 0b11110110000000010;
  let Inst{8-7} = 0b01;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_imm16_ea_L : BedrockForm<"SUB", 4, (outs), (ins imm_i16_w32:$src, mem_4:$dst),
    "sub.l\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-9} = 0b11110110000000010;
  let Inst{8-7} = 0b10;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_imm16_ea_Q : BedrockForm<"SUB", 4, (outs), (ins imm_i16_w64:$src, mem_8:$dst),
    "sub.q\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-9} = 0b11110110000000010;
  let Inst{8-7} = 0b11;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_imm32_ea_L : BedrockForm<"SUB", 4, (outs), (ins imm_i32_w32:$src, mem_4:$dst),
    "sub.l\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-8} = 0b111101100000000110;
  let Inst{7} = 0b0;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_imm32_ea_Q : BedrockForm<"SUB", 4, (outs), (ins imm_i32_w64:$src, mem_8:$dst),
    "sub.q\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-8} = 0b111101100000000110;
  let Inst{7} = 0b1;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_imm64_ea : BedrockForm<"SUB", 3, (outs), (ins imm_i64_w64:$src, mem_8:$dst),
    "sub.q\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-7} = 0b11101001111;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 8;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_imm8_ea_B : BedrockForm<"SUB", 4, (outs), (ins imm_i8_w8:$src, mem_1:$dst),
    "sub.b\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-9} = 0b11110110000000001;
  let Inst{8-7} = 0b00;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_imm8_ea_W : BedrockForm<"SUB", 4, (outs), (ins imm_i8_w16:$src, mem_2:$dst),
    "sub.w\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-9} = 0b11110110000000001;
  let Inst{8-7} = 0b01;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_imm8_ea_L : BedrockForm<"SUB", 4, (outs), (ins imm_i8_w32:$src, mem_4:$dst),
    "sub.l\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-9} = 0b11110110000000001;
  let Inst{8-7} = 0b10;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_imm8_ea_Q : BedrockForm<"SUB", 4, (outs), (ins imm_i8_w64:$src, mem_8:$dst),
    "sub.q\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-9} = 0b11110110000000001;
  let Inst{8-7} = 0b11;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_imm_reg_B_I8 : BedrockForm<"SUB", 5, (outs GPR64:$dst), (ins imm_i8_w8:$src, GPR64:$dst_in),
    "sub.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000010;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_imm_reg_B_I16 : BedrockForm<"SUB", 5, (outs GPR64:$dst), (ins imm_i16_w8:$src, GPR64:$dst_in),
    "sub.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000010;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_imm_reg_B_I32 : BedrockForm<"SUB", 5, (outs GPR64:$dst), (ins imm_i32_w8:$src, GPR64:$dst_in),
    "sub.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000010;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_imm_reg_B_I64 : BedrockForm<"SUB", 5, (outs GPR64:$dst), (ins imm_i64_w8:$src, GPR64:$dst_in),
    "sub.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000010;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_imm_reg_W_I8 : BedrockForm<"SUB", 5, (outs GPR64:$dst), (ins imm_i8_w16:$src, GPR64:$dst_in),
    "sub.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000010;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_imm_reg_W_I16 : BedrockForm<"SUB", 5, (outs GPR64:$dst), (ins imm_i16_w16:$src, GPR64:$dst_in),
    "sub.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000010;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_imm_reg_W_I32 : BedrockForm<"SUB", 5, (outs GPR64:$dst), (ins imm_i32_w16:$src, GPR64:$dst_in),
    "sub.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000010;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_imm_reg_W_I64 : BedrockForm<"SUB", 5, (outs GPR64:$dst), (ins imm_i64_w16:$src, GPR64:$dst_in),
    "sub.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000010;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_imm_reg_L_I8 : BedrockForm<"SUB", 5, (outs GPR64:$dst), (ins imm_i8_w32:$src, GPR64:$dst_in),
    "sub.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000010;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_imm_reg_L_I16 : BedrockForm<"SUB", 5, (outs GPR64:$dst), (ins imm_i16_w32:$src, GPR64:$dst_in),
    "sub.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000010;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_imm_reg_L_I32 : BedrockForm<"SUB", 5, (outs GPR64:$dst), (ins imm_i32_w32:$src, GPR64:$dst_in),
    "sub.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000010;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_imm_reg_L_I64 : BedrockForm<"SUB", 5, (outs GPR64:$dst), (ins imm_i64_w32:$src, GPR64:$dst_in),
    "sub.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000010;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_imm_reg_Q_I8 : BedrockForm<"SUB", 5, (outs GPR64:$dst), (ins imm_i8_w64:$src, GPR64:$dst_in),
    "sub.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000010;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_imm_reg_Q_I16 : BedrockForm<"SUB", 5, (outs GPR64:$dst), (ins imm_i16_w64:$src, GPR64:$dst_in),
    "sub.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000010;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_imm_reg_Q_I32 : BedrockForm<"SUB", 5, (outs GPR64:$dst), (ins imm_i32_w64:$src, GPR64:$dst_in),
    "sub.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000010;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_imm_reg_Q_I64 : BedrockForm<"SUB", 5, (outs GPR64:$dst), (ins imm_i64_w64:$src, GPR64:$dst_in),
    "sub.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000010;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_reg_ea_B : BedrockForm<"SUB", 3, (outs), (ins GPR64:$src, mem_1:$dst),
    "sub.b\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b00010;
  let Inst{12-11} = 0b00;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_reg_ea_W : BedrockForm<"SUB", 3, (outs), (ins GPR64:$src, mem_2:$dst),
    "sub.w\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b00010;
  let Inst{12-11} = 0b01;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_reg_ea_L : BedrockForm<"SUB", 3, (outs), (ins GPR64:$src, mem_4:$dst),
    "sub.l\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b00010;
  let Inst{12-11} = 0b10;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_reg_ea_Q : BedrockForm<"SUB", 3, (outs), (ins GPR64:$src, mem_8:$dst),
    "sub.q\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b00010;
  let Inst{12-11} = 0b11;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_reg_reg_L : BedrockForm<"SUB", 2, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "sub.l\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{15-9} = 0b1000010;
  let Inst{8} = 0b0;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_reg_reg_Q : BedrockForm<"SUB", 2, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "sub.q\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{15-9} = 0b1000010;
  let Inst{8} = 0b1;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_sp_dec8 : BedrockForm<"SUB", 1, (outs), (ins),
    "sub.q\t8, sp", ""> {
  let Inst{7-0} = 0b00001111;
  let Defs = [SP];
  let Uses = [SP];
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_sp_imm_I16 : BedrockForm<"SUB", 3, (outs), (ins imm_i16_w64:$src),
    "sub.q\t$src, sp", ""> {
  bits<0> src;
  let Inst{23-22} = 0b11;
  let Inst{17-1} = 0b11101111000000100;
  let Inst{0} = 0b0;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let Defs = [SP];
  let Uses = [SP];
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_sp_imm_I32 : BedrockForm<"SUB", 3, (outs), (ins imm_i32_w64:$src),
    "sub.q\t$src, sp", ""> {
  bits<0> src;
  let Inst{23-22} = 0b11;
  let Inst{17-1} = 0b11101111000000100;
  let Inst{0} = 0b1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let Defs = [SP];
  let Uses = [SP];
  let RepeatBody = RepeatBody_REPcc;
}

def SUB_sp_imm8 : BedrockForm<"SUB", 2, (outs), (ins uimm8_nonzero:$src),
    "sub.q\t$src, sp", ""> {
  bits<8> src;
  let Inst{15-8} = 0b10100101;
  let Inst{7-0} = src{7-0};
  let Defs = [SP];
  let Uses = [SP];
  let RepeatBody = RepeatBody_REPcc;
}

def SWPTA_reg_reg : BedrockForm<"SWPTA", 3, (outs), (ins GPR64:$page_table, GPR64:$context),
    "swpta\t$page_table, $context", ""> {
  bits<4> page_table;
  bits<4> context;
  let Inst{23-22} = 0b11;
  let Inst{17-8} = 0b1100000110;
  let Inst{7-4} = page_table{3-0};
  let Inst{3-0} = context{3-0};
  let hasSideEffects = 1;
}

def SWPT_reg : BedrockForm<"SWPT", 3, (outs), (ins GPR64:$src),
    "swpt\t$src", ""> {
  bits<4> src;
  let Inst{23-22} = 0b11;
  let Inst{17-4} = 0b11101101001001;
  let Inst{3-0} = src{3-0};
  let hasSideEffects = 1;
}

def SYNCCACHE_ea : BedrockForm<"SYNCCACHE", 3, (outs), (ins mem_1:$address),
    "synccache\t$address", ""> {
  bits<7> address;
  let Inst{23-22} = 0b11;
  let Inst{17-7} = 0b11101010000;
  let Inst{6-0} = address{6-0};
  let EALow = 0;
  let hasSideEffects = 1;
}

def SYSCALL_syscall : BedrockForm<"SYSCALL", 1, (outs), (ins),
    "syscall", ""> {
  let Inst{7-0} = 0b00000101;
  let hasSideEffects = 1;
}

def TARM_reg_reg : BedrockForm<"TARM", 3, (outs), (ins GPR64:$deadline, GPR64:$identity),
    "tarm\t$deadline, $identity", ""> {
  bits<4> deadline;
  bits<4> identity;
  let Inst{23-22} = 0b11;
  let Inst{17-8} = 0b1100000100;
  let Inst{7-4} = deadline{3-0};
  let Inst{3-0} = identity{3-0};
  let hasSideEffects = 1;
}

def TCANCEL_tcancel : BedrockForm<"TCANCEL", 2, (outs), (ins),
    "tcancel", ""> {
  let Inst{15-0} = 0b1010111000000010;
  let hasSideEffects = 1;
}

def TESTJcc_regs_B_I8 : BedrockForm<"TESTJcc", 4, (outs), (ins cc_fffc:$cc, GPR64:$rhs, GPR64:$lhs, rel_i8:$target),
    "testj${cc}.b\t$rhs, $lhs, $target", ""> {
  bits<4> cc;
  bits<4> rhs;
  bits<4> lhs;
  bits<0> target;
  let Inst{31-30} = 0b11;
  let Inst{25-15} = 0b11110100001;
  let Inst{14} = 0b0;
  let Inst{13-12} = 0b00;
  let Inst{11-8} = cc{3-0};
  let Inst{7-4} = rhs{3-0};
  let Inst{3-0} = lhs{3-0};
  let Payload0 = 3;
  let Payload0Bytes = 1;
  let isBranch = 1;
  let isTerminator = 1;
}

def TESTJcc_regs_B_I16 : BedrockForm<"TESTJcc", 4, (outs), (ins cc_fffc:$cc, GPR64:$rhs, GPR64:$lhs, rel_i16:$target),
    "testj${cc}.b\t$rhs, $lhs, $target", ""> {
  bits<4> cc;
  bits<4> rhs;
  bits<4> lhs;
  bits<0> target;
  let Inst{31-30} = 0b11;
  let Inst{25-15} = 0b11110100001;
  let Inst{14} = 0b1;
  let Inst{13-12} = 0b00;
  let Inst{11-8} = cc{3-0};
  let Inst{7-4} = rhs{3-0};
  let Inst{3-0} = lhs{3-0};
  let Payload0 = 3;
  let Payload0Bytes = 2;
  let isBranch = 1;
  let isTerminator = 1;
}

def TESTJcc_regs_W_I8 : BedrockForm<"TESTJcc", 4, (outs), (ins cc_fffc:$cc, GPR64:$rhs, GPR64:$lhs, rel_i8:$target),
    "testj${cc}.w\t$rhs, $lhs, $target", ""> {
  bits<4> cc;
  bits<4> rhs;
  bits<4> lhs;
  bits<0> target;
  let Inst{31-30} = 0b11;
  let Inst{25-15} = 0b11110100001;
  let Inst{14} = 0b0;
  let Inst{13-12} = 0b01;
  let Inst{11-8} = cc{3-0};
  let Inst{7-4} = rhs{3-0};
  let Inst{3-0} = lhs{3-0};
  let Payload0 = 3;
  let Payload0Bytes = 1;
  let isBranch = 1;
  let isTerminator = 1;
}

def TESTJcc_regs_W_I16 : BedrockForm<"TESTJcc", 4, (outs), (ins cc_fffc:$cc, GPR64:$rhs, GPR64:$lhs, rel_i16:$target),
    "testj${cc}.w\t$rhs, $lhs, $target", ""> {
  bits<4> cc;
  bits<4> rhs;
  bits<4> lhs;
  bits<0> target;
  let Inst{31-30} = 0b11;
  let Inst{25-15} = 0b11110100001;
  let Inst{14} = 0b1;
  let Inst{13-12} = 0b01;
  let Inst{11-8} = cc{3-0};
  let Inst{7-4} = rhs{3-0};
  let Inst{3-0} = lhs{3-0};
  let Payload0 = 3;
  let Payload0Bytes = 2;
  let isBranch = 1;
  let isTerminator = 1;
}

def TESTJcc_regs_L_I8 : BedrockForm<"TESTJcc", 4, (outs), (ins cc_fffc:$cc, GPR64:$rhs, GPR64:$lhs, rel_i8:$target),
    "testj${cc}.l\t$rhs, $lhs, $target", ""> {
  bits<4> cc;
  bits<4> rhs;
  bits<4> lhs;
  bits<0> target;
  let Inst{31-30} = 0b11;
  let Inst{25-15} = 0b11110100001;
  let Inst{14} = 0b0;
  let Inst{13-12} = 0b10;
  let Inst{11-8} = cc{3-0};
  let Inst{7-4} = rhs{3-0};
  let Inst{3-0} = lhs{3-0};
  let Payload0 = 3;
  let Payload0Bytes = 1;
  let isBranch = 1;
  let isTerminator = 1;
}

def TESTJcc_regs_L_I16 : BedrockForm<"TESTJcc", 4, (outs), (ins cc_fffc:$cc, GPR64:$rhs, GPR64:$lhs, rel_i16:$target),
    "testj${cc}.l\t$rhs, $lhs, $target", ""> {
  bits<4> cc;
  bits<4> rhs;
  bits<4> lhs;
  bits<0> target;
  let Inst{31-30} = 0b11;
  let Inst{25-15} = 0b11110100001;
  let Inst{14} = 0b1;
  let Inst{13-12} = 0b10;
  let Inst{11-8} = cc{3-0};
  let Inst{7-4} = rhs{3-0};
  let Inst{3-0} = lhs{3-0};
  let Payload0 = 3;
  let Payload0Bytes = 2;
  let isBranch = 1;
  let isTerminator = 1;
}

def TESTJcc_regs_Q_I8 : BedrockForm<"TESTJcc", 4, (outs), (ins cc_fffc:$cc, GPR64:$rhs, GPR64:$lhs, rel_i8:$target),
    "testj${cc}.q\t$rhs, $lhs, $target", ""> {
  bits<4> cc;
  bits<4> rhs;
  bits<4> lhs;
  bits<0> target;
  let Inst{31-30} = 0b11;
  let Inst{25-15} = 0b11110100001;
  let Inst{14} = 0b0;
  let Inst{13-12} = 0b11;
  let Inst{11-8} = cc{3-0};
  let Inst{7-4} = rhs{3-0};
  let Inst{3-0} = lhs{3-0};
  let Payload0 = 3;
  let Payload0Bytes = 1;
  let isBranch = 1;
  let isTerminator = 1;
}

def TESTJcc_regs_Q_I16 : BedrockForm<"TESTJcc", 4, (outs), (ins cc_fffc:$cc, GPR64:$rhs, GPR64:$lhs, rel_i16:$target),
    "testj${cc}.q\t$rhs, $lhs, $target", ""> {
  bits<4> cc;
  bits<4> rhs;
  bits<4> lhs;
  bits<0> target;
  let Inst{31-30} = 0b11;
  let Inst{25-15} = 0b11110100001;
  let Inst{14} = 0b1;
  let Inst{13-12} = 0b11;
  let Inst{11-8} = cc{3-0};
  let Inst{7-4} = rhs{3-0};
  let Inst{3-0} = lhs{3-0};
  let Payload0 = 3;
  let Payload0Bytes = 2;
  let isBranch = 1;
  let isTerminator = 1;
}

def TEST_ea_reg_B : BedrockForm<"TEST", 3, (outs), (ins mem_1:$rhs, GPR64:$lhs),
    "test.b\t$rhs, $lhs", ""> {
  bits<7> rhs;
  bits<4> lhs;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b01111;
  let Inst{12-11} = 0b00;
  let Inst{10-7} = lhs{3-0};
  let Inst{6-0} = rhs{6-0};
  let EALow = 0;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_ea_reg_W : BedrockForm<"TEST", 3, (outs), (ins mem_2:$rhs, GPR64:$lhs),
    "test.w\t$rhs, $lhs", ""> {
  bits<7> rhs;
  bits<4> lhs;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b01111;
  let Inst{12-11} = 0b01;
  let Inst{10-7} = lhs{3-0};
  let Inst{6-0} = rhs{6-0};
  let EALow = 0;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_ea_reg_L : BedrockForm<"TEST", 3, (outs), (ins mem_4:$rhs, GPR64:$lhs),
    "test.l\t$rhs, $lhs", ""> {
  bits<7> rhs;
  bits<4> lhs;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b01111;
  let Inst{12-11} = 0b10;
  let Inst{10-7} = lhs{3-0};
  let Inst{6-0} = rhs{6-0};
  let EALow = 0;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_ea_reg_Q : BedrockForm<"TEST", 3, (outs), (ins mem_8:$rhs, GPR64:$lhs),
    "test.q\t$rhs, $lhs", ""> {
  bits<7> rhs;
  bits<4> lhs;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b01111;
  let Inst{12-11} = 0b11;
  let Inst{10-7} = lhs{3-0};
  let Inst{6-0} = rhs{6-0};
  let EALow = 0;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_imm_reg_B_I8 : BedrockForm<"TEST", 5, (outs), (ins imm_i8_w8:$rhs, GPR64:$lhs),
    "test.b\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<4> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000100;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = lhs{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_imm_reg_B_I16 : BedrockForm<"TEST", 5, (outs), (ins imm_i16_w8:$rhs, GPR64:$lhs),
    "test.b\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<4> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000100;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = lhs{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_imm_reg_B_I32 : BedrockForm<"TEST", 5, (outs), (ins imm_i32_w8:$rhs, GPR64:$lhs),
    "test.b\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<4> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000100;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = lhs{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_imm_reg_B_I64 : BedrockForm<"TEST", 5, (outs), (ins imm_i64_w8:$rhs, GPR64:$lhs),
    "test.b\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<4> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000100;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = lhs{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 0;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_imm_reg_W_I8 : BedrockForm<"TEST", 5, (outs), (ins imm_i8_w16:$rhs, GPR64:$lhs),
    "test.w\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<4> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000100;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = lhs{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_imm_reg_W_I16 : BedrockForm<"TEST", 5, (outs), (ins imm_i16_w16:$rhs, GPR64:$lhs),
    "test.w\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<4> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000100;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = lhs{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_imm_reg_W_I32 : BedrockForm<"TEST", 5, (outs), (ins imm_i32_w16:$rhs, GPR64:$lhs),
    "test.w\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<4> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000100;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = lhs{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_imm_reg_W_I64 : BedrockForm<"TEST", 5, (outs), (ins imm_i64_w16:$rhs, GPR64:$lhs),
    "test.w\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<4> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000100;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = lhs{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 0;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_imm_reg_L_I8 : BedrockForm<"TEST", 5, (outs), (ins imm_i8_w32:$rhs, GPR64:$lhs),
    "test.l\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<4> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000100;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = lhs{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_imm_reg_L_I16 : BedrockForm<"TEST", 5, (outs), (ins imm_i16_w32:$rhs, GPR64:$lhs),
    "test.l\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<4> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000100;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = lhs{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_imm_reg_L_I32 : BedrockForm<"TEST", 5, (outs), (ins imm_i32_w32:$rhs, GPR64:$lhs),
    "test.l\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<4> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000100;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = lhs{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_imm_reg_L_I64 : BedrockForm<"TEST", 5, (outs), (ins imm_i64_w32:$rhs, GPR64:$lhs),
    "test.l\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<4> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000100;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = lhs{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 0;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_imm_reg_Q_I8 : BedrockForm<"TEST", 5, (outs), (ins imm_i8_w64:$rhs, GPR64:$lhs),
    "test.q\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<4> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000100;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = lhs{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_imm_reg_Q_I16 : BedrockForm<"TEST", 5, (outs), (ins imm_i16_w64:$rhs, GPR64:$lhs),
    "test.q\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<4> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000100;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = lhs{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_imm_reg_Q_I32 : BedrockForm<"TEST", 5, (outs), (ins imm_i32_w64:$rhs, GPR64:$lhs),
    "test.q\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<4> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000100;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = lhs{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_imm_reg_Q_I64 : BedrockForm<"TEST", 5, (outs), (ins imm_i64_w64:$rhs, GPR64:$lhs),
    "test.q\t$rhs, $lhs", ""> {
  bits<0> rhs;
  bits<4> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000100;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = lhs{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 0;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_reg_ea_B : BedrockForm<"TEST", 4, (outs), (ins GPR64:$rhs, mem_1:$lhs),
    "test.b\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<7> lhs;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001111;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b010;
  let Inst{10-7} = rhs{3-0};
  let Inst{6-0} = lhs{6-0};
  let EALow = 1;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_reg_ea_W : BedrockForm<"TEST", 4, (outs), (ins GPR64:$rhs, mem_2:$lhs),
    "test.w\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<7> lhs;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001111;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b010;
  let Inst{10-7} = rhs{3-0};
  let Inst{6-0} = lhs{6-0};
  let EALow = 1;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_reg_ea_L : BedrockForm<"TEST", 4, (outs), (ins GPR64:$rhs, mem_4:$lhs),
    "test.l\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<7> lhs;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001111;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b010;
  let Inst{10-7} = rhs{3-0};
  let Inst{6-0} = lhs{6-0};
  let EALow = 1;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_reg_ea_Q : BedrockForm<"TEST", 4, (outs), (ins GPR64:$rhs, mem_8:$lhs),
    "test.q\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<7> lhs;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001111;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b010;
  let Inst{10-7} = rhs{3-0};
  let Inst{6-0} = lhs{6-0};
  let EALow = 1;
  let Defs = [FLAGS];
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_reg_imm_B_I8 : BedrockForm<"TEST", 5, (outs), (ins GPR64:$rhs, imm_i8_w8:$lhs),
    "test.b\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000011;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = rhs{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_reg_imm_B_I16 : BedrockForm<"TEST", 5, (outs), (ins GPR64:$rhs, imm_i16_w8:$lhs),
    "test.b\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000011;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = rhs{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_reg_imm_B_I32 : BedrockForm<"TEST", 5, (outs), (ins GPR64:$rhs, imm_i32_w8:$lhs),
    "test.b\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000011;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = rhs{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_reg_imm_B_I64 : BedrockForm<"TEST", 5, (outs), (ins GPR64:$rhs, imm_i64_w8:$lhs),
    "test.b\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000011;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = rhs{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_reg_imm_W_I8 : BedrockForm<"TEST", 5, (outs), (ins GPR64:$rhs, imm_i8_w16:$lhs),
    "test.w\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000011;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = rhs{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_reg_imm_W_I16 : BedrockForm<"TEST", 5, (outs), (ins GPR64:$rhs, imm_i16_w16:$lhs),
    "test.w\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000011;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = rhs{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_reg_imm_W_I32 : BedrockForm<"TEST", 5, (outs), (ins GPR64:$rhs, imm_i32_w16:$lhs),
    "test.w\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000011;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = rhs{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_reg_imm_W_I64 : BedrockForm<"TEST", 5, (outs), (ins GPR64:$rhs, imm_i64_w16:$lhs),
    "test.w\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000011;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = rhs{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_reg_imm_L_I8 : BedrockForm<"TEST", 5, (outs), (ins GPR64:$rhs, imm_i8_w32:$lhs),
    "test.l\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000011;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = rhs{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_reg_imm_L_I16 : BedrockForm<"TEST", 5, (outs), (ins GPR64:$rhs, imm_i16_w32:$lhs),
    "test.l\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000011;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = rhs{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_reg_imm_L_I32 : BedrockForm<"TEST", 5, (outs), (ins GPR64:$rhs, imm_i32_w32:$lhs),
    "test.l\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000011;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = rhs{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_reg_imm_L_I64 : BedrockForm<"TEST", 5, (outs), (ins GPR64:$rhs, imm_i64_w32:$lhs),
    "test.l\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000011;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = rhs{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_reg_imm_Q_I8 : BedrockForm<"TEST", 5, (outs), (ins GPR64:$rhs, imm_i8_w64:$lhs),
    "test.q\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000011;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = rhs{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_reg_imm_Q_I16 : BedrockForm<"TEST", 5, (outs), (ins GPR64:$rhs, imm_i16_w64:$lhs),
    "test.q\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000011;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = rhs{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_reg_imm_Q_I32 : BedrockForm<"TEST", 5, (outs), (ins GPR64:$rhs, imm_i32_w64:$lhs),
    "test.q\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000011;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = rhs{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_reg_imm_Q_I64 : BedrockForm<"TEST", 5, (outs), (ins GPR64:$rhs, imm_i64_w64:$lhs),
    "test.q\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<0> lhs;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000011;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = rhs{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_reg_reg_L : BedrockForm<"TEST", 2, (outs), (ins GPR64:$rhs, GPR64:$lhs),
    "test.l\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<4> lhs;
  let Inst{15-9} = 0b1000111;
  let Inst{8} = 0b0;
  let Inst{7-4} = rhs{3-0};
  let Inst{3-0} = lhs{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def TEST_reg_reg_Q : BedrockForm<"TEST", 2, (outs), (ins GPR64:$rhs, GPR64:$lhs),
    "test.q\t$rhs, $lhs", ""> {
  bits<4> rhs;
  bits<4> lhs;
  let Inst{15-9} = 0b1000111;
  let Inst{8} = 0b1;
  let Inst{7-4} = rhs{3-0};
  let Inst{3-0} = lhs{3-0};
  let Defs = [FLAGS];
  let RepeatBody = RepeatBody_REPcc;
}

def TRACE_imm16 : BedrockForm<"TRACE", 3, (outs), (ins uimm_i16:$marker),
    "trace\t$marker", ""> {
  bits<0> marker;
  let Inst{23-22} = 0b11;
  let Inst{17-0} = 0b111011110000001010;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let hasSideEffects = 1;
}

def VTOP_reg_reg : BedrockForm<"VTOP", 3, (outs GPR64:$dst), (ins GPR64:$src),
    "vtop\t$src, $dst", ""> {
  bits<4> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-8} = 0b1100000111;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let Defs = [FLAGS];
  let hasSideEffects = 1;
}

def WFENCE_none : BedrockForm<"WFENCE", 1, (outs), (ins),
    "wfence", ""> {
  let Inst{7-0} = 0b00001011;
  let hasSideEffects = 1;
}

def WRBKDCACHE_ea : BedrockForm<"WRBKDCACHE", 3, (outs), (ins mem_1:$address),
    "wrbkdcache\t$address", ""> {
  bits<7> address;
  let Inst{23-22} = 0b11;
  let Inst{17-7} = 0b11101010001;
  let Inst{6-0} = address{6-0};
  let EALow = 0;
  let hasSideEffects = 1;
}

def WRCR_reg_selector : BedrockForm<"WRCR", 5, (outs), (ins GPR64:$src, selector16:$dst),
    "wrcr\t$src, $dst", ""> {
  bits<4> src;
  bits<16> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-20} = 0b11111100000100;
  let Inst{19-4} = dst{15-0};
  let Inst{3-0} = src{3-0};
  let hasSideEffects = 1;
}

def WRFLAGS_reg : BedrockForm<"WRFLAGS", 3, (outs), (ins GPR64:$src),
    "wrflags\t$src", ""> {
  bits<4> src;
  let Inst{23-22} = 0b11;
  let Inst{17-4} = 0b11101101001100;
  let Inst{3-0} = src{3-0};
  let Defs = [FLAGS];
}

def WRSEG_reg : BedrockForm<"WRSEG", 3, (outs SREG:$dst), (ins GPR64:$src),
    "wrseg\t$src, $dst", ""> {
  bits<4> src;
  bits<3> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-7} = 0b11101111110;
  let Inst{6-4} = dst{2-0};
  let Inst{3-0} = src{3-0};
  let hasSideEffects = 1;
}

def WRSTATUS_reg : BedrockForm<"WRSTATUS", 3, (outs), (ins GPR64:$src),
    "wrstatus\t$src", ""> {
  bits<4> src;
  let Inst{23-22} = 0b11;
  let Inst{17-4} = 0b11101101010010;
  let Inst{3-0} = src{3-0};
  let hasSideEffects = 1;
}

def XCHG_ea_reg_B : BedrockForm<"XCHG", 4, (outs GPR64:$second), (ins mem_1:$first, GPR64:$second_in),
    "xchg.b\t$first, $second", "$second = $second_in"> {
  bits<7> first;
  bits<4> second;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001000;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b001;
  let Inst{10-7} = second{3-0};
  let Inst{6-0} = first{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REP;
}

def XCHG_ea_reg_W : BedrockForm<"XCHG", 4, (outs GPR64:$second), (ins mem_2:$first, GPR64:$second_in),
    "xchg.w\t$first, $second", "$second = $second_in"> {
  bits<7> first;
  bits<4> second;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001000;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b001;
  let Inst{10-7} = second{3-0};
  let Inst{6-0} = first{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REP;
}

def XCHG_ea_reg_L : BedrockForm<"XCHG", 4, (outs GPR64:$second), (ins mem_4:$first, GPR64:$second_in),
    "xchg.l\t$first, $second", "$second = $second_in"> {
  bits<7> first;
  bits<4> second;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001000;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b001;
  let Inst{10-7} = second{3-0};
  let Inst{6-0} = first{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REP;
}

def XCHG_ea_reg_Q : BedrockForm<"XCHG", 4, (outs GPR64:$second), (ins mem_8:$first, GPR64:$second_in),
    "xchg.q\t$first, $second", "$second = $second_in"> {
  bits<7> first;
  bits<4> second;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001000;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b001;
  let Inst{10-7} = second{3-0};
  let Inst{6-0} = first{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REP;
}

def XCHG_reg_ea_B : BedrockForm<"XCHG", 4, (outs GPR64:$first), (ins GPR64:$first_in, mem_1:$second),
    "xchg.b\t$first, $second", "$first = $first_in"> {
  bits<4> first;
  bits<7> second;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001111;
  let Inst{15-14} = 0b00;
  let Inst{13-11} = 0b011;
  let Inst{10-7} = first{3-0};
  let Inst{6-0} = second{6-0};
  let EALow = 2;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REP;
}

def XCHG_reg_ea_W : BedrockForm<"XCHG", 4, (outs GPR64:$first), (ins GPR64:$first_in, mem_2:$second),
    "xchg.w\t$first, $second", "$first = $first_in"> {
  bits<4> first;
  bits<7> second;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001111;
  let Inst{15-14} = 0b01;
  let Inst{13-11} = 0b011;
  let Inst{10-7} = first{3-0};
  let Inst{6-0} = second{6-0};
  let EALow = 2;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REP;
}

def XCHG_reg_ea_L : BedrockForm<"XCHG", 4, (outs GPR64:$first), (ins GPR64:$first_in, mem_4:$second),
    "xchg.l\t$first, $second", "$first = $first_in"> {
  bits<4> first;
  bits<7> second;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001111;
  let Inst{15-14} = 0b10;
  let Inst{13-11} = 0b011;
  let Inst{10-7} = first{3-0};
  let Inst{6-0} = second{6-0};
  let EALow = 2;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REP;
}

def XCHG_reg_ea_Q : BedrockForm<"XCHG", 4, (outs GPR64:$first), (ins GPR64:$first_in, mem_8:$second),
    "xchg.q\t$first, $second", "$first = $first_in"> {
  bits<4> first;
  bits<7> second;
  let Inst{31-30} = 0b11;
  let Inst{25-16} = 0b1111001111;
  let Inst{15-14} = 0b11;
  let Inst{13-11} = 0b011;
  let Inst{10-7} = first{3-0};
  let Inst{6-0} = second{6-0};
  let EALow = 2;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REP;
}

def XCHG_reg_reg_L : BedrockForm<"XCHG", 2, (outs GPR64:$first, GPR64:$second), (ins GPR64:$first_in, GPR64:$second_in),
    "xchg.l\t$first, $second", "$first = $first_in, $second = $second_in"> {
  bits<4> first;
  bits<4> second;
  let Inst{15-9} = 0b1001000;
  let Inst{8} = 0b0;
  let Inst{7-4} = first{3-0};
  let Inst{3-0} = second{3-0};
  let RepeatBody = RepeatBody_REP;
}

def XCHG_reg_reg_Q : BedrockForm<"XCHG", 2, (outs GPR64:$first, GPR64:$second), (ins GPR64:$first_in, GPR64:$second_in),
    "xchg.q\t$first, $second", "$first = $first_in, $second = $second_in"> {
  bits<4> first;
  bits<4> second;
  let Inst{15-9} = 0b1001000;
  let Inst{8} = 0b1;
  let Inst{7-4} = first{3-0};
  let Inst{3-0} = second{3-0};
  let RepeatBody = RepeatBody_REP;
}

def XOR_ea_reg_B : BedrockForm<"XOR", 3, (outs GPR64:$dst), (ins mem_1:$src, GPR64:$dst_in),
    "xor.b\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b01110;
  let Inst{12-11} = 0b00;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def XOR_ea_reg_W : BedrockForm<"XOR", 3, (outs GPR64:$dst), (ins mem_2:$src, GPR64:$dst_in),
    "xor.w\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b01110;
  let Inst{12-11} = 0b01;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def XOR_ea_reg_L : BedrockForm<"XOR", 3, (outs GPR64:$dst), (ins mem_4:$src, GPR64:$dst_in),
    "xor.l\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b01110;
  let Inst{12-11} = 0b10;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def XOR_ea_reg_Q : BedrockForm<"XOR", 3, (outs GPR64:$dst), (ins mem_8:$src, GPR64:$dst_in),
    "xor.q\t$src, $dst", "$dst = $dst_in"> {
  bits<7> src;
  bits<4> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b01110;
  let Inst{12-11} = 0b11;
  let Inst{10-7} = dst{3-0};
  let Inst{6-0} = src{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def XOR_imm16_ea_W : BedrockForm<"XOR", 4, (outs), (ins imm_i16_w16:$src, mem_2:$dst),
    "xor.w\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-9} = 0b11110110000000101;
  let Inst{8-7} = 0b01;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def XOR_imm16_ea_L : BedrockForm<"XOR", 4, (outs), (ins imm_i16_w32:$src, mem_4:$dst),
    "xor.l\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-9} = 0b11110110000000101;
  let Inst{8-7} = 0b10;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def XOR_imm16_ea_Q : BedrockForm<"XOR", 4, (outs), (ins imm_i16_w64:$src, mem_8:$dst),
    "xor.q\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-9} = 0b11110110000000101;
  let Inst{8-7} = 0b11;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 2;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def XOR_imm32_ea_L : BedrockForm<"XOR", 4, (outs), (ins imm_i32_w32:$src, mem_4:$dst),
    "xor.l\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-8} = 0b111101100000001100;
  let Inst{7} = 0b0;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def XOR_imm32_ea_Q : BedrockForm<"XOR", 4, (outs), (ins imm_i32_w64:$src, mem_8:$dst),
    "xor.q\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-8} = 0b111101100000001100;
  let Inst{7} = 0b1;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 4;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def XOR_imm64_ea : BedrockForm<"XOR", 3, (outs), (ins imm_i64_w64:$src, mem_8:$dst),
    "xor.q\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-7} = 0b11101010010;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 8;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def XOR_imm8_ea_B : BedrockForm<"XOR", 4, (outs), (ins imm_i8_w8:$src, mem_1:$dst),
    "xor.b\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-9} = 0b11110110000000100;
  let Inst{8-7} = 0b00;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def XOR_imm8_ea_W : BedrockForm<"XOR", 4, (outs), (ins imm_i8_w16:$src, mem_2:$dst),
    "xor.w\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-9} = 0b11110110000000100;
  let Inst{8-7} = 0b01;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def XOR_imm8_ea_L : BedrockForm<"XOR", 4, (outs), (ins imm_i8_w32:$src, mem_4:$dst),
    "xor.l\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-9} = 0b11110110000000100;
  let Inst{8-7} = 0b10;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def XOR_imm8_ea_Q : BedrockForm<"XOR", 4, (outs), (ins imm_i8_w64:$src, mem_8:$dst),
    "xor.q\t$src, $dst", ""> {
  bits<0> src;
  bits<7> dst;
  let Inst{31-30} = 0b11;
  let Inst{25-9} = 0b11110110000000100;
  let Inst{8-7} = 0b11;
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let Payload0 = 0;
  let Payload0Bytes = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def XOR_imm_reg_B_I8 : BedrockForm<"XOR", 5, (outs GPR64:$dst), (ins imm_i8_w8:$src, GPR64:$dst_in),
    "xor.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000101;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def XOR_imm_reg_B_I16 : BedrockForm<"XOR", 5, (outs GPR64:$dst), (ins imm_i16_w8:$src, GPR64:$dst_in),
    "xor.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000101;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def XOR_imm_reg_B_I32 : BedrockForm<"XOR", 5, (outs GPR64:$dst), (ins imm_i32_w8:$src, GPR64:$dst_in),
    "xor.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000101;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def XOR_imm_reg_B_I64 : BedrockForm<"XOR", 5, (outs GPR64:$dst), (ins imm_i64_w8:$src, GPR64:$dst_in),
    "xor.b\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000101;
  let Inst{7-6} = 0b00;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def XOR_imm_reg_W_I8 : BedrockForm<"XOR", 5, (outs GPR64:$dst), (ins imm_i8_w16:$src, GPR64:$dst_in),
    "xor.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000101;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def XOR_imm_reg_W_I16 : BedrockForm<"XOR", 5, (outs GPR64:$dst), (ins imm_i16_w16:$src, GPR64:$dst_in),
    "xor.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000101;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def XOR_imm_reg_W_I32 : BedrockForm<"XOR", 5, (outs GPR64:$dst), (ins imm_i32_w16:$src, GPR64:$dst_in),
    "xor.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000101;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def XOR_imm_reg_W_I64 : BedrockForm<"XOR", 5, (outs GPR64:$dst), (ins imm_i64_w16:$src, GPR64:$dst_in),
    "xor.w\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000101;
  let Inst{7-6} = 0b01;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def XOR_imm_reg_L_I8 : BedrockForm<"XOR", 5, (outs GPR64:$dst), (ins imm_i8_w32:$src, GPR64:$dst_in),
    "xor.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000101;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def XOR_imm_reg_L_I16 : BedrockForm<"XOR", 5, (outs GPR64:$dst), (ins imm_i16_w32:$src, GPR64:$dst_in),
    "xor.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000101;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def XOR_imm_reg_L_I32 : BedrockForm<"XOR", 5, (outs GPR64:$dst), (ins imm_i32_w32:$src, GPR64:$dst_in),
    "xor.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000101;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def XOR_imm_reg_L_I64 : BedrockForm<"XOR", 5, (outs GPR64:$dst), (ins imm_i64_w32:$src, GPR64:$dst_in),
    "xor.l\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000101;
  let Inst{7-6} = 0b10;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def XOR_imm_reg_Q_I8 : BedrockForm<"XOR", 5, (outs GPR64:$dst), (ins imm_i8_w64:$src, GPR64:$dst_in),
    "xor.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000101;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b00;
  let Payload0 = 1;
  let Payload0Bytes = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def XOR_imm_reg_Q_I16 : BedrockForm<"XOR", 5, (outs GPR64:$dst), (ins imm_i16_w64:$src, GPR64:$dst_in),
    "xor.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000101;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b01;
  let Payload0 = 1;
  let Payload0Bytes = 2;
  let RepeatBody = RepeatBody_REPcc;
}

def XOR_imm_reg_Q_I32 : BedrockForm<"XOR", 5, (outs GPR64:$dst), (ins imm_i32_w64:$src, GPR64:$dst_in),
    "xor.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000101;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b10;
  let Payload0 = 1;
  let Payload0Bytes = 4;
  let RepeatBody = RepeatBody_REPcc;
}

def XOR_imm_reg_Q_I64 : BedrockForm<"XOR", 5, (outs GPR64:$dst), (ins imm_i64_w64:$src, GPR64:$dst_in),
    "xor.q\t$src, $dst", "$dst = $dst_in"> {
  bits<0> src;
  bits<4> dst;
  let Inst{39-38} = 0b11;
  let Inst{33-8} = 0b11111101000000000101000101;
  let Inst{7-6} = 0b11;
  let Inst{5-2} = dst{3-0};
  let Inst{1-0} = 0b11;
  let Payload0 = 1;
  let Payload0Bytes = 8;
  let RepeatBody = RepeatBody_REPcc;
}

def XOR_reg_ea_B : BedrockForm<"XOR", 3, (outs), (ins GPR64:$src, mem_1:$dst),
    "xor.b\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b00110;
  let Inst{12-11} = 0b00;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def XOR_reg_ea_W : BedrockForm<"XOR", 3, (outs), (ins GPR64:$src, mem_2:$dst),
    "xor.w\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b00110;
  let Inst{12-11} = 0b01;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def XOR_reg_ea_L : BedrockForm<"XOR", 3, (outs), (ins GPR64:$src, mem_4:$dst),
    "xor.l\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b00110;
  let Inst{12-11} = 0b10;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def XOR_reg_ea_Q : BedrockForm<"XOR", 3, (outs), (ins GPR64:$src, mem_8:$dst),
    "xor.q\t$src, $dst", ""> {
  bits<4> src;
  bits<7> dst;
  let Inst{23-22} = 0b11;
  let Inst{17-13} = 0b00110;
  let Inst{12-11} = 0b11;
  let Inst{10-7} = src{3-0};
  let Inst{6-0} = dst{6-0};
  let EALow = 1;
  let mayLoad = 1;
  let mayStore = 1;
  let RepeatBody = RepeatBody_REPcc;
}

def XOR_reg_reg_L : BedrockForm<"XOR", 2, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "xor.l\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{15-9} = 0b1000110;
  let Inst{8} = 0b0;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def XOR_reg_reg_Q : BedrockForm<"XOR", 2, (outs GPR64:$dst), (ins GPR64:$src, GPR64:$dst_in),
    "xor.q\t$src, $dst", "$dst = $dst_in"> {
  bits<4> src;
  bits<4> dst;
  let Inst{15-9} = 0b1000110;
  let Inst{8} = 0b1;
  let Inst{7-4} = src{3-0};
  let Inst{3-0} = dst{3-0};
  let RepeatBody = RepeatBody_REPcc;
}

def YIELD_yield : BedrockForm<"YIELD", 1, (outs), (ins),
    "yield", ""> {
  let Inst{7-0} = 0b00001001;
  let hasSideEffects = 1;
}
