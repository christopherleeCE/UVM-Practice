

class rf_agent extends uvm_agent;

    `uvm_component_utils(rf_agent)

    rf_driver    drv;
    rf_monitor   mntr;
    rf_sequencer sqr;
    rf_coverage  cov;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        //no need for passive agents here?
        sqr = rf_sequencer::type_id::create("sqr", this);
        drv    = rf_driver::type_id::create("drv", this);
        mntr  = rf_monitor::type_id::create("mntr", this);
        cov = rf_coverage::type_id::create("cov", this);

    endfunction

    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);

        if (get_is_active())
            drv.seq_item_port.connect(sqr.seq_item_export);

        mntr.mntr_analysis_port.connect(cov.analysis_export);
    endfunction

    /* < in test.sv >
    // Mark a specific agent instance as passive
    uvm_config_db #(uvm_active_passive_enum)::set(this, "path_to_agent", "is_active", UVM_PASSIVE);

    // Mark a specific agent instance as active (the default, shown here for symmetry)
    uvm_config_db #(uvm_active_passive_enum)::set(this, "path_to_agent", "is_active", UVM_ACTIVE);
    */

endclass