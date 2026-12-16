
module alu import cpu_pkg::*; #(
    parameter BW        = 32,
    parameter ALU_OP_BW = 4,
    parameter SHAMT_BW  = 5
)(
    input logic [BW-1:0]        data1,
    input logic [BW-1:0]        data2,
    input logic [ALU_OP_BW-1:0] alu_op,
    input logic [SHAMT_BW-1:0]  shamt, //imm used for shift operations, why mips doesnt use half of imm i have, no idea fake evil ISA
    output logic [BW-1:0]       alu_out
);

    always_comb begin
        unique case(alu_op)
            ALU_PASS1 : alu_out = data1;
            ALU_ADD   : alu_out = data1 + data2;
            ALU_AND   : alu_out = data1 & data2;
            ALU_OR    : alu_out = data1 | data2;
            ALU_NOR   : alu_out = ~(data1 | data2);
            ALU_SUB   : alu_out = data1 - data2;
            ALU_LTS   : alu_out = $signed(data1) < $signed(data2);
            ALU_LTU   : alu_out = data1 < data2;
            ALU_SLL   : alu_out = data2 << shamt;
            ALU_SRL   : alu_out = data2 >> shamt;
            ALU_PASS2 : alu_out = data2;
            ALU_SRA   : alu_out = $signed(data2) >>> shamt;
            ALU_BREV  : alu_out = {<<{data2}}; //???
            ALU_XOR   : alu_out = data1 ^ data2;
            ALU_ROTR  : alu_out = (BW)'({data2, data2} >> shamt); //truncates to 32bits
            ALU_BSWP  : alu_out = {data2[7:0], data2[15:8], data2[23:16], data2[31:24]};
            default   : alu_out = (BW)'(0);

        endcase
    end
endmodule

