
class alu_rand_seq extends uvm_sequence #(alu_transaction);

    `uvm_object_utils(alu_rand_seq)

    //no parent, obj not component
    function new(string name = "alu_rand_seq");
        super.new(name);
    endfunction

    virtual task body();
        repeat(50) begin //todo 5000
            req = alu_transaction::type_id::create("req");
            start_item(req); //start block

            if (!req.randomize()) 
                `uvm_error(get_type_name(), "Randomization failed")

            `uvm_info(get_type_name(), $sformatf("Randomized:\n%s", req.sprint()), UVM_HIGH)
            finish_item(req); //hand off to dut
        end
    endtask

endclass
