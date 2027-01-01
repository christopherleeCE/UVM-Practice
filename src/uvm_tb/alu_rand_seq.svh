
class alu_rand_seq extends uvm_sequence #(alu_transaction);

    `uvm_object_utils(alu_rand_seq)

    //no parent, obj not component
    function new(string name = "alu_rand_seq");
        super.new(name);
    endfunction

    virtual task body();
        repeat(50) begin

            //TODO THIS

        end
    endtask

endclass
