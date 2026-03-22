module register_file(
    input clk,
    input rst,
    input reg_write,
    input read_register1,
    input read_register2,
    input write_register,
    input [31:0] write_data,
    output reg [31:0] read_data1,
    output reg [31:0] read_data2
);
    reg [31:0] registers [0:31]; // 32 registers of 32 bits each

    integer i;
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            // Initialize all registers to 0 on reset
            for (i = 0; i < 32; i = i + 1) begin
                registers[i] <= 32'b0;
            end
        // Write data to the specified register except register 0 which is always 0
        end else if (reg_write && write_register != 0) begin
            registers[write_register] <= write_data;     
        end
    end

    always @(*) begin
        read_data1 = registers[read_register1]; // Read data from the first register
        read_data2 = registers[read_register2]; // Read data from the second register
    end
endmodule