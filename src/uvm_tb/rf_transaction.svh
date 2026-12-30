
//params only for bws
import cpu_pkg::*;

class rf_transaction extends uvm_sequence_item;

    rand bit                 wren_;
    rand bit [BW-1:0]        wdata;
    rand bit [RF_ADDR_MSB:0] waddr;
    rand bit [RF_ADDR_MSB:0] r1_addr;
    rand bit [RF_ADDR_MSB:0] r2_addr;
    rand bit [BYTES-1:0]     byte_en; //only valid is 1, 11, 1111, all other default to 1111
    rand bit [BW-1:0]        pc_addr;
    rand bit                 jal;
    rand bit                 mfc0_en;
    rand bit                 mtc0_en;
    rand bit                 exception;

    //driven by monitor
    bit [BW-1:0] r1_data;
    bit [BW-1:0] r2_data;

    //if IF puts out both these sigs at once sumthing is wrong
    constraint mxc0_onehot {!(mfc0_en && mtc0_en);}

    //byte en mostly valid be's but randomly will be nonvalid (rf should treat as 1111)
    constraint be_c{
        byte_en dist{
            4'b1    := 3,
            4'b11   := 3,
            4'b1111 := 3,
            [0:15]  := 1
        };
    };

    constraint wdata_c{
        wdata dist{
            32'h0000_0000                   :/ 20,
            32'hFFFF_FFFF                   :/ 20,
            [32'h0000_0001 : 32'h0000_00FF] :/ 20,
            [32'h0000_0100 : 32'h0000_FFFF] :/ 20,
            [32'h0001_0000 : 32'hFFFF_FFFE] :/ 20
        };
    };

    constraint pc_c{
        pc_addr dist{
            32'h0000_0000                   :/ 20,
            32'hFFFF_FFFF                   :/ 20,
            32'hFFFF_FFFE                   :/ 20,
            32'hFFFF_FFFD                   :/ 20,
            [32'h0000_0001 : 32'hFFFF_FFFC] :/ 20
        };
    };

    constraint enables_c{
        exception dist {0 := 9, 1 := 1};
        jal       dist {0 := 9, 1 := 1};
        mfc0_en   dist {0 := 9, 1 := 1};
        mtc0_en   dist {0 := 9, 1 := 1};
    }

    //register in uvm factiory, AND we are telling the factory that all these fields are int's, so that it knows how to 
    //implement the rint, copy, and compare, UVM_ALL_ON just says that those three functions should all be imp'd
    `uvm_object_utils_begin(rf_transaction)
        `uvm_field_int(wren_,       UVM_ALL_ON)
        `uvm_field_int(wdata,       UVM_ALL_ON)
        `uvm_field_int(waddr,       UVM_ALL_ON)
        `uvm_field_int(r1_addr,     UVM_ALL_ON)
        `uvm_field_int(r2_addr,     UVM_ALL_ON)
        `uvm_field_int(byte_en,     UVM_ALL_ON)
        `uvm_field_int(pc_addr,     UVM_ALL_ON)
        `uvm_field_int(jal,         UVM_ALL_ON)
        `uvm_field_int(mfc0_en,     UVM_ALL_ON)
        `uvm_field_int(mtc0_en,     UVM_ALL_ON)
        `uvm_field_int(exception,   UVM_ALL_ON)
        `uvm_field_int(r1_data,     UVM_ALL_ON)
        `uvm_field_int(r2_data,     UVM_ALL_ON)
    `uvm_object_utils_end

    //defining constructor for factory to use, no parent cus its an object, not a compononet
    function new(string name = "rf_transaction");
        super.new(name);
    endfunction

endclass