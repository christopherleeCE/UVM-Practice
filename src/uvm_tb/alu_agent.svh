

class alu_agent extends uvm_agent;

    `uvm_component_utils(alu_agent)

    alu_driver    drv;
    alu_monitor   mntr;
    alu_sequencer sqr;
    alu_coverage  cov;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        //no need for passive agents here?
        sqr = alu_sequencer::type_id::create("sqr", this);
        drv    = alu_driver::type_id::create("drv", this);
        mntr  = alu_monitor::type_id::create("mntr", this);
        cov = alu_coverage::type_id::create("cov", this);

    endfunction

    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);

        if (get_is_active())
            drv.seq_item_port.connect(sqr.seq_item_export);

        mntr.mntr_analysis_port.connect(cov.analysis_export);
    endfunction

endclass