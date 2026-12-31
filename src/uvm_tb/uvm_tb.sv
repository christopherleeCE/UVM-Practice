


module uvm_tb;

    import uvm_pkg::*;
    import uvm_tb_pkg::*;

    bit clk; //inits to zero
    always #10 clk = ~clk;

    task test_reg();
        fork
            begin
                rf_if.rst_ = 0;
                rf_if.wren_ = 1;
                #25 rf_if.rst_ = 1;
            end
            begin
                uvm_config_db #(virtual rf_interface)::set(null, "uvm_test_top*", "vif", rf_if);
                run_test();
            end
        join
    endtask

    task test_alu();
        //do nothing for now
    endtask

    rf_interface rf_if(clk);

    regfile dut(    .clk,
        .r1_data    (rf_if.r1_data),
        .r2_data    (rf_if.r2_data),
        .rst_       (rf_if.rst_),
        .wren_      (rf_if.wren_),
        .wdata      (rf_if.wdata),
        .waddr      (rf_if.waddr),
        .r1_addr    (rf_if.r1_addr),
        .r2_addr    (rf_if.r2_addr),
        .byte_en    (rf_if.byte_en),
        .pc_addr    (rf_if.pc_addr),
        .jal        (rf_if.jal),
        .mfc0_en    (rf_if.mfc0_en),
        .mtc0_en    (rf_if.mtc0_en),
        .exception  (rf_if.exception)
    );

    initial begin
        `uvm_info("SEED", $sformatf("seed=%0d", $get_initial_random_seed), UVM_NONE)
        $dumpfile("logs/dump.fst");
        $dumpvars;
    end

    initial begin
        string testname;
        if (!$value$plusargs("UVM_TEST=%s", testname))
            testname = "rf_test";

        //no wait for now
        case(testname)
            "rf_test":  test_reg();
            "alu_test": test_alu(); //no defined for now

        endcase
    end

endmodule
