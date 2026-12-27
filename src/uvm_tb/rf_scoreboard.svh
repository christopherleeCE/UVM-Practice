

class rf_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(rf_scoreboard)

    //unlike coverage, we have to imp our analysis_import
    uvm_analysis_imp #(rf_transaction, rf_scoreboard) anl_imp;

    bit [7:0] expected_mem [16]; //gold_regfile
    bit       written [16];

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        anl_imp = new("anl_imp", this);
    endfunction

    //called automaticlly whenever the monitor posts an export (thats captured???)
    function void write(rf_transaction trxn);

        //do nothing for now
        //checks done here

    endfunction

    function void report_phase(uvm_phase phase);
        super.report_phase(phase);

        //do nothing for now
        //info done here

    endfunction

endclass