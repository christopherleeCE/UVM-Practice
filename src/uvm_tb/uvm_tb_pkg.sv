
// ***WARNING*** truncation warns are supressed for this file

package uvm_tb_pkg;
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    class my_txn extends uvm_sequence_item;
        rand bit [7:0] data;
        `uvm_object_utils(my_txn)
        function new(string name = "my_txn");
        super.new(name);
        endfunction
    endclass

    class my_test extends uvm_test;
        `uvm_component_utils(my_test)
        function new(string name, uvm_component parent);
        super.new(name, parent);
        endfunction

        task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        `uvm_info("TEST", "Hello from UVM", UVM_LOW)
        #10ns;
        phase.drop_objection(this);
        endtask
    endclass
endpackage