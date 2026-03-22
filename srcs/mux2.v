module mux2 #(parameter WIDTH = 32) (
    input isel,
    input [WIDTH-1:0] in0,
    input [WIDTH-1:0] in1,
    output reg [WIDTH-1:0] out
);
    always @(*) begin
        case (isel)
            1'b0: out = in0; // Select in0 when isel is 0
            1'b1: out = in1; // Select in1 when isel is 1
            default: out = {WIDTH{1'bx}}; // Undefined state
        endcase
    end

endmodule