module EX_MEM (
    input wire clk,
    input wire rst,
    input wire ex_mem_bubble,

    // MEM control signals
    input wire       cu_ex_mem_read,
    input wire       cu_ex_mem_write,

    input wire       ru_ex_mflo,
    input wire       ru_ex_mfhi,
    input wire       ru_ex_hi_write,
    input wire       ru_ex_lo_write,

    // WB control signals
    input wire       cu_ex_reg_write,
    input wire [1:0] cu_ex_mem_to_reg,

    // Datapath related inputs
    input wire [31:0] ex_alu_result,
    input wire [31:0] ex_data2,        
    input wire [4:0]  ex_write_reg,
    input wire [31:0] ex_pc_plus4,     // <--- Added for JAL support
    input wire [31:0] ex_result_lo,
    input wire [31:0] ex_result_hi,
    input wire [31:0] ex_hi_lo,

    // Datapath outputs to MEM stage
    output reg [31:0] mem_alu_result,
    output reg [31:0] mem_data2,
    output reg [4:0]  mem_write_reg,
    output reg [31:0] mem_pc_plus4,    // <--- Added for JAL support
    output reg [31:0] mem_result_lo,
    output reg [31:0] mem_result_hi,
    output reg [31:0] mem_hi_lo,

    // Control signal outputs to MEM stage
    output reg       ru_mem_mflo,
    output reg       ru_mem_mfhi,
    output reg       ru_mem_hi_write,
    output reg       ru_mem_lo_write,

    output reg       cu_mem_mem_read,
    output reg       cu_mem_mem_write,
    output reg       cu_mem_reg_write,
    output reg [1:0] cu_mem_mem_to_reg
);

    always @(posedge clk or posedge rst) begin
        if (rst || ex_mem_bubble) begin
            mem_alu_result    <= 32'd0;
            mem_data2         <= 32'd0;
            mem_write_reg     <= 5'd0;
            mem_pc_plus4      <= 32'd0; // <--- Reset
            mem_result_lo     <= 32'd0;
            mem_result_hi     <= 32'd0;
            mem_hi_lo         <= 32'd0;
            
            ru_mem_hi_write   <= 1'b0;
            ru_mem_lo_write   <= 1'b0;
            ru_mem_mflo       <= 1'b0;
            ru_mem_mfhi       <= 1'b0;

            cu_mem_mem_read   <= 1'b0;
            cu_mem_mem_write  <= 1'b0;
            cu_mem_reg_write  <= 1'b0;
            cu_mem_mem_to_reg <= 2'b00;
        end else begin
            mem_alu_result    <= ex_alu_result;
            mem_data2         <= ex_data2;
            mem_write_reg     <= ex_write_reg;
            mem_pc_plus4      <= ex_pc_plus4; // <--- Latch
            mem_result_lo     <= ex_result_lo;
            mem_result_hi     <= ex_result_hi;
            mem_hi_lo         <= ex_hi_lo;

            cu_mem_mem_read   <= cu_ex_mem_read;
            cu_mem_mem_write  <= cu_ex_mem_write;
            cu_mem_reg_write  <= cu_ex_reg_write;
            cu_mem_mem_to_reg <= cu_ex_mem_to_reg;

            ru_mem_mflo       <= ru_ex_mflo;
            ru_mem_mfhi       <= ru_ex_mfhi;
            ru_mem_hi_write   <= ru_ex_hi_write;
            ru_mem_lo_write   <= ru_ex_lo_write;
        end
    end
endmodule