module EX_MEM (
    input wire clk,
    input wire rst,

    // MEM control signals
    input wire       cu_ex_mem_read,
    input wire       cu_ex_mem_write,

    // WB control signals
    input wire       cu_ex_reg_write,
    input wire [1:0] cu_ex_mem_to_reg,

    // Datapath related inputs
    input wire [31:0] ex_alu_result,
    input wire [31:0] ex_data2,        
    input wire [4:0]  ex_write_reg,
    input wire [31:0] ex_pc_plus4,     // <--- Added for JAL support

    // Datapath outputs to MEM stage
    output reg [31:0] mem_alu_result,
    output reg [31:0] mem_data2,
    output reg [4:0]  mem_write_reg,
    output reg [31:0] mem_pc_plus4,    // <--- Added for JAL support
    
    // Control signal outputs to MEM stage
    output reg       cu_mem_mem_read,
    output reg       cu_mem_mem_write,
    output reg       cu_mem_reg_write,
    output reg [1:0] cu_mem_mem_to_reg
);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            mem_alu_result    <= 32'd0;
            mem_data2         <= 32'd0;
            mem_write_reg     <= 5'd0;
            mem_pc_plus4      <= 32'd0; // <--- Reset

            cu_mem_mem_read   <= 1'b0;
            cu_mem_mem_write  <= 1'b0;
            cu_mem_reg_write  <= 1'b0;
            cu_mem_mem_to_reg <= 2'b00;
        end else begin
            mem_alu_result    <= ex_alu_result;
            mem_data2         <= ex_data2;
            mem_write_reg     <= ex_write_reg;
            mem_pc_plus4      <= ex_pc_plus4; // <--- Latch

            cu_mem_mem_read   <= cu_ex_mem_read;
            cu_mem_mem_write  <= cu_ex_mem_write;
            cu_mem_reg_write  <= cu_ex_reg_write;
            cu_mem_mem_to_reg <= cu_ex_mem_to_reg;
        end
    end
endmodule