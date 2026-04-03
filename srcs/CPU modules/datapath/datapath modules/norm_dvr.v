module norm_dvr (
    input wire [31:0] divisor,
    input wire [5:0] shift_amount,
    output wire [31:0] normalized_divisor
);

    assign normalized_divisor = divisor << shift_amount;

endmodule