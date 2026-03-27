module IF_ID (
    input wire clk,
    input wire rst,
    input wire if_id_write,
    input wire pipeline_flush,
    input wire [31:0] if_pc_plus4,
    input wire [31:0] if_instruction,
    output reg [31:0] id_pc_plus4,
    output reg [31:0] id_instruction
);
    always @(posedge clk or posedge rst) begin
        if (rst || pipeline_flush) begin
            id_pc_plus4 <= 32'd0;
            id_instruction <= 32'd0;
        end
        else if (if_id_write) begin
            id_pc_plus4 <= if_pc_plus4;
            id_instruction <= if_instruction;
        end
    end
    
endmodule