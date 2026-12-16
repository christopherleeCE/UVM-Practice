`ifndef INSTR_REG_PARAMS
`define INSTR_REG_PARAMS

//params are the {opcode, funct} of each instruction
//num in comments indicates what gold#.s covers the test of the isntr
localparam ADD   = 12'h020; //1
localparam ADDI  = 12'h200; //1
localparam ADDIU = 12'h240; //1
localparam ADDU  = 12'h021; //1
localparam AND   = 12'h024; //1
localparam ANDI  = 12'h300; //1
localparam BEQ   = 12'h100; //3
localparam BNE   = 12'h140; //3
localparam LW    = 12'h8C0; //7
localparam NOR   = 12'h027; //2
localparam OR    = 12'h025; //2
localparam ORI   = 12'h340; //2
localparam SLL   = 12'h000; //2
localparam SRL   = 12'h002; //2 uses same opfunct encoding as ROTR (12)
localparam SW    = 12'hAC0; //7
localparam SUB   = 12'h022; //2
localparam SUBU  = 12'h023; //2
localparam SRA   = 12'h003; //2
localparam J     = 12'h080; //6
localparam JAL   = 12'h0C0; //6
localparam JR    = 12'h008; //6
localparam LBU   = 12'h900; //7
localparam LHU   = 12'h940; //7
localparam LL    = 12'hC00; //8
localparam LUI   = 12'h3C0; //8
localparam SB    = 12'hA00; //7
localparam SC    = 12'hE00; //8
localparam SH    = 12'hA40; //7
localparam SLT   = 12'h02A; //4 & 5
localparam SLTI  = 12'h280; //4 & 5
localparam SLTIU = 12'h2C0; //4 & 5
localparam SLTU  = 12'h02B; //4 & 5
localparam HALT  = 12'hFC0; //N/A
localparam BREV  = 12'h30;  //12
localparam XOR   = 12'h26;  //12
localparam XORI  = 12'h380; //12
localparam ROTR  = 12'h2;   //uses same opfunct encoding as SRL
localparam BSWP  = 12'h33;  //12
localparam MXC0  = 12'h400; //MTC0 and MFC0, use same opfunct encoding

`endif