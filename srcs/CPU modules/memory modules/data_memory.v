module data_memory (
    input wire clk,
    input wire rst,
    input wire mem_read,
    input wire mem_write,
    input wire [31:0] address,
    input wire [31:0] write_data,
    output wire [31:0] read_data
);
    reg [31:0] data_mem [0:255]; // 256 words (1KB)
    integer i;

    // Initialize memory with zeros
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < 256; i = i + 1) begin
                data_mem[i] <= 32'b0;
            end
        end else if (mem_write) begin
            data_mem[address[9:2]] <= write_data; // Write data to memory (word-aligned)
        end
    end

    assign read_data = mem_read ? data_mem[address[9:2]] : 32'bZ; // Read data from memory (word-aligned), high impedance when not reading

endmodule