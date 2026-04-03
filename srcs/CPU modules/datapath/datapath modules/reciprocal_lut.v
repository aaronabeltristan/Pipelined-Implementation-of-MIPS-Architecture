// -------------------------
// Reciprocal LUT
// -------------------------
module reciprocal_lut (
    input  wire [4:0]  index,      // Bits [30:26] of normalized divisor
    output reg  [31:0] f0_guess    // Initial factor F0 (Q31)
);
    always @(*) begin
        case (index)
            5'd0:  f0_guess = 32'h7FFFFFFF;
            5'd1:  f0_guess = 32'd4164816772;
            5'd2:  f0_guess = 32'd4042322161;
            5'd3:  f0_guess = 32'd3926827242;
            5'd4:  f0_guess = 32'd3817748708;
            5'd5:  f0_guess = 32'd3714566310;
            5'd6:  f0_guess = 32'd3616814565;
            5'd7:  f0_guess = 32'd3524075730;
            5'd8:  f0_guess = 32'd3435973837;
            5'd9:  f0_guess = 32'd3352169597;
            5'd10: f0_guess = 32'd3272356035;
            5'd11: f0_guess = 32'd3196254732;
            5'd12: f0_guess = 32'd3123612579;
            5'd13: f0_guess = 32'd3054198966;
            5'd14: f0_guess = 32'd2987803336;
            5'd15: f0_guess = 32'd2924233053;
            5'd16: f0_guess = 32'd2863311531;
            5'd17: f0_guess = 32'd2804876601;
            5'd18: f0_guess = 32'd2748779069;
            5'd19: f0_guess = 32'd2694881441;
            5'd20: f0_guess = 32'd2643056798;
            5'd21: f0_guess = 32'd2593187801;
            5'd22: f0_guess = 32'd2545165805;
            5'd23: f0_guess = 32'd2498890063;
            5'd24: f0_guess = 32'd2454267026;
            5'd25: f0_guess = 32'd2411209710;
            5'd26: f0_guess = 32'd2369637129;
            5'd27: f0_guess = 32'd2329473788;
            5'd28: f0_guess = 32'd2290649225;
            5'd29: f0_guess = 32'd2253097598;
            5'd30: f0_guess = 32'd2216757314;
            5'd31: f0_guess = 32'd2181570690;
            default: f0_guess = 32'h7FFFFFFF; // Default 1.0
        endcase
    end
endmodule