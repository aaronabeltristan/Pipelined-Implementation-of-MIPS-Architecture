module sign_extender (
    input [15:0] in,
    output reg [31:0] out
);
    always @(*) begin
        if (in[15]) begin
            out = {16{1'b1}, in[15:0]};
        end else begin
            out = {16{1'b0}, in[15:0]};
        end
    end
endmodule