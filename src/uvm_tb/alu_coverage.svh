
//in case you (me) are to dumb to read, this is a subscriber
class alu_coverage extends uvm_subscriber #(alu_transaction);

    `uvm_component_utils(alu_coverage)

    alu_transaction trx;

    covergroup cg_alu_transaction;

        //TODO THIS

    endgroup

    function new(string name, uvm_component parent);
        super.new(name, parent);
        cg_alu_transaction = new();
    endfunction

    virtual function void write(alu_transaction t);
        trx = t;
        cg_alu_transaction.sample();
    endfunction

endclass