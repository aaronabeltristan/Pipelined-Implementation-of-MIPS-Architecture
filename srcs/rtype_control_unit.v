module rtype_control_unit (
    input [1:0] ALUOp,
    input [5:0] funct,
    output reg [4:0] alu_control
);

    always @(*) begin
        // Only decode R-type instructions when ALUOp = 10 (2'b10)
        if (ALUOp == 2'b10) begin
            case (funct)
                // Arithmetic Operations
                6'b100000: alu_control = 5'b00010;  // ADD
                6'b100001: alu_control = 5'b00010;  // ADDU (same as ADD for unsigned)
                6'b100010: alu_control = 5'b00011;  // SUB
                6'b100011: alu_control = 5'b00011;  // SUBU (same as SUB for unsigned)
                
                // Logical Operations
                6'b100100: alu_control = 5'b00000;  // AND
                6'b100101: alu_control = 5'b00001;  // OR
                6'b100110: alu_control = 5'b00100;  // XOR
                6'b100111: alu_control = 5'b00101;  // NOR
                
                // Set Less Than Operations
                6'b101010: alu_control = 5'b00110;  // SLT (signed)
                6'b101011: alu_control = 5'b00111;  // SLTU (unsigned)
                
                // Shift Operations
                6'b000000: alu_control = 5'b01000;  // SLL (Shift Left Logical)
                6'b000010: alu_control = 5'b01001;  // SRL (Shift Right Logical)
                6'b000011: alu_control = 5'b01010;  // SRA (Shift Right Arithmetic)
                6'b000100: alu_control = 5'b01000;  // SLLV (Shift Left Logical Variable)
                6'b000110: alu_control = 5'b01001;  // SRLV (Shift Right Logical Variable)
                6'b000111: alu_control = 5'b01010;  // SRAV (Shift Right Arithmetic Variable)
                
                // Multiply/Divide
                6'b011000: alu_control = 5'b10000;  // MULT
                6'b011001: alu_control = 5'b10000;  // MULTU
                6'b011010: alu_control = 5'b10001;  // DIV
                6'b011011: alu_control = 5'b10001;  // DIVU
                
                // Jump Register
                6'b001000: alu_control = 5'b01011;  // JR
                6'b001001: alu_control = 5'b01011;  // JALR
                
                default: alu_control = 5'b00000;    // Default to AND
            endcase
        end else begin
            // For non-R-type (ALUOp != 10), default to AND
            alu_control = 5'b00000;
        end
    end

endmodule