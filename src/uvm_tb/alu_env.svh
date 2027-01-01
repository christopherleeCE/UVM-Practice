
class alu_env extends uvm_env;

    `uvm_component_utils(alu_env)

    alu_agent      agt;
    alu_scoreboard scb;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        agt = alu_agent::type_id::create("agt", this);
        scb = alu_scoreboard::type_id::create("scb", this);
    endfunction

    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        agt.mntr.mntr_analysis_port.connect(scb.anl_imp);
    endfunction

endclass