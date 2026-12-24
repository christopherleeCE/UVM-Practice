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
        rf_transaction trxn;

        //_verilator is 2 state so the thrid = should be unessisary
        wait(vif.rst_ === 1'b1);

        forever begin
            seq_item_port.get_next_item(trxn);

            //align clk
            @(posedge vif.clk);
            vif.wren_ <= trxn.wren_;
            vif.wdata <= trxn.wdata;
            vif.waddr <= trxn.waddr;
            vif.r1_addr <= trxn.r1_addr;
            vif.r2_addr <= trxn.r2_addr;
            vif.byte_en <= trxn.byte_en;
            vif.pc_addr <= trxn.pc_addr;
            vif.jal <= trxn.jal;
            vif.mfc0_en <= trxn.mfc0_en;
            vif.mtc0_en <= trxn.mtc0_en;
            vif.exception <= trxn.exception;

            //sample on negedge, before we clear mfc0_en
            @(negedge vif.clk);
            trxn.r1_data = vif.r1_data;
            trxn.r2_data = vif.r2_data;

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