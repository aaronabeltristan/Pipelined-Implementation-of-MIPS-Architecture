//   A 1KB direct-mapped data cache with 64 cache lines, each holding
//   4 words (32-bit). Supports CPU read/write operations with
//   stall signaling on cache misses and synchronous refill from
//   a memory bus. Handles uncached MMIO accesses (addresses >= 0x4000)
//   and performs write-through to main memory.
//
// Interface:
//   clk          - System clock
//   rst          - Synchronous reset
//   cpu_addr     - CPU memory address input
//   cpu_wdata    - CPU write data input
//   cpu_mem_read - CPU read enable
//   cpu_mem_write- CPU write enable
//   cpu_rdata    - CPU read data output
//   stall        - High when cache miss/refill stalls CPU
//   bus_addr     - Address output to memory bus
//   bus_wdata    - Data output to memory bus (write-through)
//   bus_we       - Write enable to memory bus
//   bus_re       - Read enable to memory bus
//   bus_rdata    - Data input from memory bus
//   bus_ready    - Memory bus ready signal

module data_cache (
    input wire clk,
    input wire rst,
    input  wire [31:0] cpu_addr,
    input  wire [31:0] cpu_wdata,
    input  wire        cpu_mem_read,
    input  wire        cpu_mem_write,
    output reg  [31:0] cpu_rdata,
    output wire        stall,
    output reg  [31:0] bus_addr,
    output wire [31:0] bus_wdata,
    output wire        bus_we,
    output wire        bus_re,
    input  wire [31:0] bus_rdata,
    input  wire        bus_ready
);

    reg [31:0] cache_data [0:63][0:3];
    reg [21:0] cache_tags [0:63];
    reg [63:0] valid_bits;

    wire [21:0] tag         = cpu_addr[31:10];
    wire [5:0]  index       = cpu_addr[9:4];
    wire [1:0]  word_select = cpu_addr[3:2];

    wire is_uncached = (cpu_addr >= 32'h0000_4000);

    wire hit = !is_uncached && valid_bits[index] && (cache_tags[index] == tag);

    reg       is_refilling;
    reg [2:0] refill_cnt;
    reg [31:0] miss_addr;
    reg [21:0] miss_tag;
    reg [5:0]  miss_index;

    wire read_miss  = cpu_mem_read  && !hit && !is_uncached && !is_refilling;
    wire write_miss = cpu_mem_write && !hit && !is_uncached && !is_refilling;

    assign stall = read_miss
                || write_miss
                || is_refilling
                || (is_uncached && (cpu_mem_read || cpu_mem_write) && !bus_ready);

    assign bus_wdata = cpu_wdata;
    assign bus_we    = cpu_mem_write;

    assign bus_re = (cpu_mem_read && !hit && !is_uncached)
                 || (cpu_mem_read &&  is_uncached);

    always @(*) begin
        if (is_refilling)
            bus_addr = {miss_addr[31:4], refill_cnt[1:0], 2'b00};
        else if (is_uncached)
            bus_addr = cpu_addr;
        else
            bus_addr = is_refilling ? {miss_addr[31:4], refill_cnt[1:0], 2'b00}
                       : {cpu_addr[31:4], 4'b0000};
    end

    always @(posedge clk) begin
        if (cpu_mem_write && hit)
            cache_data[index][word_select] <= cpu_wdata;
    end

    always @(posedge clk) begin
        if (rst) begin
            valid_bits   <= 64'h0;
            refill_cnt   <= 3'd0;
            is_refilling <= 1'b0;
        end
        else if ((read_miss || write_miss) && !is_refilling) begin
            is_refilling <= 1'b1;
            refill_cnt   <= 3'd0;

            miss_addr  <= cpu_addr;
            miss_tag   <= tag;
            miss_index <= index;
        end
        else if (is_refilling && bus_ready) begin
            if (refill_cnt > 0)
                cache_data[miss_index][refill_cnt - 1] <= bus_rdata;

            refill_cnt <= refill_cnt + 3'd1;

            if (refill_cnt == 3'd4) begin
                cache_tags[miss_index] <= miss_tag;
                valid_bits[miss_index] <= 1'b1;
                is_refilling <= 1'b0;
                refill_cnt <= 3'd0;
            end
        end
    end

    always @(*) begin
        if      (is_uncached) cpu_rdata = bus_rdata;
        else if (hit)         cpu_rdata = cache_data[index][word_select];
        else                  cpu_rdata = 32'h0;
    end

endmodule