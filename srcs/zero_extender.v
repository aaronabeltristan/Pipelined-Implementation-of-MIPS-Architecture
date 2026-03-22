module zero_extender (
    input [15:0] in,
    output reg [31:0] out
);
    always @(*) begin
        out = {16{1'b0}, in[15:0]}; // Zero-extend the input to 32 bits
    end
    
endmodule