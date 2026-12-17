module lint_test(
    output logic [7:0] a,
    output logic [3:0] b
);

    logic unused_signal;
    logic c, d;

    assign b = a;             // WIDTH warning
    //assign a = undeclared;    // Error
    assign a = '0;    
    // assign c = undeclared;
    // assign d = undeclared;

endmodule