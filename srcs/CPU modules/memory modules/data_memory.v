module data_memory (
    input wire clk,

    // Memory interface
    input wire mem_read,
    input wire mem_write,
    input wire [31:0] address,
    input wire [31:0] write_data,
    output wire [31:0] read_data,

    // Memory-mapped IO
    input  wire [31:0] input_port,  
    output wire [31:0] output_port  
);

    // 256 words = 1KB of data memory (0x00000000 - 0x000003FF)
    reg [31:0] data_mem [0:255];
    reg [31:0] output_port_reg;
    integer i;

    // Address decode
    wire addr_is_mem        = (address <= 32'h000003FB);
    wire addr_is_input_port = (address == 32'h00000400);
    wire addr_is_output_port= (address == 32'h000003FC);

    // For simulation initialization
    initial begin
        for (i = 0; i < 256; i = i + 1)
            data_mem[i] = 32'b0;
        output_port_reg = 32'b0;
    end

    // Write logic — no rst, clean RAM inference
    always @(posedge clk) begin
        if (mem_write) begin
            if (addr_is_mem)
                data_mem[address[9:2]] <= write_data;
            else if (addr_is_output_port)
                output_port_reg <= write_data;
        end
    end

    // Read logic
    assign read_data = (mem_read && addr_is_mem)         ? data_mem[address[9:2]] :
                       (mem_read && addr_is_input_port)  ? input_port :
                       32'b0;

    assign output_port = output_port_reg;

endmodule