class alu_driver extends uvm_driver #(alu_transaction);

    `uvm_component_utils(alu_driver)

    virtual alu_interface vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db #(virtual alu_interface)::get(this, "", "vif", vif)) begin
            `uvm_fatal(get_type_name(), "Didn't get handle to virtual interface alu_interface")

        end
    endfunction

    virtual task run_phase(uvm_phase phase);
        alu_transaction trx;

        forever begin
            seq_item_port.get_next_item(trx);

            //align clk
            @(posedge vif.clk);
            vif.data1 <= trx.data1;
            vif.data2 <= trx.data2;
            vif.alu_op <= trx.alu_op;
            vif.shamt <= trx.shamt;

            seq_item_port.item_done();
        end
    endtask
endclass