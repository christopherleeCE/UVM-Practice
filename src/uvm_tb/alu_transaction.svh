
//params only for bws
import cpu_pkg::*;

class alu_transaction extends uvm_sequence_item;


    rand bit [BW-1:0]        data1;
    rand bit [BW-1:0]        data2;
    rand bit [ALU_OP_BW-1:0] alu_op;
    rand bit [SHAMT_BW-1:0]  shamt; //imm used for shift operations, why mips doesnt use half of imm i have, no idea fake evil ISA
    
    rand bit valid_op;

    //drvn by mntr
    bit [BW-1:0]       alu_out;

    localparam bit [ALU_OP_BW-1:0] OP_LIST[16] = '{
        ALU_PASS1, ALU_ADD, ALU_AND, ALU_OR, ALU_NOR, ALU_SUB,
        ALU_LTS, ALU_LTU, ALU_SLL, ALU_SRL, ALU_PASS2, ALU_SRA,
        ALU_BREV, ALU_XOR, ALU_ROTR, ALU_BSWP};

    constraint data1_c {
        data1 dist{
            32'h0000_0000                   := 10,
            32'hFFFF_FFFF                   := 10,
            [32'h0000_0001 : 32'h0000_00FF] :/ 20,
            [32'h0000_0100 : 32'h0000_FFFF] :/ 20,
            [32'h0001_0000 : 32'hFFFF_FFFE] :/ 40
        };
    }

    constraint data2_c{
        data2 dist{
            32'h0000_0000                   := 10,
            32'hFFFF_FFFF                   := 10,
            [32'h0000_0001 : 32'h0000_00FF] :/ 20,
            [32'h0000_0100 : 32'h0000_FFFF] :/ 20,
            [32'h0001_0000 : 32'hFFFF_FFFE] :/ 40
        };
    }

    constraint alu_op_c {
        valid_op dist {1 := 95, 0 := 5};
        solve valid_op before alu_op;

        if (valid_op)
            alu_op inside {OP_LIST};
        else
            !(alu_op inside {OP_LIST});
    }


    //register in uvm factiory, AND we are telling the factory that all these fields are int's, so that it knows how to 
    //implement the rint, copy, and compare, UVM_ALL_ON just says that those three functions should all be imp'd
    `uvm_object_utils_begin(alu_transaction)
        `uvm_field_int(data1,       UVM_ALL_ON)
        `uvm_field_int(data2,       UVM_ALL_ON)
        `uvm_field_int(alu_op,       UVM_ALL_ON)
        `uvm_field_int(shamt,     UVM_ALL_ON)
        `uvm_field_int(alu_out,     UVM_ALL_ON)
    `uvm_object_utils_end

    //defining constructor for factory to use, no parent cus its an object, not a compononet
    function new(string name = "alu_transaction");
        super.new(name);
    endfunction

endclass