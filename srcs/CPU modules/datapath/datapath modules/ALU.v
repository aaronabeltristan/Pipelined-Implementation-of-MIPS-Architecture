module alu (
    input  [31:0] A,
    input  [31:0] B,
    input  [4:0] shamt,
    input  [3:0] alu_ctrl,
    output reg [31:0] result
);

    always @(*) begin
        case(alu_ctrl)
            4'b0000: result = A & B;            // AND (R-type), ANDI (I-type)
            4'b0001: result = A | B;            // OR (R-type), ORI (I-type)
            4'b0010: result = A + B;            // ADD, ADDU (R-type), ADDI, ADDIU, LW, SW (I-type/address calc)
            4'b0110: result = A - B;            // SUB, SUBU (R-type), BEQ, BNE (I-type, comparison)
            4'b0111: result = ($signed(A) < $signed(B)) ? 32'b1 : 32'b0; // SLT (R-type only)
            4'b1000: result = (A < B) ? 32'b1 : 32'b0;                    // SLTU (R-type only)
            4'b1100: result = ~(A | B);          // NOR (R-type)
            4'b1010: result = B << shamt;        // SLL (R-type shift)
            4'b1011: result = B >> shamt;        // SRL (R-type shift)
            default: result = 32'hDEAD_DEAD;     // Invalid / undefined ALU control
        endcase
    end
endmodule