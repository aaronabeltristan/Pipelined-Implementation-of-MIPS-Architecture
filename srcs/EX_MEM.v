module EX_MEM(
    input clk,
    input rst,
    // From Execute Stage inputs
    input [31:0] pc_in,
    input [31:0] alu_result_in,
    input [31:0] write_data_in,
    input [4:0] write_register_in,
    input mem_read_in,
    input mem_write_in,
    input reg_write_in,
    input mem_to_reg_in,
    // To Memory Stage outputs
    output reg [31:0] pc_out,
    output reg [31:0] alu_result_out,
    output reg [31:0] write_data_out,
    output reg [4:0] write_register_out,
    output reg mem_read_out,
    output reg mem_write_out,
    output reg reg_write_out,
    output reg mem_to_reg_out
);
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            // Reset all outputs to 0 on reset
            pc_out <= 32'b0;
            alu_result_out <= 32'b0;
            write_data_out <= 32'b0;
            write_register_out <= 5'b0;
            mem_read_out <= 1'b0;
            mem_write_out <= 1'b0;
            reg_write_out <= 1'b0;
            mem_to_reg_out <= 1'b0;
        end else begin
            // Latch all inputs from the execute stage
            pc_out <= pc_in;
            alu_result_out <= alu_result_in;
            write_data_out <= write_data_in;
            write_register_out <= write_register_in;
            mem_read_out <= mem_read_in;
            mem_write_out <= mem_write_in;
            reg_write_out <= reg_write_in;
            mem_to_reg_out <= mem_to_reg_in;
        end
    end
    
endmodule