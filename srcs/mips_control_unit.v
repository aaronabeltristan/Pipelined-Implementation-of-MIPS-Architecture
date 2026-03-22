module mips_control_unit (
    input [5:0] opcode,
    output reg [1:0] ALUOp,
    output reg alu_src,
    output reg reg_write,
    output reg mem_read,
    output reg mem_write,
    output reg mem_to_reg,
    output reg branch,
    output reg jump
);

    always @(*) begin
        // Default: no operation
        ALUOp = 2'b00;
        alu_src = 1'b0;
        reg_write = 1'b0;
        mem_read = 1'b0;
        mem_write = 1'b0;
        mem_to_reg = 1'b0;
        branch = 1'b0;
        jump = 1'b0;
        
        case (opcode)
            // ==================== R-Type Instructions ====================
            6'b000000: begin
                // R-type: ADD, SUB, AND, OR, XOR, NOR, SLT, SLTU, SLL, SRL, SRA, etc.
                ALUOp = 2'b10;      // R-type: funct field determines operation
                alu_src = 1'b0;     // Use register source
                reg_write = 1'b1;   // Write result to register
                mem_read = 1'b0;
                mem_write = 1'b0;
                mem_to_reg = 1'b0;  // Write ALU result to register
                branch = 1'b0;
                jump = 1'b0;
            end
            
            // ==================== I-Type Load ====================
            6'b100011: begin
                // LW (Load Word) - $rt = M[$rs + offset]
                ALUOp = 2'b00;      // Add immediate
                alu_src = 1'b1;     // Use immediate (offset)
                reg_write = 1'b1;   // Write to $rt
                mem_read = 1'b1;    // Read from memory
                mem_write = 1'b0;
                mem_to_reg = 1'b1;  // Write memory data to register
                branch = 1'b0;
                jump = 1'b0;
            end
            
            // ==================== I-Type Store ====================
            6'b101011: begin
                // SW (Store Word) - M[$rs + offset] = $rt
                ALUOp = 2'b00;      // Add immediate
                alu_src = 1'b1;     // Use immediate (offset)
                reg_write = 1'b0;   // No register write
                mem_read = 1'b0;
                mem_write = 1'b1;   // Write to memory
                mem_to_reg = 1'b0;
                branch = 1'b0;
                jump = 1'b0;
            end
            
            // ==================== I-Type Arithmetic ====================
            6'b001000: begin
                // ADDI (Add Immediate) - $rt = $rs + offset
                ALUOp = 2'b00;      // Add immediate
                alu_src = 1'b1;     // Use immediate
                reg_write = 1'b1;   // Write result to $rt
                mem_read = 1'b0;
                mem_write = 1'b0;
                mem_to_reg = 1'b0;  // Write ALU result
                branch = 1'b0;
                jump = 1'b0;
            end
            
            6'b001001: begin
                // ADDIU (Add Immediate Unsigned)
                ALUOp = 2'b00;      // Add immediate
                alu_src = 1'b1;     // Use immediate
                reg_write = 1'b1;
                mem_read = 1'b0;
                mem_write = 1'b0;
                mem_to_reg = 1'b0;
                branch = 1'b0;
                jump = 1'b0;
            end
            
            // ==================== I-Type Logical ====================
            6'b001100: begin
                // ANDI (AND Immediate)
                ALUOp = 2'b00;      // Use ALU for AND
                alu_src = 1'b1;     // Use immediate
                reg_write = 1'b1;
                mem_read = 1'b0;
                mem_write = 1'b0;
                mem_to_reg = 1'b0;
                branch = 1'b0;
                jump = 1'b0;
            end
            
            6'b001101: begin
                // ORI (OR Immediate)
                ALUOp = 2'b00;      // Use ALU for OR
                alu_src = 1'b1;     // Use immediate
                reg_write = 1'b1;
                mem_read = 1'b0;
                mem_write = 1'b0;
                mem_to_reg = 1'b0;
                branch = 1'b0;
                jump = 1'b0;
            end
            
            6'b001110: begin
                // XORI (XOR Immediate)
                ALUOp = 2'b00;      // Use ALU for XOR
                alu_src = 1'b1;     // Use immediate
                reg_write = 1'b1;
                mem_read = 1'b0;
                mem_write = 1'b0;
                mem_to_reg = 1'b0;
                branch = 1'b0;
                jump = 1'b0;
            end
            
            6'b001010: begin
                // SLTI (Set Less Than Immediate)
                ALUOp = 2'b00;      // Use ALU for SLT
                alu_src = 1'b1;     // Use immediate
                reg_write = 1'b1;
                mem_read = 1'b0;
                mem_write = 1'b0;
                mem_to_reg = 1'b0;
                branch = 1'b0;
                jump = 1'b0;
            end
            
            6'b001011: begin
                // SLTIU (Set Less Than Immediate Unsigned)
                ALUOp = 2'b00;      // Use ALU for SLTU
                alu_src = 1'b1;     // Use immediate
                reg_write = 1'b1;
                mem_read = 1'b0;
                mem_write = 1'b0;
                mem_to_reg = 1'b0;
                branch = 1'b0;
                jump = 1'b0;
            end
            
            // ==================== I-Type Load Upper Immediate ====================
            6'b001111: begin
                // LUI (Load Upper Immediate) - $rt = offset << 16
                ALUOp = 2'b00;      // Use ALU for shift/move
                alu_src = 1'b1;     // Use immediate
                reg_write = 1'b1;
                mem_read = 1'b0;
                mem_write = 1'b0;
                mem_to_reg = 1'b0;
                branch = 1'b0;
                jump = 1'b0;
            end
            
            // ==================== I-Type Branch ====================
            6'b000100: begin
                // BEQ (Branch if Equal) - if ($rs == $rt) PC += offset
                ALUOp = 2'b01;      // Branch: subtract for equality check
                alu_src = 1'b0;     // Use register source
                reg_write = 1'b0;   // No register write
                mem_read = 1'b0;
                mem_write = 1'b0;
                mem_to_reg = 1'b0;
                branch = 1'b1;      // Branch instruction
                jump = 1'b0;
            end
            
            6'b000101: begin
                // BNE (Branch if Not Equal) - if ($rs != $rt) PC += offset
                ALUOp = 2'b01;      // Branch: subtract for equality check
                alu_src = 1'b0;     // Use register source
                reg_write = 1'b0;   // No register write
                mem_read = 1'b0;
                mem_write = 1'b0;
                mem_to_reg = 1'b0;
                branch = 1'b1;      // Branch instruction
                jump = 1'b0;
            end
            
            6'b000110: begin
                // BLEZ (Branch if Less Than or Equal Zero)
                ALUOp = 2'b01;      // Branch operation
                alu_src = 1'b0;
                reg_write = 1'b0;
                mem_read = 1'b0;
                mem_write = 1'b0;
                mem_to_reg = 1'b0;
                branch = 1'b1;
                jump = 1'b0;
            end
            
            6'b000111: begin
                // BGTZ (Branch if Greater Than Zero)
                ALUOp = 2'b01;      // Branch operation
                alu_src = 1'b0;
                reg_write = 1'b0;
                mem_read = 1'b0;
                mem_write = 1'b0;
                mem_to_reg = 1'b0;
                branch = 1'b1;
                jump = 1'b0;
            end
            
            // ==================== J-Type Jump ====================
            6'b000010: begin
                // J (Jump) - PC = {PC[31:28], address, 2'b00}
                ALUOp = 2'b00;      // No ALU operation needed
                alu_src = 1'b0;
                reg_write = 1'b0;   // No register write
                mem_read = 1'b0;
                mem_write = 1'b0;
                mem_to_reg = 1'b0;
                branch = 1'b0;
                jump = 1'b1;        // Jump instruction
            end
            
            6'b000011: begin
                // JAL (Jump and Link) - $ra = PC + 4; PC = jump_address
                ALUOp = 2'b00;
                alu_src = 1'b0;
                reg_write = 1'b1;   // Write return address to $ra
                mem_read = 1'b0;
                mem_write = 1'b0;
                mem_to_reg = 1'b0;
                branch = 1'b0;
                jump = 1'b1;        // Jump instruction
            end
            
            6'b010000: begin
                // REGIMM - Contains additional rt field to specify instruction
                // BLTZ, BGEZ, BLTZAL, BGEZAL
                ALUOp = 2'b01;      // Branch operation
                alu_src = 1'b0;
                reg_write = 1'b0;
                mem_read = 1'b0;
                mem_write = 1'b0;
                mem_to_reg = 1'b0;
                branch = 1'b1;
                jump = 1'b0;
            end
            
            // ==================== Default Case ====================
            default: begin
                // Invalid/unsupported opcode
                ALUOp = 2'b00;
                alu_src = 1'b0;
                reg_write = 1'b0;
                mem_read = 1'b0;
                mem_write = 1'b0;
                mem_to_reg = 1'b0;
                branch = 1'b0;
                jump = 1'b0;
            end
        endcase
    end

endmodule
