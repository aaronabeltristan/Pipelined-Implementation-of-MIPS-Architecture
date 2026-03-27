module MIPS_TOP (
    input wire clk,
    input wire rst,
    input wire [31:0] input_port,
    output wire [31:0] output_port 
);

    // Wires for connecting CPU and Memory
    wire [31:0] instr_address;
    wire [31:0] instr_data;
    wire [31:0] data_address;
    wire [31:0] data_write_data;
    wire data_mem_write;
    wire data_mem_read;
    wire [31:0] data_read_data;
    wire [31:0] instruction;
    
    // Instantiate the CPU
    MIPS_CPU CPU (
        .clk(clk),
        .rst(rst),
        .instr_address(instr_address),
        .instr_data(instruction),

        .data_address(data_address),
        .data_write_data(data_write_data),
        .data_mem_write(data_mem_write),
        .data_mem_read(data_mem_read),
        .data_read_data(data_read_data)
    );

    // Instantiate the Memory
    MIPS_MEM MEMORY (
        .clk(clk),
        .input_port(input_port),
        .output_port(output_port),
        .instruction_address(instr_address),
        .data_address(data_address),
        .write_data(data_write_data),
        .mem_write(data_mem_write),
        .mem_read(data_mem_read),
        .instruction(instruction),
        .mem_data(data_read_data)
    );
    
endmodule