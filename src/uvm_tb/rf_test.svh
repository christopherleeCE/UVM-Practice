class rf_test extends uvm_test;

    `uvm_component_utils(rf_test)

    rf_env m_top_env;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        m_top_env = rf_env::type_id::create("m_top_env", this);
    endfunction

    virtual function void end_of_elaboration_phase(uvm_phase phase);
        uvm_top.print_topology();
    endfunction

    //for now test is just one sequence, TODO change this, its inefficent
    virtual task run_phase(uvm_phase phase);
        rf_sequence m_seq = rf_sequence::type_id::create("m_seq");

        phase.raise_objection(this);
        m_seq.start(m_top_env.m_agent.m_sequencer);
        phase.drop_objection(this);
    endtask

endclass