
module pipe_ex_mem import cpu_pkg::*; (
    input logic clk, input logic rst_,

    input logic [BW-1:0] alu_out,               output logic [BW-1:0] alu_out_s4,
    input logic atomic_s3,                      output logic atomic_s4,
    input logic wb_sel_mem_s3,                  output logic wb_sel_mem_s4,
    input logic check_link_s3,                  output logic check_link_s4,
    input logic dmem_wren_s3_,                  output logic dmem_wren_s4_,
    input logic rf_wren_s3_,                    output logic rf_wren_s4_,
    input logic [RF_ADDR_MSB:0] rf_waddr_s3,    output logic [RF_ADDR_MSB:0] rf_waddr_s4,
    input logic load_link_s3_,                  output logic load_link_s4_,
    input logic [BW-1:0] r2_data_s3,            output logic [BW-1:0] r2_data_s4,
    input logic [3:0] byte_en_s3,               output logic [3:0] byte_en_s4,
    input logic halt_s3,                        output logic halt_s4,
    input logic mtc0_en_s3,                     output logic mtc0_en_s4
);

always_ff @(posedge clk or negedge rst_) begin
    if(!rst_) begin

        alu_out_s4 <= (BW)'(1'b0);
        atomic_s4 <= 1'b0;
        wb_sel_mem_s4 <= 1'b0;
        check_link_s4 <= 1'b0;
        dmem_wren_s4_ <= 1'b1;
        rf_wren_s4_ <= 1'b1;
        rf_waddr_s4 <= (RF_ADDR_MSB+1)'(1'b0);
        load_link_s4_ <= 1'b1;
        r2_data_s4 <= (BW)'(1'b0);
        byte_en_s4 <= 4'hF;
        halt_s4 <= 1'b0;
        mtc0_en_s4 <= 1'b0;

    end else begin

        alu_out_s4 <= alu_out;
        atomic_s4 <= atomic_s3;
        wb_sel_mem_s4 <= wb_sel_mem_s3;
        check_link_s4 <= check_link_s3;
        dmem_wren_s4_ <= dmem_wren_s3_;
        rf_wren_s4_ <= rf_wren_s3_;
        rf_waddr_s4 <= rf_waddr_s3;
        load_link_s4_ <= load_link_s3_;
        r2_data_s4 <= r2_data_s3;
        byte_en_s4 <= byte_en_s3;
        halt_s4 <= halt_s3;
        mtc0_en_s4 <= mtc0_en_s3;

    end
end

endmodule
