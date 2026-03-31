module MEM_WB (
    input wire clk,
    input wire rst,
    
    // WB control signals
    input wire       cu_mem_reg_write,
    input wire [1:0] cu_mem_mem_to_reg, // Match 2-bit width for Mux selection
    
    input wire       ru_mem_hi_write,
    input wire       ru_mem_lo_write,
    input wire       ru_mem_mflo,
    input wire       ru_mem_mfhi,


    // Datapath related inputs
    input wire [31:0] data_from_memory,
    input wire [31:0] mem_alu_result,
    input wire [31:0] mem_pc_plus4,    // Added to support JAL (Write PC+4 to $ra)
    input wire [4:0]  mem_write_reg,
    input wire [31:0] mem_result_lo,
    input wire [31:0] mem_result_hi,
    input wire [31:0] mem_hi_lo,
    

    // Datapath outputs to WB stage
    output reg [31:0] wb_data_from_memory,
    output reg [31:0] wb_alu_result,
    output reg [31:0] wb_pc_plus4,
    output reg [4:0]  wb_write_reg,
    output reg [31:0] wb_result_lo,
    output reg [31:0] wb_result_hi,
    output reg [31:0] wb_hi_lo,

    // Control signal outputs to WB stage
    output reg        cu_wb_reg_write,
    output reg [1:0]  cu_wb_mem_to_reg,
    output reg        ru_wb_hi_write,
    output reg        ru_wb_lo_write,
    output reg        ru_wb_mflo,
    output reg        ru_wb_mfhi
);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            // Reset datapath
            wb_data_from_memory <= 32'd0;
            wb_alu_result       <= 32'd0;
            wb_pc_plus4         <= 32'd0;
            wb_write_reg        <= 5'd0;
            wb_result_lo        <= 32'd0;
            wb_result_hi        <= 32'd0;
            wb_hi_lo            <= 32'd0;

            // Reset control signals
            cu_wb_reg_write     <= 1'b0;
            cu_wb_mem_to_reg    <= 2'b00;

            ru_wb_hi_write      <= 1'b0;
            ru_wb_lo_write      <= 1'b0;
            ru_wb_mflo          <= 1'b0;
            ru_wb_mfhi          <= 1'b0;

        end else begin
            // Pass datapath values to WB stage
            wb_data_from_memory <= data_from_memory;
            wb_alu_result       <= mem_alu_result;
            wb_pc_plus4         <= mem_pc_plus4;
            wb_write_reg        <= mem_write_reg;
            wb_result_lo        <= mem_result_lo;
            wb_result_hi        <= mem_result_hi;
            wb_hi_lo            <= mem_hi_lo;

            // Pass control signals to WB stage
            cu_wb_reg_write     <= cu_mem_reg_write;
            cu_wb_mem_to_reg    <= cu_mem_mem_to_reg;

            ru_wb_hi_write      <= ru_mem_hi_write;
            ru_wb_lo_write      <= ru_mem_lo_write;
            ru_wb_mflo          <= ru_mem_mflo;
            ru_wb_mfhi          <= ru_mem_mfhi;
        end
    end
    
endmodule