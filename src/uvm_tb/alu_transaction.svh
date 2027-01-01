
//params only for bws
import cpu_pkg::*;

class alu_transaction extends uvm_sequence_item;


    rand bit [BW-1:0]        data1;
    rand bit [BW-1:0]        data2;
    rand bit [ALU_OP_BW-1:0] alu_op;
    rand bit [SHAMT_BW-1:0]  shamt; //imm used for shift operations, why mips doesnt use half of imm i have, no idea fake evil ISA
    
    //drvn by mntr
    bit [BW-1:0]       alu_out;

    //TODO cp's and cx's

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