
class rf_rand_seq extends uvm_sequence #(rf_transaction);

    // [Recommended] Registers with the factory using uvm_object_utils,
    // not uvm_component_utils, since a sequence is a uvm_object, not a uvm_component
    `uvm_object_utils(rf_rand_seq)

    //no parent, obj not component
    function new(string name = "rf_rand_seq");
        super.new(name);
    endfunction

    virtual task body();
        repeat(50) begin //todo 5000
            req = rf_transaction::type_id::create("req");
            start_item(req); //start block

            if (!req.randomize()) 
                `uvm_error(get_type_name(), "Randomization failed")

            `uvm_info(get_type_name(), $sformatf("Randomized:\n%s", req.sprint()), UVM_HIGH)
            finish_item(req); //hand off to dut
        end
    endtask

endclass
