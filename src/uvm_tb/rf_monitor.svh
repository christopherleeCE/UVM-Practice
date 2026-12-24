class rf_monitor extends uvm_monitor;

    `uvm_component_utils(rf_monitor)

    virtual rf_interface vif;
    uvm_analysis_port #(rf_transaction) mntr_analysis_port;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction


    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        mntr_analysis_port = new("mntr_analysis_port", this);

        if (!uvm_config_db #(virtual rf_interface)::get(this, "", "vif", vif)) begin
            `uvm_error(get_type_name(), "Didn't get handle to virtual interface rf_interface")
        end
    endfunction

    virtual task run_phase(uvm_phase phase);
        rf_transaction trxn;
        
        //_verilator is 2 state so the thrid = should be unessisary
        wait(vif.rst_ === 1'b1);

        forever begin

            //allign clk
            @(posedge vif.clk);

            //nuthin crazy
            trxn = rf_transaction::type_id::create("trxn", this);
            trxn.wren_     = vif.wren_;
            trxn.wdata     = vif.wdata;
            trxn.waddr     = vif.waddr;
            trxn.r1_addr   = vif.r1_addr;
            trxn.r2_addr   = vif.r2_addr;
            trxn.byte_en   = vif.byte_en;
            trxn.pc_addr   = vif.pc_addr;
            trxn.jal       = vif.jal;
            trxn.mfc0_en   = vif.mfc0_en;
            trxn.mtc0_en   = vif.mtc0_en;
            trxn.exception = vif.exception;
            trxn.r1_data   = vif.r1_data;
            trxn.r2_data   = vif.r2_data;
            mntr_analysis_port.write(trxn);

        end
    endtask

endclass