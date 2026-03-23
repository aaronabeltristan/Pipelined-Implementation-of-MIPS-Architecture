module ALU (
    input  [31:0] A,
    input  [31:0] B,
    input  [4:0] shamt,
    input  [3:0] alu_ctrl,
    output reg [31:0] result,
    output zero
);
    assign zero = (result == 32'b0);

    always @(*) begin
        case(alu_ctrl)
            4'b0000:  result = A & B; // AND
            4'b0001:  result = A | B; // OR
            4'b0010:  result = A + B; // Add
            4'b0110:  result = A + ~(B+1); // Subtract
            4'b0111:  result = ($signed(A) < $signed(B)) ? 32'b1 : 32'b0; // Set on less than (signed)
            4'b1000:  result = (A < B) ? 32'b1 : 32'b0; // Set on less than (unsigned)
            4'b1100:  result = ~(A | B); // NOR
        endcase
    end
endmodule