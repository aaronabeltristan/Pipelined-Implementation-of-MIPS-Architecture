module mux8 #(parameter WIDTH = 32) (
    input [2:0] isel,
    input [WIDTH-1:0] in0,
    input [WIDTH-1:0] in1,
    input [WIDTH-1:0] in2,
    input [WIDTH-1:0] in3,
    input [WIDTH-1:0] in4,
    input [WIDTH-1:0] in5,
    input [WIDTH-1:0] in6,
    input [WIDTH-1:0] in7,
    output reg [WIDTH-1:0] out
);
    always @(*) begin
        case (isel)
            3'b000: out = in0; // Select in0 when isel is 0
            3'b001: out = in1; // Select in1 when isel is 1
            3'b010: out = in2; // Select in2 when isel is 2
            3'b011: out = in3; // Select in3 when isel is 3
            3'b100: out = in4; // Select in4 when isel is 4
            3'b101: out = in5; // Select in5 when isel is 5
            3'b110: out = in6; // Select in6 when isel is 6
            3'b111: out = in7; // Select in7 when isel is 7
            default: out = {WIDTH{1'bx}}; // Undefined state
        endcase
    end

endmodule