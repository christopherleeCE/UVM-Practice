

module regfile import cpu_pkg::*; #(
    parameter EC=32,
    parameter BW=32,
    parameter RF_ADDR_MSB=$clog2(EC)-1,
    parameter RF_ADDR_BW = RF_ADDR_MSB+1,
    parameter BYTES=BW/8
)(
    output logic [BW-1:0] r1_data,
    output logic [BW-1:0] r2_data,

    input logic                 clk,
    input logic                 rst_,
    input logic                 wren_,
    input logic [BW-1:0]        wdata,
    input logic [RF_ADDR_MSB:0] waddr,
    input logic [RF_ADDR_MSB:0] r1_addr,
    input logic [RF_ADDR_MSB:0] r2_addr,
    input logic [BYTES-1:0]     byte_en, //only valid is 1, 11, 1111, all other default to 1111
    input logic [BW-1:0]        pc_addr,
    input logic                 jal,
    input logic                 mfc0_en,
    input logic                 mtc0_en,
    input logic                 exception
);

    localparam CAUSE_ADDR = 5'd13;
    localparam EPC_ADDR   = 5'd14;
    localparam ADDR_ZERO  = (RF_ADDR_BW)'(1'b0);
    localparam RA_ADDR    = 5'd31;
    localparam BAD_INSTR_EXCEPTION_CODE = 5'd10; //exception code for bad isntruction

    logic [BW-1:0] mem[0:EC-1]; //default creates 32 32-bit words
    logic [BW-1:0] cause, epc;

    //check for oob
    assign r1_data = ((32'(r1_addr) < EC)) ? mem[r1_addr] : ZERO_32;

    //r2data logic
    always_comb begin

        r2_data = ZERO_32; //latch guard, just in case

        if(32'(r2_addr) < EC) begin //if in bounds
            if(mfc0_en) begin //mfc0 read
                unique case(r2_addr)
                    CAUSE_ADDR  : r2_data = cause;
                    EPC_ADDR    : r2_data = epc;
                    default     : r2_data = ZERO_32;
                endcase

            end else begin //normal read
                r2_data = mem[r2_addr];

            end
        end else begin //oob, read zero
            r2_data = ZERO_32;

        end
    end

    always @(posedge clk or negedge rst_) begin
        if(!rst_) begin
            cause <= ZERO_32;
            epc <= ZERO_32;

        end else if(exception) begin //load reg's on exception
            cause <= {25'h0, BAD_INSTR_EXCEPTION_CODE, 2'h0};
            epc <= pc_addr - ONE_32;

        end else if(mtc0_en) begin 
            if(waddr == CAUSE_ADDR) begin cause <= wdata; end
            if(waddr == EPC_ADDR)   begin epc <= wdata; end
            
        end
    end

    always @(posedge clk or negedge rst_) begin
        if(!rst_) begin
            for(int i = 0; i < 32; i++) begin
                mem[i] <= ZERO_32;
            end
        end else if(!mtc0_en)begin //dont write to regular registers if mtc0_en is asserted
            if(!wren_ && (waddr != ADDR_ZERO)) begin
                if(byte_en == 4'b1) begin 
                    mem[waddr] <= {{24{1'b0}}, wdata[7:0]};
                end else if(byte_en == 4'b11) begin 
                    mem[waddr] <= {{16{1'b0}}, wdata[15:0]};
                end else begin //4'b1111 and all others
                    mem[waddr] <= wdata;
                end
            end
            if(jal) begin
                mem[RA_ADDR] <= pc_addr + ONE_32;
            end
        end
    end
endmodule
