module program_counter (
    input wire clk,
    input wire rst,
    input wire pc_write,
    input wire [31:0] next_pc,
    output reg [31:0] pc
);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            pc <= 32'b0; // Reset to 0
        end else if (pc_write) begin
            pc <= next_pc; // Update PC to next value
        end
    end
    
endmodule