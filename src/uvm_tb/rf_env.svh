
class rf_env extends uvm_env;

    `uvm_component_utils(rf_env)

    rf_agent      m_agent;
    rf_scoreboard m_scoreboard;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        m_agent      = rf_agent::type_id::create("m_agent", this);
        m_scoreboard = rf_scoreboard::type_id::create("m_scoreboard", this);
    endfunction

    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        m_agent.m_monitor.mntr_analysis_port.connect(m_scoreboard.anl_imp);
    endfunction

endclass