class rf_driver extends uvm_driver #(rf_transaction);

    `uvm_component_utils(rf_driver)

    virtual rf_interface vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db #(virtual rf_interface)::get(this, "", "vif", vif)) begin
            `uvm_fatal(get_type_name(), "Didn't get handle to virtual interface rf_interface")

        end
    endfunction

    virtual task run_phase(uvm_phase phase);
        rf_transaction trx;

        //_verilator is 2 state so the thrid = should be unessisary
        wait(vif.rst_ === 1'b1);

        forever begin
            seq_item_port.get_next_item(trx);

            //align clk
            @(posedge vif.clk);
            vif.wren_ <= trx.wren_;
            vif.wdata <= trx.wdata;
            vif.waddr <= trx.waddr;
            vif.r1_addr <= trx.r1_addr;
            vif.r2_addr <= trx.r2_addr;
            vif.byte_en <= trx.byte_en;
            vif.pc_addr <= trx.pc_addr;
            vif.jal <= trx.jal;
            vif.mfc0_en <= trx.mfc0_en;
            vif.mtc0_en <= trx.mtc0_en;
            vif.exception <= trx.exception;

            //sample on negedge, before we clear mfc0_en
            @(negedge vif.clk);
            trx.r1_data = vif.r1_data;
            trx.r2_data = vif.r2_data;

            //write done, zero out are en's
            @(posedge vif.clk);
            vif.wren_     <= 1'b1;
            vif.byte_en   <= '0;
            vif.jal       <= '0;
            vif.mfc0_en   <= '0;
            vif.mtc0_en   <= '0;
            vif.exception <= '0;

            seq_item_port.item_done();
        end
    endtask
endclass