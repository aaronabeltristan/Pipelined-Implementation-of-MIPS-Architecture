module program_counter (
    input clk,
    input rst,
    input [31:0] next_pc,
    input pc_write,
    output reg [31:0] pc
);
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            pc <= 32'b0; // Reset to 0
        end else begin
            if (pc_write) begin
                pc <= next_pc; // Update PC to next_pc
            end
        end
    end
    
endmodule`