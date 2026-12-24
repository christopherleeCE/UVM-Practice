
//for localparams
import cpu_pkg::*;

interface rf_interface(input bit clk);

    logic [BW-1:0] r1_data;
    logic [BW-1:0] r2_data;

    logic                 rst_;
    logic                 wren_;
    logic [BW-1:0]        wdata;
    logic [RF_ADDR_MSB:0] waddr;
    logic [RF_ADDR_MSB:0] r1_addr;
    logic [RF_ADDR_MSB:0] r2_addr;
    logic [BYTES-1:0]     byte_en; //only valid is 1, 11, 1111, all other default to 1111
    logic [BW-1:0]        pc_addr;
    logic                 jal;
    logic                 mfc0_en;
    logic                 mtc0_en;
    logic                 exception;

    
    
endinterface