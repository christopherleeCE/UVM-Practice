class rf_test extends uvm_test;

    `uvm_component_utils(rf_test)

    virtual rf_interface vif;
    rf_env env;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = rf_env::type_id::create("env", this);

        if (!uvm_config_db #(virtual rf_interface)::get(this, "", "vif", vif))
            `uvm_fatal(get_type_name(), "no vif")

    endfunction

    virtual function void end_of_elaboration_phase(uvm_phase phase);
        uvm_top.print_topology();
    endfunction

    virtual task run_phase(uvm_phase phase);
        rf_rand_seq rand_seq = rf_rand_seq::type_id::create("rand_seq");
        rf_sweep_seq sweep_seq = rf_sweep_seq::type_id::create("sweep_seq");

        phase.raise_objection(this);
        for(int i = 0; i < 10; i++) begin
            `uvm_info("RUN_INFO", $sformatf("starting run %0d", i), UVM_HIGH)
            rand_seq.start(env.agt.sqr);
            `uvm_info("RUN_INFO", "finished random sequence, pulsing reset", UVM_HIGH)
            vif.pulse_reset($urandom_range(10,1));
            `uvm_info("RUN_INFO", "sweeping regesters...", UVM_HIGH)
            sweep_seq.start(env.agt.sqr);
        end
        phase.drop_objection(this);
    endtask

endclass