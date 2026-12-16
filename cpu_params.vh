`ifndef CPU_PARAMS_VH
`define CPU_PARAMS_VH

localparam BW               = 32;
localparam SHAMT_BW         = 5;
localparam ALU_OP_BW        = 4;
localparam JMP_MSB          = 25;
localparam IMM_BW           = 16;
localparam IMEM_EC          = 1024;
localparam DMEM_EC          = 1024;
localparam IMEM_BASE_ADDR   = 0;
localparam DMEM_BASE_ADDR   = 32'h4000_0000;
localparam RF_EC            = 32;
localparam RF_ADDR_MSB      = $clog2(RF_EC)-1;
localparam RF_ADDR_BW       = RF_ADDR_MSB+1;
localparam BYTES            = BW/8;

`endif
