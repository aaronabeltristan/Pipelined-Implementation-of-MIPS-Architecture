module sign_correction (
    input clk,
    input rst,

    input start,
    input done,
    input is_signed,
    input [1:0] op,
    input [31:0] rs,
    input [31:0] rt,
    input [31:0] quotient,
    input [31:0] remainder,
    
    output [1:0] start_calc,
    output [1:0] prev_op,
    output [32:0] signed_rs,
    output [32:0] signed_rt,
    output [31:0] signed_q,
    output [31:0] signed_r
);

    reg rs_was_neg;
    reg rt_was_neg;
    reg last_is_signed;
    reg [1:0] previous_op;

    // --- 1. PRE-PROCESSING (Combinational) ---
    // This removes the 1-cycle delay at the start.
    // The math core gets the data the SAME cycle 'start' is asserted.
    assign start_calc = start ? op : 2'b00;
    
    assign signed_rs = (op == 2'b10) ? (is_signed ? {rs[31], rs} : {1'b0, rs}) :
                       (op == 2'b01) ? (is_signed && rs[31] ? (~rs + 1'b1) : {1'b0, rs}) : 33'd0;

    assign signed_rt = (op == 2'b10) ? (is_signed ? {rt[31], rt} : {1'b0, rt}) :
                       (op == 2'b01) ? (is_signed && rt[31] ? (~rt + 1'b1) : {1'b0, rt}) : 33'd0;

    // --- 2. SIGN LATCHING (Sequential) ---
    // We still need to remember the signs for when the divider finishes.
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            rs_was_neg <= 1'b0;
            rt_was_neg <= 1'b0;
            last_is_signed <= 1'b0;
        end else if (start) begin
            last_is_signed <= is_signed;
            previous_op <= op;
            rs_was_neg <= is_signed && rs[31];
            rt_was_neg <= is_signed && rt[31];
        end
    end

    // --- 3. POST-PROCESSING (Combinational) ---
    // This removes the 1-cycle delay at the end.
    // The 'result' bus updates the moment 'done' is asserted.
    assign prev_op = previous_op;

    assign signed_q = (last_is_signed) ? 
                      ((rs_was_neg ^ rt_was_neg) ? (~quotient + 1'b1) : quotient) : 
                      quotient;

    assign signed_r = (last_is_signed) ? 
                      (rs_was_neg ? (~remainder + 1'b1) : remainder) : 
                      remainder;

endmodule