    module control_unit (
        input wire [5:0] opcode,
        input wire [5:0] funct,      // Added funct input for R-type/JR detection

        output reg reg_write,
        output reg mem_write,
        output reg mem_read, 
        output reg [1:0] reg_dst,    // 2-bit for $rt, $rd, or $31 // done
        output reg [1:0] alu_src, 
        output reg branch, // done
        output reg branchne, // done
        output reg jump, // done
        output reg [1:0] mem_to_reg, // 2-bit for ALU, MEM, or PC+4 
        output reg [2:0] alu_op      // 3-bit to match datapath_v2 - done
    );

        always @(*) begin
            // Default Values (Avoids Latches)
            reg_write  = 0; 
            mem_write  = 0; 
            mem_read   = 0;
            reg_dst    = 2'b00; 
            alu_src    = 2'b00; 
            branch     = 0;
            branchne   = 0; 
            jump       = 0; 
            mem_to_reg = 2'b00;
            alu_op     = 3'b000;

            case (opcode)
                6'b000000: begin // R-type
                    alu_op = 3'b010; // Tell R-Type Controller to decode Funct
                    
                    case (funct)
                        // 1. Instructions that DON'T write to Register File ($rd)
                        6'b001000, // JR
                        6'b011000, // MULT
                        6'b011001, // MULTU
                        6'b011010, // DIV
                        6'b011011, // DIVU
                        6'b010001, // MTHI
                        6'b010011: begin // MTLO
                            reg_write = 0;
                        end

                        // 2. Instructions that write HI/LO to Register File
                        6'b010000, // MFHI
                        6'b010010: begin // MFLO
                            reg_write  = 1;
                            reg_dst    = 2'b01; // Write to $rd
                            mem_to_reg = 2'b11; // Select W_hi_lo (in3) in your mux
                        end

                        // 3. Standard R-types (ADD, SUB, AND, OR, SLT, etc.)
                        default: begin
                            reg_write  = 1;
                            reg_dst    = 2'b01; // Write to $rd
                            mem_to_reg = 2'b00; // Select ALU Result (in0)
                        end
                    endcase
                end

                6'b100011: begin // lw
                    reg_write  = 1;
                    mem_read   = 1;
                    alu_src    = 2'b01;
                    mem_to_reg = 2'b01; // Select data from Memory
                    alu_op     = 3'b000; // Addition
                end

                6'b101011: begin // sw
                    mem_write  = 1;
                    alu_src    = 2'b01;
                    alu_op     = 3'b000; // Addition
                end

                6'b000100: begin // beq
                    branch     = 1;
                    alu_op     = 3'b001; // Subtraction
                end

                6'b000101: begin // bne
                    branchne   = 1;
                    alu_op     = 3'b001; // Subtraction
                end

                6'b000010: begin // j
                    jump       = 1;
                end

                6'b000011: begin // jal (Jump and Link)
                    reg_write  = 1;
                    jump       = 1;
                    reg_dst    = 2'b10; // Select register $31
                    mem_to_reg = 2'b10; // Select PC+4 to write
                end

                6'b001000: begin // addi
                    reg_write  = 1;
                    alu_src    = 2'b01;
                    alu_op     = 3'b000; // Addition
                end
                
                6'b001101: begin // ori
                    reg_write  = 1;
                    alu_src    = 2'b10;
                    alu_op     = 3'b100; // OR mode 
                end

                6'b001100: begin // andi
                    reg_write  = 1;
                    alu_src    = 2'b10;
                    alu_op     = 3'b011; // AND mode
                end

                6'b001111: begin // lui
                    alu_src    = 2'b11;
                    reg_write  = 1;
                    alu_op     = 3'b000;
                end

                default: ; // Defaults handled above
            endcase
        end
    endmodule