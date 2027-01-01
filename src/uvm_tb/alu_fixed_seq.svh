

class alu_fixed_seq extends uvm_sequence #(alu_transaction);
    `uvm_object_utils(alu_fixed_seq)

    function new(string name = "alu_fixed_seq");
        super.new(name);
    endfunction

    task read(int addr, bit mfc0);
        alu_transaction trx = alu_transaction::type_id::create("trx");
        start_item(trx);

        //TODO THIS

        finish_item(trx);
    endtask

    task body();
        
        //TODO THIS

    endtask

endclass