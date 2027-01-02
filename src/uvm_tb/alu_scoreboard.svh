
import cpu_pkg::*;

class alu_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(alu_scoreboard)

    //unlike coverage, we have to imp our analysis_import
    uvm_analysis_imp #(alu_transaction, alu_scoreboard) anl_imp;

    int num_checked;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        anl_imp = new("anl_imp", this);
    endfunction

    function automatic brev(bit [31:0] in);

        bit [31:0] ret;

        for(int i = 0; i < 32; i++)
            ret[i] = in[31-i];

        return ret;

    endfunction

    function automatic bswp(bit [31:0] in);

        return {in[7:0], in[15:8], in[23:16], in[31:24]};

    endfunction


    function automatic rotr(bit[31:0] in, bit[4:0] sh);

        return (in >> sh) | (in << (32 - sh));

    endfunction


    function automatic expected(alu_transaction trx);

        bit[31:0] exp;

        unique case(trx.alu_op)
            ALU_PASS1   : exp = trx.data1;
            ALU_ADD     : exp = trx.data1 + trx.data2;
            ALU_AND     : exp = trx.data1 & trx.data2;
            ALU_OR      : exp = trx.data1 | trx.data2;
            ALU_NOR     : exp = ~(trx.data1 | trx.data2);
            ALU_SUB     : exp = trx.data1 - trx.data2;
            ALU_LTS     : exp = (32)'($signed(trx.data1) < $signed(trx.data2));
            ALU_LTU     : exp = (32)'($unsigned(trx.data1) < $unsigned(trx.data2));
            ALU_SLL     : exp = $unsigned(trx.data2) << trx.shamt;
            ALU_SRL     : exp = $unsigned(trx.data2) >> trx.shamt;
            ALU_PASS2   : exp = trx.data2;
            ALU_SRA     : exp = $signed(trx.data2) >>> trx.shamt;
            ALU_BREV    : exp = brev(trx.data2);
            ALU_XOR     : exp = trx.data1 ^ trx.data2;
            ALU_ROTR    : exp = rotr(trx.data2, trx.shamt);
            ALU_BSWP    : exp = bswp(trx.data2);
            default     : exp = '0;
        endcase

        return exp;

    endfunction

    function void write(alu_transaction trx);

        num_checked++;

        assert(trx.alu_out == expected(trx))
            else `uvm_error("tmp", "tmp")

    endfunction

    function void report_phase(uvm_phase phase);
        super.report_phase(phase);

        `uvm_info("SCB", $sformatf("checked %0d transactions", num_checked), UVM_LOW)

    endfunction

endclass