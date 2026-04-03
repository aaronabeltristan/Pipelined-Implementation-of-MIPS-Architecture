module msb_search (
    input wire [31:0] divisor,
    output wire [5:0] digit_position,
    output wire all_zero
);
    // This is implemented through a binary search
    // aims to reduce the iterative searching of the msb by halving it to two

    // most significant bit search
    wire stage1_sel; // checks msb if in upper or lower 16
    wire stage2_sel; // checks msb if in upper or lower 8 of stage 1
    wire stage3_sel; // checks msb if in upper or lower 4 of stage 2
    wire stage4_sel; // checks msb if in upper or lower 2 of stage 3
    wire stage5_sel; // checks msb if in upper or lower bit of stage 4

    // Bit holders
    wire [15:0] stage1_bits; // holds the range of 16 bits with msb in it
    wire [7:0] stage2_bits; // holds the range of 8 bits from stage 1 with msb in it
    wire [3:0] stage3_bits; // holds the range of 4 bits from stage 2 with msb in it
    wire [1:0] stage4_bits; // holds the range of 2 bits from stage 3 with msb in it

    // Checker for initial stage
    assign stage1_sel = (divisor[31:16] == 16'd0); // if this select line is 1, then it is in lower 16 bits
    
    mux2 #(.WIDTH(16)) stage1_mux (
        .sel(stage1_sel),
        .in0(divisor[31:16]),
        .in1(divisor[15:0]),
        .out(stage1_bits)
    );

    // Checker for second stage
    assign stage2_sel = (stage1_bits[15:8] == 8'd0); // if this select line is 1, then it is in lower 8 bits

    mux2 #(.WIDTH(8)) stage2_mux (
        .sel(stage2_sel),
        .in0(stage1_bits[15:8]),
        .in1(stage1_bits[7:0]),
        .out(stage2_bits)
    );

    // Checker for third stage
    assign stage3_sel = (stage2_bits[7:4] == 4'd0); // if this select line is 1, then it is in lower 4 bits

    mux2 #(.WIDTH(4)) stage3_mux (
        .sel(stage3_sel),
        .in0(stage2_bits[7:4]),
        .in1(stage2_bits[3:0]),
        .out(stage3_bits)
    );


    // Checker for fourth stage
    assign stage4_sel = (stage3_bits[3:2] == 2'd0); // if this select line is 1, then it is in lower 2 bits

    mux2 #(.WIDTH(2)) stage4_mux (
        .sel(stage4_sel),
        .in0(stage3_bits[3:2]),
        .in1(stage3_bits[1:0]),
        .out(stage4_bits)
    );

    // Checker for fifth (final) stage
    // If bit [1] is 0, then the leading 1 is at bit [0]
    assign stage5_sel = (stage4_bits[1] == 1'b0);

    // Result Assembly
    // These select lines are exactly the binary representation of how many shifts we need
    assign digit_position = {1'b0, stage1_sel, stage2_sel, stage3_sel, stage4_sel, stage5_sel};
    
    // Check if the whole thing was zero
    assign all_zero = (divisor == 32'd0);

endmodule