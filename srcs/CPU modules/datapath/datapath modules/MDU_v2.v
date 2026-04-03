module MDU_v2(
    input wire clk,
    input wire rst,
    input wire [31:0] rs,          
    input wire [31:0] rt,          
    input wire signed_mode,        
    input wire start_mul,
    input wire start_div,
    output wire [63:0] result,
    output wire busy
);

    wire [1:0] op = {start_mul, start_div};
    wire start_any = start_mul | start_div;
    
    wire [1:0] start_calc;
    wire [32:0] s_rs, s_rt;
    wire [31:0] s_q, s_r;
    wire [31:0] raw_q, raw_r;
    wire [63:0] raw_prod;
    wire div_done, mul_done;

    sign_correction SC_UNIT (
        .clk(clk),
        .rst(rst),
        .start(start_any),
        .done(div_done), 
        .is_signed(signed_mode),
        .op(op),
        .rs(rs),
        .rt(rt),
        .quotient(raw_q),
        .remainder(raw_r),
        .start_calc(start_calc),
        .signed_rs(s_rs),
        .signed_rt(s_rt),
        .signed_q(s_q),
        .signed_r(s_r)
    );
    // 1 Cycle Latency
    multiplier_v2 MUL_UNIT (
        .clk(clk),
        .rst(rst),
        .start_mul(start_calc[1]),
        .multiplicand(s_rs),
        .multiplier(s_rt),
        .product(raw_prod),
        .done(mul_done)
    );

    // 16 Cycle Latency + 2 overhead from sign corrections
    radix4_restoring_division DIV_UNIT (
        .clk(clk),
        .rst(rst),
        .start(start_calc[0]),
        .DVD(s_rs[31:0]),
        .DVR(s_rt[31:0]),
        .Quotient(raw_q),
        .Remainder(raw_r),
        .done(div_done)
    );

    assign busy = start_div ? ~div_done : 1'b0;

    assign result = (op == 2'b10) ? raw_prod : 
                    (op == 2'b01) ? {s_r, s_q}:
                    {64{1'b0}};

endmodule

