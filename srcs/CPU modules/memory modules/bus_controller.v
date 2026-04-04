module bus_controller (
    input  wire        clk,
    input  wire        rst,

    // --- CPU Instruction Interface (IF Stage) ---
    input  wire [31:0] cpu_pc,
    output wire [31:0] instruction,

    // --- CPU Data Interface (MEM Stage) ---
    input  wire [31:0] cpu_mem_addr,
    input  wire [31:0] cpu_wdata,
    input  wire        cpu_mem_read,
    input  wire        cpu_mem_write,
    output reg  [31:0] cpu_rdata,
    output wire        bus_ready,       // Added: completion signal to cache

    // --- Physical DPRAM Interface ---
    output wire [31:0] ram_addr_a,
    input  wire [31:0] ram_dout_a,

    output wire [31:0] ram_addr_b,
    output wire [31:0] ram_din_b,
    output wire        ram_we_b,
    output wire        ram_re_b,
    input  wire [31:0] ram_dout_b,

    // --- GPIO Interface ---
    output wire        gpio_cs,
    output wire        gpio_we,
    input  wire        gpio_ready,      // Added: GPIO signals when data is valid
    input  wire [31:0] gpio_rdata
);

    // =========================================================================
    // Address Decode
    //   0x0000_0000 - 0x0000_3FFF : Cached SRAM
    //   0x0000_4000 - 0xFFFF_FFFF : MMIO / GPIO
    // =========================================================================
    wire is_ram  = (cpu_mem_addr < 32'h0000_4000);
    wire is_gpio = (cpu_mem_addr >= 32'h0000_4000);

    // =========================================================================
    // Port A: Instruction Fetch
    // =========================================================================
    assign ram_addr_a  = cpu_pc;
    assign instruction = ram_dout_a;

    // =========================================================================
    // Port B: Data Path
    // =========================================================================
    assign ram_addr_b = cpu_mem_addr;
    assign ram_din_b  = cpu_wdata;
    assign ram_we_b   = is_ram && cpu_mem_write;
    assign ram_re_b   = is_ram && cpu_mem_read;

    // =========================================================================
    // GPIO Control
    // =========================================================================
    assign gpio_cs = is_gpio && (cpu_mem_read || cpu_mem_write);
    assign gpio_we = is_gpio && cpu_mem_write;

    // =========================================================================
    // RAM Ready: 1-cycle pipeline register tracks when Port B read is valid.
    // The address is presented on cycle N; ram_dout_b is valid on cycle N+1.
    // For writes, ready is immediate (write completes in the same cycle).
    // =========================================================================
    reg ram_read_pending;

    always @(posedge clk or posedge rst) begin
        if (rst) ram_read_pending <= 1'b0;
        else     ram_read_pending <= is_ram && cpu_mem_read;
    end

    wire ram_ready = (is_ram && cpu_mem_write)  // writes complete immediately
                   | (is_ram && ram_read_pending); // reads valid one cycle later

    // =========================================================================
    // bus_ready: Mux between RAM and GPIO completion signals.
    // Cache stall is released as soon as this goes high.
    // =========================================================================
    assign bus_ready = (is_ram  && ram_ready)
                     | (is_gpio && gpio_ready);

    // =========================================================================
    // Read Data Mux
    // =========================================================================
    always @(*) begin
        if      (is_gpio) cpu_rdata = gpio_rdata;
        else if (is_ram)  cpu_rdata = ram_dout_b;
        else              cpu_rdata = 32'hDEAD_BEEF;
    end

endmodule