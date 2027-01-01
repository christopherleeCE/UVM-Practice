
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


    function void write(alu_transaction trx);

        num_checked++;


    endfunction

    function void report_phase(uvm_phase phase);
        super.report_phase(phase);

        `uvm_info("SCB", $sformatf("checked %0d transactions", num_checked), UVM_LOW)

    endfunction

endclass