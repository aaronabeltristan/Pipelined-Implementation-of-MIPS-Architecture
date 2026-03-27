module MIPS_MEM (
    input wire clk,
    input wire [31:0] input_port,
    input wire [31:0] instruction_address,
    input wire [31:0] data_address,
    input wire [31:0] write_data,
    input wire mem_write,
    input wire mem_read,
    output wire [31:0] instruction,
    output wire [31:0] mem_data,
    output wire [31:0] output_port 
);

    instruction_memory imem (
        .address(instruction_address),
        .instruction(instruction)
    );

    data_memory dmem (
        .clk(clk),
        .input_port(input_port),
        .output_port(output_port),
        .address(data_address),
        .write_data(write_data),
        .mem_write(mem_write),
        .mem_read(mem_read),
        .read_data(mem_data)
    );
    
endmodule