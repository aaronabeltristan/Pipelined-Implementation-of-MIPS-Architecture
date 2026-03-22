module alu (
    input [31:0] a,
    input [31:0] b,
    input [4:0] alu_control,
    input [4:0] shamt,
    output reg [31:0] result,
    output reg zero,
    output reg carry_out,
    output reg overflow
);
    wire [32:0] add_result;
    wire [32:0] sub_result;

    // Extended arithmetic to detect overflow and carry
    assign add_result = {1'b0, a} + {1'b0, b};
    assign sub_result = {1'b0, a} - {1'b0, b};

    always @(*) begin
        case (alu_control)
            // Logical Operations
            5'b00000: begin
                result = a & b;                                    // AND
                carry_out = 1'b0;
                overflow = 1'b0;
            end
            
            5'b00001: begin
                result = a | b;                                    // OR
                carry_out = 1'b0;
                overflow = 1'b0;
            end
            
            5'b00100: begin
                result = a ^ b;                                    // XOR
                carry_out = 1'b0;
                overflow = 1'b0;
            end
            
            5'b00101: begin
                result = ~(a | b);                                 // NOR
                carry_out = 1'b0;
                overflow = 1'b0;
            end
            
            // Arithmetic Operations (ADD/SUB)
            5'b00010: begin
                result = add_result[31:0];                         // ADD
                carry_out = add_result[32];
                overflow = (a[31] == b[31]) && (a[31] != result[31]);
            end
            
            5'b00011: begin
                result = sub_result[31:0];                         // SUB
                carry_out = sub_result[32];
                overflow = (a[31] != b[31]) && (a[31] != result[31]);
            end
            
            // Set Less Than Operations
            5'b00110: begin
                result = ($signed(a) < $signed(b)) ? 32'b1 : 32'b0; // SLT (signed)
                carry_out = 1'b0;
                overflow = 1'b0;
            end
            
            5'b00111: begin
                result = (a < b) ? 32'b1 : 32'b0;                 // SLTU (unsigned)
                carry_out = 1'b0;
                overflow = 1'b0;
            end
            
            // Shift Operations using shamt
            5'b01000: begin
                result = a << shamt;                               // SLL (Shift Left Logical)
                carry_out = 1'b0;
                overflow = 1'b0;
            end
            
            5'b01001: begin
                result = a >> shamt;                               // SRL (Shift Right Logical)
                carry_out = 1'b0;
                overflow = 1'b0;
            end
            
            5'b01010: begin
                result = $signed(a) >>> shamt;                     // SRA (Shift Right Arithmetic)
                carry_out = 1'b0;
                overflow = 1'b0;
            end
            
            // Pass-through operations
            5'b01011: begin
                result = a;                                        // PASSA
                carry_out = 1'b0;
                overflow = 1'b0;
            end
            
            5'b01100: begin
                result = b;                                        // PASSB
                carry_out = 1'b0;
                overflow = 1'b0;
            end
            
            default: begin
                result = 32'b0;
                carry_out = 1'b0;
                overflow = 1'b0;
            end
        endcase
    end 

    always @(*) begin
        zero = (result == 32'b0) ? 1'b1 : 1'b0;
    end
    
endmodule