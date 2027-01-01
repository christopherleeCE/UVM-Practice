
class alu_test extends uvm_test;

    `uvm_component_utils(alu_test)

    virtual alu_interface vif;
    alu_env env;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = alu_env::type_id::create("env", this);

        if (!uvm_config_db #(virtual alu_interface)::get(this, "", "vif", vif))
            `uvm_fatal(get_type_name(), "no vif")

    endfunction

    virtual function void end_of_elaboration_phase(uvm_phase phase);
        uvm_top.print_topology();
    endfunction

    virtual task run_phase(uvm_phase phase);
        alu_rand_seq rand_seq = alu_rand_seq::type_id::create("rand_seq");
        alu_fixed_seq sweep_seq = alu_fixed_seq::type_id::create("sweep_seq");

        phase.raise_objection(this);

        //TODO THIS

        repeat (2) @(posedge vif.clk);
        phase.drop_objection(this);

    endtask

endclass