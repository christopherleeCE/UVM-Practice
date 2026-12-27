

class rf_agent extends uvm_agent;

    `uvm_component_utils(rf_agent)

    rf_driver    m_driver;
    rf_monitor   m_monitor;
    rf_sequencer m_sequencer;
    rf_coverage  m_coverage;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        //no need for passive agents here?
        m_sequencer = rf_sequencer::type_id::create("m_sequencer", this);
        m_driver    = rf_driver::type_id::create("m_driver", this);
        m_monitor  = rf_monitor::type_id::create("m_monitor", this);
        m_coverage = rf_coverage::type_id::create("m_coverage", this);

    endfunction

    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);

        if (get_is_active())
            m_driver.seq_item_port.connect(m_sequencer.seq_item_export);

        m_monitor.mntr_analysis_port.connect(m_coverage.analysis_export);
    endfunction

    /* < in test.sv >
    // Mark a specific agent instance as passive
    uvm_config_db #(uvm_active_passive_enum)::set(this, "path_to_agent", "is_active", UVM_PASSIVE);

    // Mark a specific agent instance as active (the default, shown here for symmetry)
    uvm_config_db #(uvm_active_passive_enum)::set(this, "path_to_agent", "is_active", UVM_ACTIVE);
    */

endclass