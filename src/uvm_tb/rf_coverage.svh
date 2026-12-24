
//in case you (me) are to dumb to read, this is a subscriber
class rf_coverage extends uvm_subscriber #(rf_transaction);

    `uvm_component_utils(rf_coverage)

    rf_transaction trxn;

    covergroup cg_rf_transaction;

        cp_r1_addr: coverpoint trxn.r1_addr{
            bins zero     = {0};
            bins ra       = {31};
            bins others[] = {[1:30]};
        }

        cp_r2_addr: coverpoint trxn.r2_addr iff(!trxn.mfc0_en){
            bins zero     = {0};
            bins ra       = {31};
            bins others[] = {[1:30]};
        }

        cp_mfc0_addr: coverpoint trxn.r2_addr iff(trxn.mfc0_en){
            bins cause = {13};
            bins epc   = {14};
            bins other = {[0:12], [15:31]};
        }

        //non mtc0 writes
        cp_waddr: coverpoint trxn.waddr iff(!trxn.wren_ && !trxn.mtc0_en){
            bins zero     = {0};
            bins ra       = {31};
            bins others[] = {[1:30]};
        }

        //mtc0 writes
        cp_mtc0_addr: coverpoint trxn.waddr iff(trxn.mtc0_en && !trxn.exception){
            bins cause = {13};
            bins epc   = {14};
            bins other = {[0:12], [15:31]};
        }

        cp_wdata: coverpoint trxn.wdata iff (!trxn.wren_){
            bins zero      = {32'h0000_0000};
            bins ones      = {32'hFFFF_FFFF};
            bins byte_only = {[32'h0000_0001 : 32'h0000_00FF]};
            bins half_only = {[32'h0000_0100 : 32'h0000_FFFF]};
            bins upper     = {[32'h0001_0000 : 32'hFFFF_FFFE]};
        }

        cp_byte_en: coverpoint trxn.byte_en iff(!trxn.wren_){
            bins byte_mask = {4'b0001};
            bins half_mask = {4'b0011};
            bins word_mask = {4'b1111};
            bins other_mask = default;
        }

        cp_jal:     coverpoint trxn.jal;
        cp_expn:    coverpoint trxn.exception;
        cp_wren_:   coverpoint trxn.wren_;
        cp_mfc0_en: coverpoint trxn.mfc0_en;
        cp_mtc0_en: coverpoint trxn.mtc0_en;

        //this section could be done with two coverpoints,
        //pc_jal iff(jal) and pc_expn iff(expn)
        //but i just wanted to practice the syntax here
        cp_pc: coverpoint trxn.pc_addr{
            bins zero   = {32'h0000_0000};
            bins ones   = {32'hFFFF_FFFF};
            bins others = {[32'h0000_0001 : 32'hFFFF_FFFE]};
        }

        //this creats cross for pc and jal, ignore if jal is zero
        x_pc_jal: cross cp_pc, cp_jal iff(!trxn.mtc0_en){
            ignore_bins no_jal = binsof(cp_jal) intersect{0};
        }

        //same with exception
        x_pc_expn: cross cp_pc, cp_expn{
            ignore_bins no_expn = binsof(cp_expn) intersect{0};
        }

        //write and read same reg
        cp_rdwr_r1: coverpoint(trxn.r1_addr == trxn.waddr) iff(!trxn.wren_);
        cp_rdwr_r2: coverpoint(trxn.r2_addr == trxn.waddr) iff(!trxn.wren_);


        //TODO review these, add more maybe
        // priority conflicts
        x_jal_mtc0:  cross cp_jal, cp_mtc0_en;
        x_expn_mtc0: cross cp_expn, cp_mtc0_en;

        // partial writes with various data
        x_be_data: cross cp_byte_en, cp_wdata;

    endgroup

    function new(string name, uvm_component parent);
        super.new(name, parent);
        cg_rf_transaction = new();
    endfunction

    virtual function void write(rf_transaction t);
        trxn = t;
        cg_rf_transaction.sample();
    endfunction

endclass