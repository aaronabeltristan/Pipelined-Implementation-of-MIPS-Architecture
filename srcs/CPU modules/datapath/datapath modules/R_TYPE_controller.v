module R_TYPE_Controller (
    input      [2:0] ALUOp,    // from main control
    input      [5:0] Funct,    // funct field from IR
    output reg [3:0] alu_ctrl, // ALU Input Lines
    output reg       mul,
    output reg       div,
    output reg       is_signed,
    output reg       mflo,
    output reg       mfhi,
    output reg       mtlo,
    output reg       mthi,
    output reg       hi_write,
    output reg       lo_write,
    output reg       JR_taken  // Signal to the JR Mux
);
    
    // ALU Control Operation Codes
    parameter AND  = 4'b0000;
    parameter OR   = 4'b0001;
    parameter ADD  = 4'b0010;
    parameter SUB  = 4'b0110;
    parameter SLT  = 4'b0111;
    parameter SLTU = 4'b1000;
    parameter NOR  = 4'b1100;
    parameter SLL  = 4'b1010;
    parameter SRL  = 4'b1011;
    
    // I-type derived operations
    parameter I_TYPE_ADD    = ADD;
    parameter I_TYPE_AND    = AND;
    parameter I_TYPE_OR     = OR;
    parameter I_TYPE_BRANCH = SUB; // Branches use subtraction for comparison

    // MDU Control Signals

    always @(*) begin
        // Default values to prevent latches
        alu_ctrl = 4'b0000;
        JR_taken = 1'b0;
        mul       = 1'b0;
        div       = 1'b0;
        is_signed = 1'b0;
        mflo      = 1'b0;
        mfhi      = 1'b0;
        mtlo      = 1'b0;
        mthi      = 1'b0;
        hi_write  = 1'b0;
        lo_write  = 1'b0;

        case (ALUOp) 
            3'b000: alu_ctrl = I_TYPE_ADD;         // LW, SW, ADDI, ADDIU
            3'b001: alu_ctrl = I_TYPE_BRANCH;      // BEQ, BNE
            3'b010: begin                          // R-TYPE
                case (Funct)
                    6'b10_0000: alu_ctrl = ADD;    // ADD
                    6'b10_0001: alu_ctrl = ADD;    // ADDU
                    6'b10_0010: alu_ctrl = SUB;    // SUB
                    6'b10_0011: alu_ctrl = SUB;    // SUBU
                    6'b10_0100: alu_ctrl = AND;    // AND
                    6'b10_0101: alu_ctrl = OR;     // OR
                    6'b10_0111: alu_ctrl = NOR;    // NOR
                    6'b10_1010: alu_ctrl = SLT;    // SLT
                    6'b10_1011: alu_ctrl = SLTU;   // SLTU
                    6'b00_0000: alu_ctrl = SLL;    // SLL
                    6'b00_0010: alu_ctrl = SRL;    // SRL
                    6'b00_1000: JR_taken = 1'b1;   // JR (Jump Register)
                    
                    
                    6'b01_1000: begin // MULT
                        mul = 1'b1;
                        is_signed = 1'b1;   
                        hi_write = 1'b1;
                        lo_write = 1'b1; 
                    end
                    6'b01_1001: begin // MULTU
                        mul = 1'b1;
                        is_signed = 1'b0; 
                        hi_write = 1'b1;
                        lo_write = 1'b1;   
                    end
                    6'b01_1010: begin // DIV
                        div = 1'b1;
                        is_signed = 1'b1;   
                        hi_write = 1'b1;
                        lo_write = 1'b1;     
                    end
                    6'b01_1011: begin // DIVU
                        div = 1'b1;
                        is_signed = 1'b0;    
                        hi_write = 1'b1;
                        lo_write = 1'b1;
                    end
                    6'b01_0000: mfhi = 1'b1; // MFHI
                    6'b01_0001: begin        // MTHI
                        mthi = 1'b1; 
                        hi_write = 1'b1;
                    end
                    6'b01_0010: mflo = 1'b1; // MFLO
                    6'b01_0011: begin        // MTLO
                        mtlo = 1'b1; 
                        lo_write = 1'b1;
                    end
                    default:    alu_ctrl = 4'b0000;
                endcase
            end
            3'b011:  alu_ctrl = I_TYPE_AND;        // ANDI
            3'b100:  alu_ctrl = I_TYPE_OR;         // ORI
            
            default: alu_ctrl = 4'b0000;
        endcase
    end
endmodule