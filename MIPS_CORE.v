module MIPS_CORE (
    input wire clk,
    input wire rst,

    // DPRAM Interface - PORT A
    input wire [31:0] portA_rdata,
    output wire [31:0] portA_address,

    // DPRAM Interface - PORT B
    input wire [31:0] portB_rdata,
    input wire bus_rdy,
    output wire [31:0] bus_addr,
    output wire [31:0] bus_wdata,
    output wire bus_we, 
    output wire bus_re

);

    // Wires for connecting CPU and Memory
    wire [31:0] instr_address;
    wire [31:0] instr_data;
    wire [31:0] data_address;
    wire [31:0] data_write_data;
    wire data_mem_write, data_mem_read;
    wire icache_stall, dcache_stall;
    wire [31:0] data_read_data;
    wire [31:0] instruction;
    
    // Instantiate the CPU
    MIPS_CPU CPU (
        .clk(clk),
        .rst(rst),
        .icache_stall(icache_stall),
        .dcache_stall(dcache_stall),
        .instr_address(instr_address),
        .instr_data(instruction),

        .data_address(data_address),
        .data_write_data(data_write_data),
        .data_mem_write(data_mem_write),
        .data_mem_read(data_mem_read),
        .data_read_data(data_read_data)
    );

    // Instantiate the Instruction Cache
    instruction_cache instr_cache (
        .clk(clk),
        .rst(rst),

        // CPU Interface - IF Stage
        .cpu_pc(instr_address),
        .instruction(instruction),
        .stall(icache_stall),

        // DPRAM Interface - PORT A
        .ram_dout_a(portA_rdata),
        .ram_addr_a(portA_address)
    );

    // Instantiate the Data Cache
    data_cache data_cache (
        .clk(clk),
        .rst(rst),

        // CPU Interface - MEM Stage
        .cpu_addr(data_address),
        .cpu_wdata(data_write_data),
        .cpu_mem_read(data_mem_read),
        .cpu_mem_write(data_mem_write),
        .cpu_rdata(data_read_data),
        .stall(dcache_stall),

        // Bus Controller Interface - PORT B
        .bus_rdata(portB_rdata),
        .bus_ready(bus_rdy),
        .bus_addr(bus_addr),
        .bus_wdata(bus_wdata),
        .bus_we(bus_we),
        .bus_re(bus_re)
    );

endmodule