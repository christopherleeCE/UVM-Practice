class rf_monitor extends uvm_monitor;

    `uvm_component_utils(rf_monitor)

    virtual rf_interface vif;
    uvm_analysis_port #(rf_transaction) mntr_analysis_port;
    uvm_analysis_port #(bit) rst_port; //notifies scoreboard a rst_ assertion

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction


    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        mntr_analysis_port = new("mntr_analysis_port", this);
        rst_port = new("rst_port", this);

        if (!uvm_config_db #(virtual rf_interface)::get(this, "", "vif", vif)) begin
            `uvm_error(get_type_name(), "Didn't get handle to virtual interface rf_interface")
        end
    endfunction

    virtual task run_phase(uvm_phase phase);
        rf_transaction trx;
        
        fork //fork runs both of these forevers in parillel
            forever begin

                //doesnt catch rst_ = 0 at time zero, so make sure 
                //gold in scoreboard is init'd to be zero
                @(negedge vif.rst_);
                rst_port.write(1'b1);

            end forever begin

                //allign clk
                @(vif.mntr_cb);

                //nuthin crazy
                trx = rf_transaction::type_id::create("trx", this);
                trx.wren_     = vif.mntr_cb.wren_;
                trx.wdata     = vif.mntr_cb.wdata;
                trx.waddr     = vif.mntr_cb.waddr;
                trx.r1_addr   = vif.mntr_cb.r1_addr;
                trx.r2_addr   = vif.mntr_cb.r2_addr;
                trx.byte_en   = vif.mntr_cb.byte_en;
                trx.pc_addr   = vif.mntr_cb.pc_addr;
                trx.jal       = vif.mntr_cb.jal;
                trx.mfc0_en   = vif.mntr_cb.mfc0_en;
                trx.mtc0_en   = vif.mntr_cb.mtc0_en;
                trx.exception = vif.mntr_cb.exception;
                trx.r1_data   = vif.mntr_cb.r1_data;
                trx.r2_data   = vif.mntr_cb.r2_data;

                mntr_analysis_port.write(trx);

            end
        join
    endtask

endclass