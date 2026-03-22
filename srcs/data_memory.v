module data_memory(
    input clk,
    input rst,
    input mem_write,
    input mem_read,
    input [31:0] addr,
    input [31:0] write_data,
    output reg [31:0] read_data
);
    reg [31:0] memory [0:255]; // 256 words of data memory

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            // Initialize memory to 0 on reset
            integer i;
            for (i = 0; i < 256; i = i + 1) begin
                memory[i] <= 32'b0;
            end
        end else begin
            if (mem_write) begin
                memory[addr[7:2]] <= write_data; // Write data to memory (word-aligned)
            end
        end
    end

    always @(*) begin
        if (mem_read) begin
            read_data = memory[addr[7:2]]; // Read data from memory (word-aligned)
        end else begin
            read_data = 32'bz; // High impedance when not reading
        end
    end
);
    
endmodule