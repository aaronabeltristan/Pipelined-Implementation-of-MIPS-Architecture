module booth_encoder_radix4(
    input signed [32:0] multiplicand,
    input [2:0] window_size,
    output reg signed [63:0] partial_product
    );
    
    always @(*) begin
        case(window_size)
            3'b000, 3'b111: partial_product = 64'd0;
            3'b001, 3'b010: partial_product = multiplicand;
            3'b011:partial_product = multiplicand <<< 1;
            3'b100:partial_product = ~((multiplicand <<< 1)) + 1;
            3'b101, 3'b110:partial_product = ~(multiplicand) + 1;
            default: partial_product = 64'd0;
        endcase
    end
endmodule
