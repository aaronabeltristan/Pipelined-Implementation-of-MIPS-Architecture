module MDU (
    input         clk,
    input         rst,
    input         start,
    input         MUL,
    input         DIV,
    input         signed_mode,
    input  [31:0] rs,
    input  [31:0] rt,
    output [63:0] product,
    output [31:0] quotient,
    output [31:0] remainder,
    output        busy
);

    wire mul_busy, div_busy;

    assign busy = (mul_busy | div_busy) ? 1'b1: 1'b0;

    multiplier Multiplier (
        .clk (clk),
        .start (MUL && start),
        .is_signed (signed_mode),
        .multiplicand (rs),
        .multiplier (rt),
        .product (product),
        .busy(mul_busy)
    );

    divider Divider (
        .clk          (clk),
        .rst          (rst),
        .start        (DIV && start),
        .signed_op  (signed_mode),
        .dividend     (rs),
        .divisor      (rt),
        .quotient     (quotient),
        .remainder    (remainder),
        .busy         (div_busy)
    );

endmodule