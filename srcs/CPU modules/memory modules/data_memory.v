

module data_memory ( 
    input wire clk,

    // Memory interface
    input wire mem_read,
    input wire mem_write,
    input wire [31:0] address,      // Byte address from ALU (e.g., 128)
    input wire [31:0] write_data,
    output wire [31:0] read_data,

    // Memory-mapped IO
    input  wire [31:0] input_port,  
    output wire [31:0] output_port  
);

    // 256 words of 32-bit memory (0x000 to 0x3FF)
    reg [31:0] data_mem [0:255]; // 1KB
    reg [31:0] output_port_reg;
    integer i;

    // Address decode logic
    // RAM range: 0 to 1019 (0x3FB)
    wire addr_is_mem         = (address <= 32'h000003FB);
    wire addr_is_input_port  = (address == 32'h00000400);
    wire addr_is_output_port = (address == 32'h000003FC);

    // THE BRIDGE: Convert byte address to word index (128 -> 32)
    wire [7:0] word_idx = address[9:2];

    // Initialize memory for simulation
    initial begin
        for (i = 0; i < 256; i = i + 1)
            data_mem[i] = 32'b0;
        output_port_reg = 32'b0;
    end

    // --- Write Logic ---
    always @(posedge clk) begin
        if (mem_write) begin
            if (addr_is_mem)
                data_mem[word_idx] <= write_data;
            else if (addr_is_output_port)
                output_port_reg <= write_data;
        end
    end

    // --- Read Logic ---
    assign read_data = (mem_read && addr_is_mem)         ? data_mem[word_idx] :
                       (mem_read && addr_is_input_port)  ? input_port :
                       32'b0;

    assign output_port = output_port_reg;

endmodule