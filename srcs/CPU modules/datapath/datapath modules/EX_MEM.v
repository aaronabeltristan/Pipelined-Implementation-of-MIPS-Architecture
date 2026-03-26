module EX_MEM (
    input wire clk,
    input wire rst,
    // MEM control signals
    input wire cu_ex_mem_read,
    input wire cu_ex_mem_write,
    input wire cu_ex_pc_src,

    // WB control signals
    input wire cu_ex_reg_write,
    input wire cu_ex_mem_to_reg,

    // datapath related inputs
    input wire [31:0] ex_alu_result,
    input wire [31:0] ex_data2,
    input wire [4:0] ex_write_reg,
    input wire ex_zero,
    input wire [31:0] ex_pc_branch_target,

    // datapath outputs to MEM stage
    output reg [31:0] mem_alu_result,
    output reg [31:0] mem_data2,
    output reg [4:0] mem_write_reg,
    output reg mem_zero,
    output reg [31:0] mem_pc_branch_target,
    
    // control signal outputs to MEM stage
    output reg cu_mem_mem_read,
    output reg cu_mem_mem_write,
    output reg cu_mem_pc_src,
    output reg cu_mem_reg_write,
    output reg cu_mem_mem_to_reg
);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            // Reset datapath
            mem_alu_result <= 32'd0;
            mem_data2 <= 32'd0;
            mem_write_reg <= 5'd0;
            mem_zero <= 1'b0;
            mem_pc_branch_target <= 32'd0;

            // Reset control signals
            cu_mem_mem_read <= 1'b0;
            cu_mem_mem_write <= 1'b0;
            cu_mem_pc_src <= 1'b0;
            cu_mem_reg_write <= 1'b0;
            cu_mem_mem_to_reg <= 1'b0;
        end else begin
            // Pass datapath values to MEM stage
            mem_alu_result <= ex_alu_result;
            mem_data2 <= ex_data2;
            mem_write_reg <= ex_write_reg;
            mem_zero <= ex_zero;
            mem_pc_branch_target <= ex_pc_branch_target;

            // Pass control signals to MEM stage
            cu_mem_mem_read <= cu_ex_mem_read;
            cu_mem_mem_write <= cu_ex_mem_write;
            cu_mem_reg_write <= cu_ex_reg_write;
            cu_mem_mem_to_reg <= cu_ex_mem_to_reg;
            cu_mem_pc_src <= cu_ex_pc_src;
        end
    end
    
endmodule