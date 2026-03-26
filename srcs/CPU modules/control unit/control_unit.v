module control_unit (
    input wire [5:0] opcode,

    // The nine control signals
    output reg reg_write,
    output reg mem_write,
    output reg mem_read,
    output reg reg_dst,
    output reg alu_src,
    output reg pc_src,
    output reg mem_to_reg,
    output reg [1:0] alu_op
);

    always @(*) begin
        case (opcode)
            6'b000000: begin // R-type
                reg_write = 1;
                mem_write = 0;
                mem_read = 0;
                reg_dst = 1;
                alu_src = 0;
                pc_src = 0;
                mem_to_reg = 0;
                alu_op = 2'b10; // ALU control will determine the exact operation based on funct
            end

            6'b100011: begin // lw
                reg_write = 1;
                mem_write = 0;
                mem_read = 1;
                reg_dst = 0;
                alu_src = 1;
                pc_src = 0;
                mem_to_reg = 1;
                alu_op = 2'b00; // ALU performs addition for address calculation
            end

            6'b101011: begin // sw
                reg_write = 0;
                mem_write = 1;
                mem_read = 0;
                reg_dst = 0; // Don't care
                alu_src = 1;
                pc_src = 0;
                mem_to_reg = 0; // Don't care
                alu_op = 2'b00; // ALU performs addition for address calculation
            end

            6'b000100: begin // beq
                reg_write = 0;
                mem_write = 0;
                mem_read = 0;
                reg_dst = 0; // Don't care
                alu_src = 0;
                pc_src = 1; // PC will be updated based on branch target
                mem_to_reg = 0; // Don't care
                alu_op = 2'b01; // ALU performs subtraction for comparison
            end

            6'b001000: begin // addi
                reg_write = 1;
                mem_write = 0;
                mem_read = 0;
                reg_dst = 0;
                alu_src = 1;
                pc_src = 0;
                mem_to_reg = 0;
                alu_op = 2'b00; // ALU performs addition
            end

            default: begin // Default case for unsupported opcodes
                reg_write = 0;
                mem_write = 0;
                mem_read = 0;
                reg_dst = 0;
                alu_src = 0;
                pc_src = 0;
                mem_to_reg = 0;
                alu_op = 2'b00; // Default to addition
            end

        endcase
    end


    
endmodule