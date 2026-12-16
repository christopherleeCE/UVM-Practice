
module equality import cpu_pkg::*; #(
    parameter BW = 32
)(
    output logic equal,
    output logic not_equal,
    input logic [BW-1:0] r1_data,
    input logic [BW-1:0] r2_data
);

    assign equal = (r1_data == r2_data);
    assign not_equal = ~equal;

endmodule

