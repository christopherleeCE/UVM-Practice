
class rf_sequence extends uvm_sequence #(rf_transaction);

    // [Recommended] Registers with the factory using uvm_object_utils,
    // not uvm_component_utils, since a sequence is a uvm_object, not a uvm_component
    `uvm_object_utils(rf_sequence)

    //no parent, obj not component
    function new(string name = "rf_sequence");
        super.new(name);
    endfunction

    virtual task pre_body();
        uvm_phase starting_phase = get_starting_phase();
        if (starting_phase != null)
            starting_phase.raise_objection(this);
    endtask

    //TODO, the structure here? more repeats? less? idk
    virtual task body();
        repeat (100) begin
            req = rf_transaction::type_id::create("req");
            start_item(req); //start block

            if (!req.randomize()) 
                `uvm_error(get_type_name(), "Randomization failed")

            `uvm_info(get_type_name(), $sformatf("Randomized:\n%s", req.sprint()), UVM_HIGH)
            finish_item(req); //hand off to dut
        end
    endtask

    virtual task post_body();
        uvm_phase starting_phase = get_starting_phase();
        if (starting_phase != null)
            starting_phase.drop_objection(this);
    endtask
endclass
