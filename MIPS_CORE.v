// MIPS_CORE
// This module integrates the MIPS CPU with instruction and data caches
// It also interfaces with a dual-port RAM (DPRAM) system for memory access

// Clock and Reset
// clk - system clock
// rst - synchronous reset

// DPRAM Interface - PORT A (Instruction Memory)
// portA_rdata - data read from instruction memory
// portA_address - address sent to instruction memory

// DPRAM Interface - PORT B (Data Memory / Bus Interface)
// portB_rdata - data read from data memory or bus
// bus_rdy - indicates data bus ready
// bus_addr - address for memory or bus transactions
// bus_wdata - data to write to memory or bus
// bus_we - write enable for bus
// bus_re - read enable for bus

// Internal CPU-Memory Wires
// instr_address - instruction fetch address from CPU
// instruction - instruction fetched to CPU
// data_address - data memory address from CPU
// data_write_data - data to write to memory
// data_mem_write - memory write enable signal from CPU
// data_mem_read - memory read enable signal from CPU
// data_read_data - data read from memory to CPU
// icache_stall - instruction cache stall signal
// dcache_stall - data cache stall signal

// CPU Instance
// CPU - MIPS_CPU instance
// Connects to instruction cache (IF stage) and data cache (MEM stage)

// Instruction Cache Instance
// instr_cache - caches instructions fetched by CPU
// Interfaces with CPU IF stage and DPRAM PORT A

// Data Cache Instance
// data_cache - caches data accesses from CPU MEM stage
// Interfaces with CPU MEM stage and DPRAM PORT B / external bus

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