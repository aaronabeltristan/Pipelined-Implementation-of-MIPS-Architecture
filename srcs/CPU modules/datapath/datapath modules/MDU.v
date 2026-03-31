module mdu (
    input          clk,
    input          rst,
    input          MUL,
    input          DIV,
    input          signed_mode,
    input  [31:0] rs,
    input  [31:0] rt,
    output [63:0] product,
    output [31:0] quotient,
    output [31:0] remainder,
    output busy
);

    wire mul_busy, div_busy;
    
    // busy is the OR of the sub-module busy signals
    assign busy = mul_busy | div_busy;

    reg op_running;

    // --- FIX: Remove !busy from these wires ---
    // This breaks the combinational path.
    wire can_start_mul = MUL && !op_running;
    wire can_start_div = DIV && !op_running;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            op_running <= 1'b0;
        end else if (busy) begin
            op_running <= 1'b1;
        end else begin
            op_running <= 1'b0;
        end
    end

    multiplier Multiplier (
        .clk (clk),
        .rst (rst),
        .start (can_start_mul),
        .is_signed (signed_mode),
        .multiplicand (rs),
        .multiplier (rt),
        .product (product),
        .busy(mul_busy)
    );

    divider Divider (
        .clk (clk),
        .rst (rst),
        .start (can_start_div),
        .signed_op (signed_mode),
        .dividend (rs),
        .divisor (rt),
        .quotient (quotient),
        .remainder (remainder),
        .busy(div_busy)
    );

endmodule