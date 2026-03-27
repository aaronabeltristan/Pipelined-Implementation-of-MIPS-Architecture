module R_TYPE_Controller (
    input      [2:0] ALUOp,    // from main control
    input      [5:0] Funct,    // funct field from IR
    output reg [3:0] alu_ctrl, // ALU Input Lines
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

    // Fixed missing reg declarations that were causing errors
    /* reg HI_Or_LO;
    reg signed_mode;
    reg MUL;
    reg DIV;
    */

    always @(*) begin
        // Default values to prevent latches
        alu_ctrl = 4'b0000;
        JR_taken = 1'b0;
        /*
        signed_mode = 1'b0;
        MUL         = 1'b0;
        DIV         = 1'b0;
        */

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
                    
                    /* Commented out Multiplication/Division
                    6'b01_1000: MUL = 1'b1;        // MULT
                    6'b01_1010: DIV = 1'b1;        // DIV
                    */
                    default:    alu_ctrl = 4'b0000;
                endcase
            end
            3'b011:  alu_ctrl = I_TYPE_AND;        // ANDI
            3'b100:  alu_ctrl = I_TYPE_OR;         // ORI
            default: alu_ctrl = 4'b0000;
        endcase
    end
endmodule