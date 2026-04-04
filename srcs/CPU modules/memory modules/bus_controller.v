//   Central bus controller connecting CPU instruction and data interfaces
//   to physical DPRAM and GPIO. Handles address decoding for SRAM vs MMIO,
//   manages read/write enables for both instruction and data ports, and
//   provides ready signals for caches to handle stalls.
//
// Interface:
//   clk           - System clock
//   rst           - Synchronous reset
//   cpu_pc        - CPU program counter (IF stage)
//   instruction   - Instruction output to CPU
//   cpu_mem_addr  - CPU memory address (MEM stage)
//   cpu_wdata     - CPU write data
//   cpu_mem_read  - CPU read enable
//   cpu_mem_write - CPU write enable
//   cpu_rdata     - CPU read data output
//   bus_ready     - Ready signal for cache/CPU to resume
//   ram_addr_a    - Port A address for DPRAM (instruction fetch)
//   ram_dout_a    - Port A data from DPRAM
//   ram_addr_b    - Port B address for DPRAM (data)
//   ram_din_b     - Port B write data for DPRAM
//   ram_we_b      - Port B write enable
//   ram_re_b      - Port B read enable
//   ram_dout_b    - Port B data from DPRAM
//   gpio_cs       - GPIO chip select
//   gpio_we       - GPIO write enable
//   gpio_ready    - GPIO data valid signal
//   gpio_rdata    - GPIO read data

module bus_controller (
    input  wire        clk,
    input  wire        rst,
    input  wire [31:0] cpu_pc,
    output wire [31:0] instruction,
    input  wire [31:0] cpu_mem_addr,
    input  wire [31:0] cpu_wdata,
    input  wire        cpu_mem_read,
    input  wire        cpu_mem_write,
    output reg  [31:0] cpu_rdata,
    output wire        bus_ready,
    output wire [31:0] ram_addr_a,
    input  wire [31:0] ram_dout_a,
    output wire [31:0] ram_addr_b,
    output wire [31:0] ram_din_b,
    output wire        ram_we_b,
    output wire        ram_re_b,
    input  wire [31:0] ram_dout_b,
    output wire        gpio_cs,
    output wire        gpio_we,
    input  wire        gpio_ready,
    input  wire [31:0] gpio_rdata
);

    wire is_ram  = (cpu_mem_addr < 32'h0000_4000);
    wire is_gpio = (cpu_mem_addr >= 32'h0000_4000);

    assign ram_addr_a  = cpu_pc;
    assign instruction = ram_dout_a;

    assign ram_addr_b = cpu_mem_addr;
    assign ram_din_b  = cpu_wdata;
    assign ram_we_b   = is_ram && cpu_mem_write;
    assign ram_re_b   = is_ram && cpu_mem_read;

    assign gpio_cs = is_gpio && (cpu_mem_read || cpu_mem_write);
    assign gpio_we = is_gpio && cpu_mem_write;

    reg ram_read_pending;

    always @(posedge clk or posedge rst) begin
        if (rst) ram_read_pending <= 1'b0;
        else     ram_read_pending <= is_ram && cpu_mem_read;
    end

    wire ram_ready = (is_ram && cpu_mem_write)
                   | (is_ram && ram_read_pending);

    assign bus_ready = (is_ram  && ram_ready)
                     | (is_gpio && gpio_ready);

    always @(*) begin
        if      (is_gpio) cpu_rdata = gpio_rdata;
        else if (is_ram)  cpu_rdata = ram_dout_b;
        else              cpu_rdata = 32'hDEAD_BEEF;
    end

endmodule