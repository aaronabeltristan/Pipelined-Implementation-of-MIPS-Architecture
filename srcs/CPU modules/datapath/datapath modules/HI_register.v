module HI_register (
    input wire clk,
    input wire rst,
    input wire write_en,
    input wire [31:0] data_in,
    output reg [31:0] data_out
);

    always @(posedge clk or posedge rst) begin
        if (rst) data_out <= 32'h0000_0000;
        else if (write_en) data_out <= data_in;
    end
    
endmodule