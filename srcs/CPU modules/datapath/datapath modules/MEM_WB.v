module MEM_WB (
    input clk,
    input rst,
    
    // WB control signals
    input wire cu_mem_reg_write,
    input wire cu_mem_mem_to_reg,

    // datapath related inputs
    input wire [31:0] data_from_memory,
    input wire [31:0] mem_alu_result,
    input wire [4:0] mem_write_reg,

    // datapath outputs to WB stage
    output reg [31:0] wb_data_from_memory,
    output reg [31:0] wb_alu_result,
    output reg [4:0] wb_write_reg,

    // control signal outputs to WB stage
    output reg cu_wb_reg_write,
    output reg cu_wb_mem_to_reg
);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            // Reset datapath
            wb_data_from_memory <= 32'd0;
            wb_alu_result <= 32'd0;
            wb_write_reg <= 5'd0;

            // Reset control signals
            cu_wb_reg_write <= 1'b0;
            cu_wb_mem_to_reg <= 1'b0;
        end else begin
            // Pass datapath values to WB stage
            wb_data_from_memory <= data_from_memory;
            wb_alu_result <= mem_alu_result;
            wb_write_reg <= mem_write_reg;

            // Pass control signals to WB stage
            cu_wb_reg_write <= cu_mem_reg_write;
            cu_wb_mem_to_reg <= cu_mem_mem_to_reg;
        end
    end
    
endmodule