
//TODO, coverage
//TODO, where should timescale go in makefile
module uvm_tb;

    import uvm_pkg::*;
    import uvm_tb_pkg::*;

    bit clk; //inits to zero
    always #10 clk = ~clk;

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
        rf_if.rst_ = 0;
        rf_if.wren_ = 1;
        #25 rf_if.rst_ = 1;
    end

    initial begin
        //configure handle
        uvm_config_db #(virtual rf_interface)::set(null, "uvm_test_top*", "vif", rf_if);
        run_test("rf_test");
    end

    initial begin
        `uvm_info("SEED", $sformatf("seed=%0d", $get_initial_random_seed), UVM_NONE)
        $dumpfile("logs/dump.fst");
        $dumpvars;
    end

    /*
    run_test("reg_test") instantiates reg_test, and UVM always names thetop-level test instance uvm_test_top, regardless of the class's actual name
    reg_test owns m_top_env, a reg_env
    reg_env owns agt, a reg_agent
    reg_agent owns m_driver, the actual reg_driver instance asking for vif
    */

endmodule
