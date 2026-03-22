module IF_ID (
    input clk,
    input rst,
    input [31:0] pc_in,
    input [31:0] instruction_in,
    output reg [31:0] pc_out,
    output reg [31:0] instruction_out
);
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            pc_out <= 32'b0; // Reset PC to 0
            instruction_out <= 32'b0; // Reset instruction to 0
        end else begin
            pc_out <= pc_in; // Update PC output to input value
            instruction_out <= instruction_in; // Update instruction output to input value
        end
    end
);
    
endmodule