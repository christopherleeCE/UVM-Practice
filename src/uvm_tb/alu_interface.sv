
//for localparams
import cpu_pkg::*;

interface alu_interface(input bit clk);


    logic [BW-1:0]        data1;
    logic [BW-1:0]        data2;
    logic [ALU_OP_BW-1:0] alu_op;
    logic [SHAMT_BW-1:0]  shamt;
    logic [BW-1:0]        alu_out;

    //input to the interface from dut, sample irhgt b4 clk edge
    clocking mntr_cb @(posedge clk);
        default input #1step;

        //input to cb, generages mntr_cb.* sigs on the output that
        //are samples of the the inputs right b4 the clk edge
        input data1, data2, alu_op, shamt, alu_out;
    endclocking

endinterface