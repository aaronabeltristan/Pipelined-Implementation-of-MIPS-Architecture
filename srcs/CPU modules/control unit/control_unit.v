    module control_unit (
        input wire [5:0] opcode,
        input wire [5:0] funct,      // Added funct input for R-type/JR detection

        output reg reg_write,
        output reg mem_write,
        output reg mem_read,
        output reg [1:0] reg_dst,    // 2-bit for $rt, $rd, or $31
        output reg [1:0] alu_src,
        output reg branch,
        output reg branchne,
        output reg jump,
        output reg [1:0] mem_to_reg, // 2-bit for ALU, MEM, or PC+4
        output reg [2:0] alu_op      // 3-bit to match datapath_v2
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
                    // Specific check for JR (funct 0x08)
                    if (funct == 6'b001000) begin
                        reg_write = 0; // JR doesn't write to registers
                        jump      = 0; // datapath uses jr_taken from R-Type controller
                    end else begin
                        reg_write  = 1;
                        reg_dst    = 2'b01; // Write to $rd
                        alu_op     = 3'b010; // R-type ALU mode
                    end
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

                default: ; // Defaults handled above
            endcase
        end
    endmodule