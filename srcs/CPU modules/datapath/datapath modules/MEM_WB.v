module MEM_WB (
    input wire clk,
    input wire rst,
    
    // WB control signals
    input wire       cu_mem_reg_write,
    input wire [1:0] cu_mem_mem_to_reg, // Match 2-bit width for Mux selection

    // Datapath related inputs
    input wire [31:0] data_from_memory,
    input wire [31:0] mem_alu_result,
    input wire [31:0] mem_pc_plus4,    // Added to support JAL (Write PC+4 to $ra)
    input wire [4:0]  mem_write_reg,

    // Datapath outputs to WB stage
    output reg [31:0] wb_data_from_memory,
    output reg [31:0] wb_alu_result,
    output reg [31:0] wb_pc_plus4,
    output reg [4:0]  wb_write_reg,

    // Control signal outputs to WB stage
    output reg        cu_wb_reg_write,
    output reg [1:0]  cu_wb_mem_to_reg
);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            // Reset datapath
            wb_data_from_memory <= 32'd0;
            wb_alu_result       <= 32'd0;
            wb_pc_plus4         <= 32'd0;
            wb_write_reg        <= 5'd0;

            // Reset control signals
            cu_wb_reg_write     <= 1'b0;
            cu_wb_mem_to_reg    <= 2'b00;
        end else begin
            // Pass datapath values to WB stage
            wb_data_from_memory <= data_from_memory;
            wb_alu_result       <= mem_alu_result;
            wb_pc_plus4         <= mem_pc_plus4;
            wb_write_reg        <= mem_write_reg;

            // Pass control signals to WB stage
            cu_wb_reg_write     <= cu_mem_reg_write;
            cu_wb_mem_to_reg    <= cu_mem_mem_to_reg;
        end
    end
    
endmodule