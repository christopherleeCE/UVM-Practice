
//in case you (me) are to dumb to read, this is a subscriber
class rf_coverage extends uvm_subscriber #(rf_transaction);

    `uvm_component_utils(rf_coverage)

    rf_transaction trx;

    covergroup cg_rf_transaction;

        cp_r1_addr: coverpoint trx.r1_addr{
            bins zero     = {0};
            bins ra       = {31};
            bins others[] = {[1:30]};
        }

        cp_r2_addr: coverpoint trx.r2_addr iff(!trx.mfc0_en){
            bins zero     = {0};
            bins ra       = {31};
            bins others[] = {[1:30]};
        }

        cp_mfc0_addr: coverpoint trx.r2_addr iff(trx.mfc0_en){
            bins cause = {13};
            bins epc   = {14};
            bins other = {[0:12], [15:31]};
        }

        //non mtc0 writes
        cp_waddr: coverpoint trx.waddr iff(!trx.wren_ && !trx.mtc0_en){
            bins zero     = {0};
            bins ra       = {31};
            bins others[] = {[1:30]};
        }

        //mtc0 writes
        cp_mtc0_addr: coverpoint trx.waddr iff(!trx.wren_ && trx.mtc0_en){
            bins cause = {13};
            bins epc   = {14};
            bins other = {[0:12], [15:31]};
        }

        cp_wdata: coverpoint trx.wdata iff (!trx.wren_){
            bins zero      = {32'h0000_0000};
            bins ones      = {32'hFFFF_FFFF};
            bins byte_only = {[32'h0000_0001 : 32'h0000_00FF]};
            bins half_only = {[32'h0000_0100 : 32'h0000_FFFF]};
            bins upper     = {[32'h0001_0000 : 32'hFFFF_FFFE]};
        }

        cx_waddr_wdata: cross cp_waddr, cp_wdata;
        cx_mtc0_addr_wdata: cross cp_mtc0_addr, cp_wdata;

        cp_byte_en: coverpoint trx.byte_en iff(!trx.wren_){
            bins byte_mask = {4'b0001};
            bins half_mask = {4'b0011};
            bins word_mask = {4'b1111};
            bins other_mask = default;
        }

        cp_jal:     coverpoint trx.jal       {bins taken = {1};}
        cp_expn:    coverpoint trx.exception {bins taken = {1};}
        cp_wren_:   coverpoint trx.wren_     {bins taken = {1};}
        cp_mfc0_en: coverpoint trx.mfc0_en   {bins taken = {1};}
        cp_mtc0_en: coverpoint trx.mtc0_en   {bins taken = {1};}

        //this section could be done with two coverpoints,
        //pc_jal iff(jal) and pc_expn iff(expn)
        //but i just wanted to practice the syntax here
        cp_pc: coverpoint trx.pc_addr{
            bins zero   = {32'h0000_0000};
            bins max    = {32'hFFFF_FFFF};
            bins max_m1 = {32'hFFFF_FFFE};
            bins max_m2 = {32'hFFFF_FFFD};
            bins others = {[32'h0000_0001 : 32'hFFFF_FFFC]};
        }

        //this creats cross for pc and jal, ignore if jal is zero
        x_pc_jal: cross cp_pc, cp_jal iff(!trx.mtc0_en){
            ignore_bins no_jal = binsof(cp_jal) intersect{0};
        }

        //same with exception
        x_pc_expn: cross cp_pc, cp_expn{
            ignore_bins no_expn = binsof(cp_expn) intersect{0};
        }

        //write and read same reg
        cp_rdwr_r1: coverpoint(trx.r1_addr == trx.waddr) iff(!trx.wren_);
        cp_rdwr_r2: coverpoint(trx.r2_addr == trx.waddr) iff(!trx.wren_);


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
        trx = t;
        cg_rf_transaction.sample();
    endfunction

endclass