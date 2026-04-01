module mdu (
    input           clk,
    input           rst,
    input           MUL,
    input           DIV,
    input           signed_mode,
    input  [31:0]   rs,
    input  [31:0]   rt,
    output [63:0]   result,
    output          busy
);

    wire mul_busy, div_busy;
    wire [63:0] product;
    wire [31:0] quotient, remainder, mdu_hi_out, mdu_lo_out;
    
    assign busy = mul_busy | div_busy;
    
    wire start_mul, start_div;

    // FSM to handle start pulse generation
    MDU_FSM mdu_start_logic (
        .clk(clk),
        .rst(rst),
        .busy(busy),
        .MUL(MUL),
        .DIV(DIV),
        .start_mul(start_mul),
        .start_div(start_div)
    );

    multiplier Multiplier (
        .clk (clk),
        .rst (rst),
        .start (start_mul),
        .is_signed (signed_mode),
        .multiplicand (rs),
        .multiplier (rt),
        .product (product),
        .busy(mul_busy)
    );

    divider Divider (
        .clk (clk),
        .rst (rst),
        .start (start_div),
        .signed_op (signed_mode),
        .dividend (rs),
        .divisor (rt),
        .quotient (quotient),
        .remainder (remainder),
        .busy(div_busy)
    );

    // Selector: 
    // 2'b10 (MUL=1, DIV=0) -> Select Multiply Product
    // 2'b01 (MUL=0, DIV=1) -> Select Divide Result
    
    // LO MUX: Holds Quotient or Low 32 bits of Product
    mux4 #(.WIDTH(32)) lo_mux (
        .sel({MUL, DIV}), 
        .in0(32'd0),            // 00: Idle
        .in1(quotient),         // 01: DIV
        .in2(product[31:0]),    // 10: MUL (Lower bits)
        .in3(32'd0),            // 11: Invalid/Both
        .out(mdu_lo_out)
    );

    // HI MUX: Holds Remainder or High 32 bits of Product
    mux4 #(.WIDTH(32)) hi_mux (
        .sel({MUL, DIV}),
        .in0(32'd0),            // 00: Idle
        .in1(remainder),        // 01: DIV
        .in2(product[63:32]),   // 10: MUL (Upper bits)
        .in3(32'd0),            // 11: Invalid/Both
        .out(mdu_hi_out)
    );
    
    assign result = {mdu_hi_out,mdu_lo_out};
    
endmodule