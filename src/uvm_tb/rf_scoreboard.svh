
//generates a class called uvm_analysis_imp_rst, which needs write_rst
//anything connect, or class, or func that ends in _rst is generated from this
`uvm_analysis_imp_decl(_rst)   // outside the class

//TODO make sure read addr biases are set

class rf_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(rf_scoreboard)

    //unlike coverage, we have to imp our analysis_import
    uvm_analysis_imp #(rf_transaction, rf_scoreboard) anl_imp;
    uvm_analysis_imp_rst #(bit, rf_scoreboard) rst_imp; // new("rst_imp", this)

    `include "rtl/cpu_params.vh"
    `include "rtl/nums.vh"
    `include "rtl/regfile_params.vh"

    //these bits should init to zero, issue described in reg_monitor is non issue
    bit [BW-1:0] gen_regs [RF_EC-1:0];
    bit  [BW-1:0] co_regs [EPC_ADDR:CAUSE_ADDR]; //2 ec memblock

    int num_checked;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        anl_imp = new("anl_imp", this);
        rst_imp = new("rst_imp", this);
    endfunction

    //arg does nothing, this handles async rst of dut
    function void write_rst(bit t);
        gen_regs    = '{default: '0};
        co_regs     = '{default: '0};
    endfunction

    //called automaticlly whenever the monitor posts an export (thats captured???)
    //this is from monitor, and monitor already samples on 1step, samples are fine
    function void write(rf_transaction trx);

        //this function is operation in 1step timespace, check before doing writes

        bit not_zero_reg = (trx.waddr !== ADDR_ZERO);
        bit valid_co_waddr = (trx.waddr === CAUSE_ADDR) ||
                             (trx.waddr === EPC_ADDR)   ;
        bit valid_co_r2addr = (trx.r2_addr === CAUSE_ADDR) ||
                              (trx.r2_addr === EPC_ADDR)   ;

        num_checked++;

        //r1 reads are always the same
        assert(trx.r1_data === gen_regs[trx.r1_addr])
            else `uvm_error(
                "SCB_MISMATCH", $sformatf("R1 missmatch @%h, [gold, dut] = [%h, %h] Time:%0t\n wren_=%b waddr=%0d wdata=%h be=%b jal=%b mtc0=%b mfc0=%b exc=%b",
                trx.r1_addr, gen_regs[trx.r1_addr], trx.r1_data, $time, trx.wren_, trx.waddr, trx.wdata, trx.byte_en, trx.jal, trx.mtc0_en, trx.mfc0_en, trx.exception));

        //gen reg reads for r2
        if(!trx.mfc0_en) begin
            assert(trx.r2_data === gen_regs[trx.r2_addr])
                else `uvm_error(
                    "SCB_MISMATCH", $sformatf("R2 missmatch @%h, [gold, dut] = [%h, %h] Time:%0t\n wren_=%b waddr=%0d wdata=%h be=%b jal=%b mtc0=%b mfc0=%b exc=%b",
                    trx.r2_addr, gen_regs[trx.r2_addr], trx.r2_data, $time, trx.wren_, trx.waddr, trx.wdata, trx.byte_en, trx.jal, trx.mtc0_en, trx.mfc0_en, trx.exception));

        //co regs reads for r2
        end else begin
            if(valid_co_r2addr) begin
                //in bounds mismatch
                assert(trx.r2_data === co_regs[trx.r2_addr])
                    else `uvm_error(
                        "SCB_MISMATCH", $sformatf("R2 missmatch @%h, [gold, dut] = [%h, %h] Time:%0t\n wren_=%b waddr=%0d wdata=%h be=%b jal=%b mtc0=%b mfc0=%b exc=%b",
                        trx.r2_addr, co_regs[trx.r2_addr], trx.r2_data, $time, trx.wren_, trx.waddr, trx.wdata, trx.byte_en, trx.jal, trx.mtc0_en, trx.mfc0_en, trx.exception));
            end else begin
                //oob mismatch
                assert(trx.r2_data === ZERO_32)
                    else `uvm_error(
                        "SCB_MISMATCH", $sformatf("R2 missmatch @%h, [gold, dut] = [%h, %h] Time:%0t\n wren_=%b waddr=%0d wdata=%h be=%b jal=%b mtc0=%b mfc0=%b exc=%b",
                        trx.r2_addr, ZERO_32, trx.r2_data, $time, trx.wren_, trx.waddr, trx.wdata, trx.byte_en, trx.jal, trx.mtc0_en, trx.mfc0_en, trx.exception));
            end
        end

        if(!trx.wren_) begin
            //reg write, ra write can be overridden down bellow
            if(!trx.mtc0_en && not_zero_reg) begin

                if(trx.byte_en == 4'b0001) begin
                    gen_regs[trx.waddr] = $unsigned(trx.wdata[7:0]);

                end else if(trx.byte_en == 4'b0011) begin
                    gen_regs[trx.waddr] = $unsigned(trx.wdata[15:0]);

                end else begin
                    gen_regs[trx.waddr] = trx.wdata;

                end

            //co write, can be overriden bellow
            end else if(trx.mtc0_en && valid_co_waddr) begin
                //byte_en doesnt matter here
                co_regs[trx.waddr] = trx.wdata;

            end
        end

        //spec is a bit ify on this, the rtl describes jal needing mtc0 to be low, buts i think thats unnessisary, and just
        //a weird way i imp'd the design, jal will override any attempted writes to RA on the same clk edge from the 
        //above if(!trx.wren_) block above, wren_ nor byte_en needed
        if(trx.jal)
            gen_regs[RA_ADDR] = trx.pc_addr + ONE_32;

        //similar to jal, overrides any attempt to write to c0 regs above
        if(trx.exception) begin
            co_regs[CAUSE_ADDR] = {25'h0, BAD_INSTR_EXCEPTION_CODE, 2'h0};
            co_regs[EPC_ADDR] = trx.pc_addr - ONE_32;

        end

    endfunction

    function void report_phase(uvm_phase phase);
        super.report_phase(phase);

        `uvm_info("SCB", $sformatf("checked %0d transactions", num_checked), UVM_LOW)

    endfunction

endclass