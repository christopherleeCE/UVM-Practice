`ifndef RF_PARAMS
`define RF_PARAMS

localparam CAUSE_ADDR = 5'd13;
localparam EPC_ADDR   = 5'd14;
localparam ADDR_ZERO  = (RF_ADDR_BW)'(1'b0);
localparam RA_ADDR    = 5'd31;
localparam BAD_INSTR_EXCEPTION_CODE = 5'd10; //exception code for bad isntruction

`endif