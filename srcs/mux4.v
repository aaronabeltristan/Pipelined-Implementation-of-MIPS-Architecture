module mux4 #(parameter WIDTH = 32) (
    input [1:0] isel,
    input [WIDTH-1:0] in0,
    input [WIDTH-1:0] in1,
    input [WIDTH-1:0] in2,
    input [WIDTH-1:0] in3,
    output reg [WIDTH-1:0] out
);
    always @(*) begin
        case (isel)
            2'b00: out = in0; // Select in0 when isel is 0
            2'b01: out = in1; // Select in1 when isel is 1
            2'b10: out = in2; // Select in2 when isel is 2
            2'b11: out = in3; // Select in3 when isel is 3
            default: out = {WIDTH{1'bx}}; // Undefined state
        endcase
    end

endmodule