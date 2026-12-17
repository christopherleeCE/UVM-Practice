
module pc import cpu_pkg::*; #(
    parameter BW=32,
    parameter EH_ADDR=32'h200 //exception handler addr
)(
    output logic [BW-1:0] pc_addr,
    input logic           clk,
    input logic           rst_,
    input logic  [BW-1:0] jreg_addr,  //jmp addr on jr
    input logic           jreg,       //jr
    input logic  [BW-7:0] jmp_addr,   //jmp addr on j or jal
    input logic           jmp,        //j or jal
    input logic  [BW-1:0] br_offset,  //new pc = pc + offset (+1 too or something)
    input logic           breq,
    input logic           brne,
    input logic           equal,
    input logic           not_equal,
    input logic           stall_pipe, //stall on data hazard
    input logic           exception   //jmp to excepton handler (param addr)
);

    logic [BW-1:0] pc_plus_one, next_pc;
    logic [BW-1:0] jmp_val, breq_val, brne_val, jreg_val, def_val;

    assign pc_plus_one = pc_addr + ONE_32;

    always_ff @(posedge clk or negedge rst_) begin
        if(!rst_) begin
            pc_addr <= ZERO_32;
        end else if(exception) begin
            pc_addr <= EH_ADDR;
        end else if(!stall_pipe) begin
            pc_addr <= next_pc;
        end
    end

    always_comb begin
        unique case(1'b1)
            breq:    next_pc = equal     ? (pc_addr + br_offset) : pc_plus_one;
            brne:    next_pc = not_equal ? (pc_addr + br_offset) : pc_plus_one;
            jmp:     next_pc = {pc_addr[BW-4+:4], 2'b0, jmp_addr}; //idk tbh
            jreg:    next_pc = jreg_addr;
            default: next_pc = pc_plus_one;
        endcase
    end

endmodule


