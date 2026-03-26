module ID_EX (
    input wire clk,
    input wire rst,

    // EX control signals
    input wire cu_id_ALU_src,
    input wire [1:0] cu_id_ALU_op,
    input wire cu_id_reg_dst,

    // MEM Control signals
    input wire cu_id_mem_read,
    input wire cu_id_mem_write,
    input wire cu_id_pc_src,

    // WB Control signals
    input wire cu_id_reg_write,
    input wire cu_id_mem_to_reg,

    // datapath related inputs
    input wire [31:0] id_data1,
    input wire [31:0] id_data2,
    input wire [31:0] id_immediate,
    input wire [4:0] id_rs,
    input wire [4:0] id_rt,
    input wire [4:0] id_rd,
    input wire [5:0] id_funct,
    input wire [4:0] id_shamt,
    input wire [31:0] id_pc_plus4,

    // datapath outputs to EX stage
    output reg [31:0] ex_data1,
    output reg [31:0] ex_data2,
    output reg [4:0] ex_rs,
    output reg [4:0] ex_rt,
    output reg [4:0] ex_rd,
    output reg [5:0] ex_funct,
    output reg [4:0] ex_shamt,
    output reg [31:0] ex_immediate,
    output reg [31:0] ex_pc_plus4,

    // control signal outputs to EX stage
    output reg cu_ex_ALU_src,
    output reg [1:0] cu_ex_ALU_op,
    output reg cu_ex_mem_read,
    output reg cu_ex_mem_write,
    output reg cu_ex_pc_src,
    output reg cu_ex_reg_dst,   
    output reg cu_ex_reg_write,
    output reg cu_ex_mem_to_reg
);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            // Reset datapath
            ex_data1 <= 32'd0;
            ex_data2 <= 32'd0;
            ex_rs <= 5'd0;
            ex_rt <= 5'd0;
            ex_rd <= 5'd0;
            ex_funct <= 6'd0;
            ex_immediate <= 32'd0;
            ex_pc_plus4 <= 32'd0;
            ex_shamt <= 5'd0;

            // Reset control
            cu_ex_ALU_src <= 1'b0;
            cu_ex_ALU_op <= 2'b00;
            cu_ex_mem_read <= 1'b0;
            cu_ex_mem_write <= 1'b0;
            cu_ex_pc_src <= 1'b0;
            cu_ex_reg_dst <= 1'b0;
            cu_ex_reg_write <= 1'b0;
            cu_ex_mem_to_reg <= 1'b0;

        end else begin
            // Latch datapath
            ex_data1 <= id_data1;
            ex_data2 <= id_data2;
            ex_rs <= id_rs;
            ex_rt <= id_rt;
            ex_rd <= id_rd;
            ex_funct <= id_funct;
            ex_shamt <= id_shamt;
            ex_immediate <= id_immediate;
            ex_pc_plus4 <= id_pc_plus4;

            // Latch control
            cu_ex_ALU_src <= cu_id_ALU_src;
            cu_ex_ALU_op <= cu_id_ALU_op;
            cu_ex_mem_read <= cu_id_mem_read;
            cu_ex_mem_write <= cu_id_mem_write;
            cu_ex_pc_src <= cu_id_pc_src;
            cu_ex_reg_write <= cu_id_reg_write;
            cu_ex_mem_to_reg <= cu_id_mem_to_reg;
            cu_ex_reg_dst <= cu_id_reg_dst;
        end
    end

endmodule