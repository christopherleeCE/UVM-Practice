
module pipe_mem_wb import cpu_pkg::*; (
    input logic clk, input logic rst_,

    input logic [BW-1:0] alu_out_s4,            output logic [BW-1:0] alu_out_s5,
    input logic atomic_s4,                      output logic atomic_s5,
    input logic [BW-1:0] dmem_rdata,            output logic [BW-1:0] dmem_rdata_s5,
    input logic link_wren_,                     output logic link_wren_s5_,
    input logic wb_sel_mem_s4,                  output logic wb_sel_mem_s5,
    input logic rf_wren_s4_,                    output logic rf_wren_s5_,
    input logic [RF_ADDR_MSB:0] rf_waddr_s4,    output logic [RF_ADDR_MSB:0] rf_waddr_s5,
    input logic [3:0] byte_en_s4,               output logic [3:0] byte_en_s5,
    input logic halt_s4,                        output logic halt_s5,
    input logic mtc0_en_s4,                     output logic mtc0_en_s5
);

always_ff @(posedge clk or negedge rst_) begin
    if(!rst_) begin

        alu_out_s5 <= (BW)'(1'b0);
        atomic_s5 <= 1'b0;
        dmem_rdata_s5 <= (BW)'(1'b0);
        link_wren_s5_ <= 1'b1; //i think? shouldnt matter cus the || dmem_wren_ will overide this anyway
        wb_sel_mem_s5 <= 1'b0;
        rf_wren_s5_ <= 1'b1;
        rf_waddr_s5 <= (RF_ADDR_MSB+1)'(1'b0);
        byte_en_s5 <= 4'hF;
        halt_s5 <= 1'b0;
        mtc0_en_s5 <= 1'b0;

    end else begin

        alu_out_s5 <= alu_out_s4;
        atomic_s5 <= atomic_s4;
        dmem_rdata_s5 <= dmem_rdata;
        link_wren_s5_ <= link_wren_;
        wb_sel_mem_s5 <= wb_sel_mem_s4;
        rf_wren_s5_ <= rf_wren_s4_;
        rf_waddr_s5 <= rf_waddr_s4;
        byte_en_s5 <= byte_en_s4;
        halt_s5 <= halt_s4;
        mtc0_en_s5 <= mtc0_en_s4;

    end
end

endmodule
