
module pipe_id_ex import cpu_pkg::*; (
    input logic clk, input logic rst_,

    input logic atomic,                     output logic atomic_s3,
    input logic wb_sel_mem,                 output logic wb_sel_mem_s3,
    input logic check_link,                 output logic check_link_s3,
    input logic dmem_wren_,                 output logic dmem_wren_s3_,
    input logic rf_wren_,                   output logic rf_wren_s3_,
    input logic [RF_ADDR_MSB:0] rf_waddr,   output logic [RF_ADDR_MSB:0] rf_waddr_s3,
    input logic load_link_,                 output logic load_link_s3_,
    input logic [BW-1:0] r2_data,           output logic [BW-1:0] r2_data_s3,
    input logic [BW-1:0] r1_data,           output logic [BW-1:0] r1_data_s3,
    input logic use_imm,                    output logic use_imm_s3,
    input logic [BW-1:0] signed_imm,        output logic [BW-1:0] signed_imm_s3,
    input logic [SHAMT_BW-1:0] shamt,       output logic [SHAMT_BW-1:0] shamt_s3,
    input logic [ALU_OP_BW-1:0] alu_op,     output logic [ALU_OP_BW-1:0] alu_op_s3,
    input logic [3:0] byte_en,              output logic [3:0] byte_en_s3,
    input logic halt_s2,                    output logic halt_s3,
    input logic sign_ext_imm_en,            output logic signed_imm_en_s3,
    input logic [RF_ADDR_MSB:0] r1_addr,    output logic [RF_ADDR_MSB:0] r1_addr_s3,
    input logic [RF_ADDR_MSB:0] r2_addr,    output logic [RF_ADDR_MSB:0] r2_addr_s3,
    input logic mtc0_en,                    output logic mtc0_en_s3,

    input logic stall_pipe //only need here, idk its jank
);

always_ff @(posedge clk or negedge rst_) begin
    if(!rst_) begin

        atomic_s3 <= 1'b0;
        wb_sel_mem_s3 <= 1'b0;
        check_link_s3 <= 1'b0;
        dmem_wren_s3_ <= 1'b1;
        rf_wren_s3_ <= 1'b1;
        rf_waddr_s3 <= (RF_ADDR_MSB+1)'(1'b0);
        load_link_s3_ <= 1'b1;
        r2_data_s3 <= (BW)'(1'b0);
        r1_data_s3 <= (BW)'(1'b0);
        use_imm_s3 <= 1'b0;
        signed_imm_s3 <= (BW)'(1'b0);
        shamt_s3 <= (SHAMT_BW)'(1'b0);
        alu_op_s3 <= 4'h0; //ALU_PASS1, should prob be included in the params.vh
        byte_en_s3 <= 4'hF;
        halt_s3 <= 1'b0;
        signed_imm_en_s3 <= 1'b0;
        r1_addr_s3 <= (RF_ADDR_BW)'(1'b0);
        r2_addr_s3 <= (RF_ADDR_BW)'(1'b0);
        mtc0_en_s3 <= 1'b0;

    end else begin

        atomic_s3 <= atomic && !stall_pipe;
        wb_sel_mem_s3 <= wb_sel_mem && !stall_pipe;
        check_link_s3 <= check_link && !stall_pipe;
        dmem_wren_s3_ <= dmem_wren_ || stall_pipe;
        rf_wren_s3_ <= rf_wren_ || stall_pipe;
        rf_waddr_s3 <= rf_waddr;
        load_link_s3_ <= load_link_ || stall_pipe;
        r2_data_s3 <= r2_data;
        r1_data_s3 <= r1_data;
        use_imm_s3 <= use_imm;
        signed_imm_s3 <= signed_imm;
        shamt_s3 <= shamt;
        alu_op_s3 <= alu_op;
        byte_en_s3 <= byte_en;
        halt_s3 <= halt_s2;
        signed_imm_en_s3 <= sign_ext_imm_en;
        r1_addr_s3 <= r1_addr;
        r2_addr_s3 <= r2_addr;
        mtc0_en_s3 <= mtc0_en;

    end
end

endmodule
