
//WARNING, this module breaks if the BW != 32
module memory import cpu_pkg::*; #(
    parameter WORDS     = 1024,
    parameter BW        = 32,
    parameter BASE_ADDR = 32'h1000,
    parameter ADDR_MSB  = $clog2(WORDS)-1,
    parameter BYTES     = BW/8 //WARNING, this breaks on non non %8 BW's
)(
    output logic    [BW-1:0] rdata, 
    input logic              clk,    
    input logic     [BW-1:0] wdata,
    input logic              wren_,   
    input logic       [31:0] addr,   //shared rw addr
    input logic  [BYTES-1:0] byte_en //byte ens, only 1, 11, 1111 valid
);
    logic [BW-1:0] mem [WORDS-1:0];
    logic          valid_addr;
    logic          valid_be;
    logic   [31:0] addr_norm; //addr in local addr space

    assign addr_norm = addr - BASE_ADDR;                         //normalize global addr to local addr space
    assign valid_addr = (WORDS > addr_norm); //addr within bounds
    assign rdata = valid_addr ? mem[addr_norm] : ZERO_32;           //aliasing mask

    assign valid_be = 
        (byte_en == 4'b1111) ||
        (byte_en == 4'b11) ||
        (byte_en == 4'b1);

    always_ff @(posedge clk) begin
        if(!wren_ && valid_be && valid_addr) begin
            if(byte_en[0]) begin mem[addr_norm][7:0]   <= wdata[7:0]; end
            if(byte_en[1]) begin mem[addr_norm][15:8]  <= wdata[15:8]; end
            if(byte_en[2]) begin mem[addr_norm][23:16] <= wdata[23:16]; end
            if(byte_en[3]) begin mem[addr_norm][31:24] <= wdata[31:24]; end
        end
    end

endmodule

