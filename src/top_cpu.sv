
module top_cpu import cpu_pkg::*; ();

string reg_names [0:31] = '{
    "$zero",  // 0
    "$at",    // 1
    "$v0",    // 2
    "$v1",    // 3
    "$a0",    // 4
    "$a1",    // 5
    "$a2",    // 6
    "$a3",    // 7
    "$t0",    // 8
    "$t1",    // 9
    "$t2",    // 10
    "$t3",    // 11
    "$t4",    // 12
    "$t5",    // 13 
    "$t6",    // 14
    "$t7",    // 15
    "$s0",    // 16
    "$s1",    // 17
    "$s2",    // 18
    "$s3",    // 19
    "$s4",    // 20
    "$s5",    // 21
    "$s6",    // 22
    "$s7",    // 23
    "$t8",    // 24
    "$t9",    // 25
    "$k0",    // 26
    "$k1",    // 27
    "$gp",    // 28
    "$sp",    // 29
    "$fp",    // 30
    "$ra"     // 31
};

    logic clk;
    logic rst_;
    logic halt;
    logic top_exception;

    //if asm is gold1.s, basefilename is gold1, and i and d are gold1_i.txt and gold1_d.txt respectivly, accomplished below
    string base_filename, i_filename, d_filename;

    //includes a .vh file with logic [31:0] gold_regfile [0:31];
    `include `GOLD_FILE

    assign top_exception = cpu.exception;

    // initial begin
    //     $display(`GOLD_FILE); 
    //     for(int i = 0; i < 32; i++) begin
    //         $display("vh: %h", gold_regfile[i]);
    //     end
    // end

    // initial begin
    //     $warning();
    //     $error();
    //     $fatal(1, "TEST FATAL");
    // end

    // logic [7:0] a;
    // logic [3:0] b;

    // lint_test u_lint_test (
    //     .a,
    //     .b
    // );

    //parse the mem init files from the plusarg
    initial begin

        if (!$value$plusargs("FILE=%s", base_filename)) begin
            $error("Missing +FILE=<filename> plusarg, ex: if prog.s then enter 'prog'");
        end

        i_filename = $sformatf("./programs/%s_i.txt", base_filename);
        d_filename = $sformatf("./programs/%s_d.txt", base_filename);
        $readmemh(i_filename,cpu.imem.mem); // loading the memory
        $readmemh(d_filename,cpu.dmem.mem); // loading the memory

    end

    //wavedump
    initial begin
        $dumpfile("./logs/dump.vcd");
        $dumpvars();
    end

    cpu #(
        .EH_ADDR(32'h300)
    )cpu(
        .halt(halt),
        .clk(clk),
        .rst_(rst_)
    );

    initial begin

        clk <= 1'b0;
        rst_ <= 1'b0;
        #10 rst_ <= 1'b1;

        forever begin
            #10 clk = ~clk;
        end
    end

    always @(negedge clk) begin
        if (halt)
            #50
        $finish;
    end

    always @(negedge clk) begin
        // $display("pc: %h", top_cpu.cpu.pc_addr);
        // $display("regfile @ %0t", $time);
        // dump_regfile();
        // $write("========================\n\n\n");
    end

    final begin

        $writememh("./logs/dmem_dump.hex", top_cpu.cpu.dmem.mem);

        $display("final regfile");
        dump_regfile();

        assert(gold_regfile === top_cpu.cpu.regfile.mem) begin
            $display("regfiles match");

        end else begin 
            $display("expected regfile");
            dump_gold_regfile();

            for(int i = 0; i < 32; i++) begin
                if(gold_regfile[i] !== top_cpu.cpu.regfile.mem[i]) begin
                $display("%s mismatch, [gold, dut] = [%h, %h]", reg_names[i], gold_regfile[i], top_cpu.cpu.regfile.mem[i]);
                end
            end

            $error("\nbad regfile... expected regfile above");
        end
    end

    function void dump_regfile();
        for (int index = 0; index < 32; index++) begin

            if((index % 8) == 0 && (index != 0)) begin $write("\n"); end
            $write("\t%5s:%8h",reg_names[index], cpu.regfile.mem[index]);

        end $write("\n\n");
    endfunction

    function void dump_gold_regfile();
        for (int index = 0; index < 32; index++) begin

            if((index % 8) == 0 && (index != 0)) begin $write("\n"); end
            $write("\t%5s:%8h",reg_names[index], gold_regfile[index]);

        end $write("\n\n");
    endfunction
endmodule

