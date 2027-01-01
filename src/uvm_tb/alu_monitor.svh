class alu_monitor extends uvm_monitor;

    `uvm_component_utils(alu_monitor)

    virtual alu_interface vif;
    uvm_analysis_port #(alu_transaction) mntr_analysis_port;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction


    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        mntr_analysis_port = new("mntr_analysis_port", this);

        if (!uvm_config_db #(virtual alu_interface)::get(this, "", "vif", vif)) begin
            `uvm_error(get_type_name(), "Didn't get handle to virtual interface alu_interface")
        end
    endfunction

    virtual task run_phase(uvm_phase phase);
        alu_transaction trx;
        forever begin

            //allign clk
            @(vif.mntr_cb);

            //nuthin crazy
            trx = alu_transaction::type_id::create("trx", this);
            trx.data1   = vif.mntr_cb.data1;
            trx.data2   = vif.mntr_cb.data2;
            trx.alu_op  = vif.mntr_cb.alu_op;
            trx.shamt   = vif.mntr_cb.shamt;
            trx.alu_out = vif.mntr_cb.alu_out;

            mntr_analysis_port.write(trx);
        end
    endtask

endclass