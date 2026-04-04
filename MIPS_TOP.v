// MIPS_TOP
// Top-level integration of the pipelined MIPS CPU, memory, bus controller, and GPIO peripherals
// Provides a complete system with instruction fetch, data memory access, and MMIO

// Clock and Reset
// clk - system clock for the CPU and all peripherals
// rst - synchronous reset to initialize all components

// External GPIO Ports
// input_port  - external input to GPIO peripheral
// output_port - external output from GPIO peripheral

// CPU <-> Bus Controller: Instruction Path (Port A)
// cpu_pc      - program counter address from CPU for instruction fetch
// instruction - instruction data returned from memory through bus controller

// CPU <-> Bus Controller: Data Path (Port B / MEM stage)
// cpu_mem_addr  - address for data memory access
// cpu_wdata     - data to write to memory
// cpu_mem_read  - memory read enable
// cpu_mem_write - memory write enable
// cpu_rdata     - data read from memory
// bus_ready     - ready signal indicating memory operation completion

// Bus Controller <-> DPRAM Port A (Instruction Memory)
// ram_addr_a - address from bus controller to instruction memory
// ram_dout_a - instruction data from DPRAM

// Bus Controller <-> DPRAM Port B (Data Memory)
// ram_addr_b - address from bus controller for data read/write
// ram_din_b  - data to write to memory
// ram_we_b   - write enable
// ram_re_b   - read enable
// ram_dout_b - data read from DPRAM

// Bus Controller <-> GPIO Controller (MMIO)
// gpio_cs    - chip select signal for GPIO peripheral
// gpio_we    - write enable for GPIO
// gpio_ready - ready signal from GPIO
// gpio_rdata - data read from GPIO

// MIPS Core
// core - instance of the CPU core
// connects instruction fetch (Port A) and data memory (Port B) through bus controller
// communicates memory read/write signals and data back to the bus controller

// Bus Controller
// system_controller - arbitrates instruction fetch and data memory access
// routes MMIO addresses to GPIO, ensures proper memory/data paths

// GPIO Controller
// mmio - handles all memory-mapped I/O operations
// interacts with external input/output pins
// responds to chip select and write enable signals

// Dual-Port RAM
// memory - DPRAM module
// Port A: read-only for instruction fetch
// Port B: read/write for data memory
// ensures simultaneous access to instructions and data

module MIPS_TOP (
    input  wire        clk,
    input  wire        rst,
    input  wire [31:0] input_port,
    output wire [31:0] output_port
);

    wire [31:0] cpu_pc;
    wire [31:0] instruction;

    wire [31:0] cpu_mem_addr;
    wire [31:0] cpu_wdata;
    wire        cpu_mem_read;
    wire        cpu_mem_write;
    wire [31:0] cpu_rdata;
    wire        bus_ready;

    wire [31:0] ram_addr_a;
    wire [31:0] ram_dout_a;

    wire [31:0] ram_addr_b;
    wire [31:0] ram_din_b;
    wire        ram_we_b;
    wire        ram_re_b;
    wire [31:0] ram_dout_b;

    wire        gpio_cs;
    wire        gpio_we;
    wire        gpio_ready;
    wire [31:0] gpio_rdata;

    MIPS_CORE core (
        .clk            (clk),
        .rst            (rst),

        .portA_rdata    (instruction),
        .portA_address  (cpu_pc),

        .bus_addr       (cpu_mem_addr),
        .bus_wdata      (cpu_wdata),
        .bus_re         (cpu_mem_read),
        .bus_we         (cpu_mem_write),
        .portB_rdata    (cpu_rdata),
        .bus_rdy        (bus_ready)
    );

    bus_controller system_controller (
        .clk            (clk),
        .rst            (rst),

        .cpu_pc         (cpu_pc),
        .instruction    (instruction),

        .cpu_mem_addr   (cpu_mem_addr),
        .cpu_wdata      (cpu_wdata),
        .cpu_mem_read   (cpu_mem_read),
        .cpu_mem_write  (cpu_mem_write),
        .cpu_rdata      (cpu_rdata),
        .bus_ready      (bus_ready),

        .ram_addr_a     (ram_addr_a),
        .ram_dout_a     (ram_dout_a),

        .ram_addr_b     (ram_addr_b),
        .ram_din_b      (ram_din_b),
        .ram_we_b       (ram_we_b),
        .ram_re_b       (ram_re_b),
        .ram_dout_b     (ram_dout_b),

        .gpio_cs        (gpio_cs),
        .gpio_we        (gpio_we),
        .gpio_ready     (gpio_ready),
        .gpio_rdata     (gpio_rdata)
    );

    gpio_controller mmio (
        .clk            (clk),
        .rst            (rst),
        .en             (1'b1),         // Peripheral permanently enabled
        .cs             (gpio_cs),
        .write_en       (gpio_we),
        .w_data         (cpu_wdata),
        .r_data         (gpio_rdata),
        .gpio_ready     (gpio_ready),

        .external_in    (input_port),
        .external_out   (output_port)
    );

    DPRAM memory (
        .clk        (clk),

        // Port A - instruction fetch
        .addr_a     (ram_addr_a),
        .dout_a     (ram_dout_a),

        // Port B - data read/write
        .addr_b     (ram_addr_b),
        .din_b      (ram_din_b),
        .we_b       (ram_we_b),
        .re_b       (ram_re_b),
        .dout_b     (ram_dout_b)
    );

endmodule