
class rf_env extends uvm_env;

    `uvm_component_utils(rf_env)

    rf_agent      agt;
    rf_scoreboard scb;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        agt = rf_agent::type_id::create("agt", this);
        scb = rf_scoreboard::type_id::create("scb", this);
    endfunction

    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        agt.mntr.mntr_analysis_port.connect(scb.anl_imp);
        agt.mntr.rst_port.connect(scb.rst_imp);
    endfunction

endclass