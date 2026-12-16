
//idk lol
module forward import cpu_pkg::*; (
    input logic [RF_ADDR_MSB:0] r1_addr_s3,
    input logic [RF_ADDR_MSB:0] r2_addr_s3,
    input logic rf_wren_s4_,
    input logic [RF_ADDR_MSB:0] rf_waddr_s4,
    input logic rf_wren_s5_,
    input logic [RF_ADDR_MSB:0] rf_waddr_s5,
    input logic wb_sel_mem_s3,
    input logic [RF_ADDR_MSB:0] rf_waddr_s3,
    input logic [RF_ADDR_MSB:0] r1_addr,
    input logic [RF_ADDR_MSB:0] r2_addr,
    input logic jreg,
    input logic rf_wren_s3_,
    input logic wb_sel_mem_s4,
    input logic breq,
    input logic brne,
    
    output logic r1_fwd_s4, // needed for data hazards
    output logic r2_fwd_s4,
    output logic r1_fwd_s5,
    output logic r2_fwd_s5,
    output logic stall_pipe,
    output logic j_fwd_s4, // also needed for jr
    output logic j_fwd_s5,
    output logic br_r1_fwd_s4, // also needed for branches
    output logic br_r2_fwd_s4,
    output logic br_r1_fwd_s5,
    output logic br_r2_fwd_s5,
    output logic r1_fwd_s6, // needed to feed pipe_id_ex
    output logic r2_fwd_s6
);

    localparam ZERO_REG = (RF_ADDR_MSB+1)'(1'b0);

    logic r1_not_zero_reg;
    logic r2_not_zero_reg;

    assign r1_not_zero_reg = (r1_addr_s3 != ZERO_REG);
    assign r2_not_zero_reg = (r2_addr_s3 != ZERO_REG);

    assign r1_fwd_s4 = (r1_addr_s3 == rf_waddr_s4) && !rf_wren_s4_ && r1_not_zero_reg;
    assign r2_fwd_s4 = (r2_addr_s3 == rf_waddr_s4) && !rf_wren_s4_ && r2_not_zero_reg;
    assign r1_fwd_s5 = (r1_addr_s3 == rf_waddr_s5) && !rf_wren_s5_ && r1_not_zero_reg;
    assign r2_fwd_s5 = (r2_addr_s3 == rf_waddr_s5) && !rf_wren_s5_ && r2_not_zero_reg;
    assign r1_fwd_s6 =    (r1_addr == rf_waddr_s5) && !rf_wren_s5_ && (r1_addr != ZERO_REG);
    assign r2_fwd_s6 =    (r2_addr == rf_waddr_s5) && !rf_wren_s5_ && (r2_addr != ZERO_REG);

    assign j_fwd_s4 = jreg && (r1_addr == rf_waddr_s4) && !rf_wren_s4_; //fwd alut_out_s4 to pc, take pripority
    assign j_fwd_s5 = jreg && (r1_addr == rf_waddr_s5) && !rf_wren_s5_; //fwd rf_wdata to pc
    assign br_r1_fwd_s4 = (breq || brne) && (r1_addr == rf_waddr_s4) && !rf_wren_s4_;
    assign br_r2_fwd_s4 = (breq || brne) && (r2_addr == rf_waddr_s4) && !rf_wren_s4_;
    assign br_r1_fwd_s5 = (breq || brne) && (r1_addr == rf_waddr_s5) && !rf_wren_s5_;
    assign br_r2_fwd_s5 = (breq || brne) && (r2_addr == rf_waddr_s5) && !rf_wren_s5_;

    assign stall_pipe = 
        wb_sel_mem_s3 && ((rf_waddr_s3 == r1_addr) || (rf_waddr_s3 == r2_addr)) && (rf_waddr_s3 != ZERO_REG) ||
        jreg && !rf_wren_s3_ && (rf_waddr_s3 == r1_addr) ||
        jreg && wb_sel_mem_s4 && (rf_waddr_s4 == r1_addr) || //prevents j_fwd_s4?
        (breq || brne) && !rf_wren_s3_ && ((rf_waddr_s3 == r1_addr) || (rf_waddr_s3 == r2_addr)) ||
        (breq || brne) && wb_sel_mem_s4 && ((rf_waddr_s4 == r1_addr) || (rf_waddr_s4 == r2_addr))
    ;
endmodule
