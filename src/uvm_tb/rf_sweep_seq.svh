
//sweeps through all registers
class rf_sweep_seq extends uvm_sequence #(rf_transaction);
    `uvm_object_utils(rf_sweep_seq)

    function new(string name = "rf_sweep_seq");
        super.new(name);
    endfunction

    task read(int addr, bit mfc0);
        rf_transaction trx = rf_transaction::type_id::create("trx");
        start_item(trx);
        trx.wren_ = 1;
        trx.wdata = 0;
        trx.waddr = 0;
        trx.r1_addr = addr;
        trx.r2_addr = addr;
        trx.byte_en = 0;
        trx.pc_addr = 0;
        trx.jal = 0;
        trx.mfc0_en = mfc0;
        trx.mtc0_en = 0;
        trx.exception = 0;
        finish_item(trx);
    endtask

    task body();
        for (int i = 0; i < 32; i++) read(i, 0);
        for (int i = 0; i < 32; i++) read(i, 1);
    endtask

endclass