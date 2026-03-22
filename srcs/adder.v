module adder #(parameter WIDTH = 32) (
    input [WIDTH-1:0] a,
    input [WIDTH-1:0] b,
    output reg [WIDTH-1:0] sum
);
    always @(*) begin
        sum = a + b; // Perform addition
    end
endmodule