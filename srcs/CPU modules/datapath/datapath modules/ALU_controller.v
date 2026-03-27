module ALU_controller (
    input wire [5:0] funct,
    input wire [1:0] ALU_op,
    output reg [3:0] ALU_control
);

    always @(*) begin
        case (ALU_op)
            2'b00: ALU_control = 4'b0010; // LW/SW (add)
            2'b01: ALU_control = 4'b0110; // BEQ (subtract)
            2'b10: begin // R-type
                case (funct)
                    6'b100000: ALU_control = 4'b0010; // ADD
                    6'b100010: ALU_control = 4'b0110; // SUB
                    6'b100100: ALU_control = 4'b0000; // AND
                    6'b100101: ALU_control = 4'b0001; // OR
                    6'b101010: ALU_control = 4'b0111; // SLT
                    6'b000000: ALU_control = 4'b1010; // SLL
                    6'b000010: ALU_control = 4'b1011; // SRL    
                    default:   ALU_control = 4'bxxxx; // undefined for invalid funct
                endcase
            end
            2'b11: ALU_control = 4'b0000;// andi
            default: ALU_control = 4'bxxxx; // undefined for invalid ALU_op
        endcase
    end
    
endmodule