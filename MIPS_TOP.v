module MIPS_TOP (
    input  wire        clk,
    input  wire        rst,
    input  wire [31:0] input_port,
    output wire [31:0] output_port
);

    // =========================================================================
    // CPU <-> Bus Controller: Instruction path (Port A)
    // =========================================================================
    wire [31:0] cpu_pc;
    wire [31:0] instruction;

    // =========================================================================
    // CPU <-> Bus Controller: Data path (Port B / MEM stage)
    // =========================================================================
    wire [31:0] cpu_mem_addr;
    wire [31:0] cpu_wdata;
    wire        cpu_mem_read;
    wire        cpu_mem_write;
    wire [31:0] cpu_rdata;
    wire        bus_ready;

    // =========================================================================
    // Bus Controller <-> DPRAM Port A
    // =========================================================================
    wire [31:0] ram_addr_a;
    wire [31:0] ram_dout_a;

    // =========================================================================
    // Bus Controller <-> DPRAM Port B
    // =========================================================================
    wire [31:0] ram_addr_b;
    wire [31:0] ram_din_b;
    wire        ram_we_b;
    wire        ram_re_b;
    wire [31:0] ram_dout_b;

    // =========================================================================
    // Bus Controller <-> GPIO Controller
    // =========================================================================
    wire        gpio_cs;
    wire        gpio_we;
    wire        gpio_ready;
    wire [31:0] gpio_rdata;

    // =========================================================================
    // MIPS Core
    // =========================================================================
    MIPS_CORE core (
        .clk            (clk),
        .rst            (rst),

        // Instruction fetch — Port A (read-only)
        .portA_rdata    (instruction),
        .portA_address  (cpu_pc),

        // Data memory — routed through bus controller
        .bus_addr       (cpu_mem_addr),
        .bus_wdata      (cpu_wdata),
        .bus_re         (cpu_mem_read),
        .bus_we         (cpu_mem_write),
        .portB_rdata    (cpu_rdata),
        .bus_rdy        (bus_ready)
    );

    // =========================================================================
    // Bus Controller
    // Arbitrates Port A (instruction) and Port B (data), routes MMIO to GPIO
    // =========================================================================
    bus_controller system_controller (
        .clk            (clk),
        .rst            (rst),

        // Instruction path
        .cpu_pc         (cpu_pc),
        .instruction    (instruction),

        // Data path
        .cpu_mem_addr   (cpu_mem_addr),
        .cpu_wdata      (cpu_wdata),
        .cpu_mem_read   (cpu_mem_read),
        .cpu_mem_write  (cpu_mem_write),
        .cpu_rdata      (cpu_rdata),
        .bus_ready      (bus_ready),

        // DPRAM Port A
        .ram_addr_a     (ram_addr_a),
        .ram_dout_a     (ram_dout_a),

        // DPRAM Port B
        .ram_addr_b     (ram_addr_b),
        .ram_din_b      (ram_din_b),
        .ram_we_b       (ram_we_b),
        .ram_re_b       (ram_re_b),
        .ram_dout_b     (ram_dout_b),

        // GPIO
        .gpio_cs        (gpio_cs),
        .gpio_we        (gpio_we),
        .gpio_ready     (gpio_ready),
        .gpio_rdata     (gpio_rdata)
    );

    // =========================================================================
    // GPIO Controller
    // Handles all MMIO - physical I/O pins, chip select from bus controller
    // =========================================================================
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

    // =========================================================================
    // Dual-Port RAM
    // Port A: read-only instruction fetch
    // Port B: read/write data access
    // =========================================================================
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