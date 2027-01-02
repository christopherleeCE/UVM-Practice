
import cpu_pkg::*;

class alu_coverage extends uvm_subscriber #(alu_transaction);

    `uvm_component_utils(alu_coverage)

    alu_transaction trx;

    covergroup cg_alu_transaction;

        cp_in1: coverpoint trx.data1{
            bins zero      = {32'h0000_0000};
            bins ones      = {32'hFFFF_FFFF};
            bins byte_only = {[32'h0000_0001 : 32'h0000_00FF]};
            bins half_only = {[32'h0000_0100 : 32'h0000_FFFF]};
            bins upper     = {[32'h0001_0000 : 32'hFFFF_FFFE]};
        };

        cp_in2: coverpoint trx.data2{
            bins zero      = {32'h0000_0000};
            bins ones      = {32'hFFFF_FFFF};
            bins byte_only = {[32'h0000_0001 : 32'h0000_00FF]};
            bins half_only = {[32'h0000_0100 : 32'h0000_FFFF]};
            bins upper     = {[32'h0001_0000 : 32'hFFFF_FFFE]};
        };

        cp_op: coverpoint trx.alu_op{
            bins alu_pass1  = {ALU_PASS1};
            bins alu_add    = {ALU_ADD};
            bins alu_and    = {ALU_AND};
            bins alu_or     = {ALU_OR};
            bins alu_nor    = {ALU_NOR};
            bins alu_sub    = {ALU_SUB};
            bins alu_lts    = {ALU_LTS};
            bins alu_ltu    = {ALU_LTU};
            bins alu_sll    = {ALU_SLL};
            bins alu_srl    = {ALU_SRL};
            bins alu_pass2  = {ALU_PASS2};
            bins alu_sra    = {ALU_SRA};
            bins alu_brev   = {ALU_BREV};
            bins alu_xor    = {ALU_XOR};
            bins alu_rotr   = {ALU_ROTR};
            bins alu_bswp   = {ALU_BSWP};
            bins other_op   = default;
        };

        cp_shamt: coverpoint trx.shamt;

        cp_out: coverpoint trx.alu_out{
            bins zero    = {32'h0};
            bins ones    = {32'hFFFF_FFFF};
            bins msb_set = {[32'h8000_0000 : 32'hFFFF_FFFE]};
            bins other   = {[32'h0000_0001 : 32'h7FFF_FFFF]};
        }

        x_op_out: cross cp_op, cp_out;

    endgroup

    function new(string name, uvm_component parent);
        super.new(name, parent);
        cg_alu_transaction = new();
    endfunction

    virtual function void write(alu_transaction t);
        trx = t;
        cg_alu_transaction.sample();
    endfunction

endclass