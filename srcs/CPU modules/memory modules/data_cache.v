module data_cache (
    input wire clk,
    input wire rst,
    // CPU Interface (MEM Stage)
    input  wire [31:0] cpu_addr,
    input  wire [31:0] cpu_wdata,
    input  wire        cpu_mem_read,
    input  wire        cpu_mem_write,
    output reg  [31:0] cpu_rdata,
    output wire        stall,

    // Bus Controller Interface
    output reg  [31:0] bus_addr,
    output wire [31:0] bus_wdata,
    output wire        bus_we,
    output wire        bus_re,
    input  wire [31:0] bus_rdata,
    input  wire        bus_ready
);

    // =========================================================================
    // Cache Storage: 64 Blocks * 4 Words = 1KB
    // =========================================================================
    reg [31:0] cache_data [0:63][0:3];
    reg [21:0] cache_tags [0:63];
    reg [63:0] valid_bits;

    // =========================================================================
    // Address Slicing
    // =========================================================================
    wire [21:0] tag         = cpu_addr[31:10];
    wire [5:0]  index       = cpu_addr[9:4];
    wire [1:0]  word_select = cpu_addr[3:2];

    // =========================================================================
    // MMIO Check: addresses >= 0x4000 are uncached
    // =========================================================================
    wire is_uncached = (cpu_addr >= 32'h0000_4000);

    // =========================================================================
    // Hit Logic
    // =========================================================================
    wire hit = !is_uncached && valid_bits[index] && (cache_tags[index] == tag);

    // =========================================================================
    // Refill State
    // =========================================================================
    reg       is_refilling;
    reg [2:0] refill_cnt;
    reg [31:0] miss_addr;
    reg [21:0] miss_tag;
    reg [5:0]  miss_index;

    // =========================================================================
    // Stall Logic
    // =========================================================================
    wire read_miss  = cpu_mem_read  && !hit && !is_uncached && !is_refilling;
    wire write_miss = cpu_mem_write && !hit && !is_uncached && !is_refilling;

    assign stall = read_miss
                || write_miss
                || is_refilling
                || (is_uncached && (cpu_mem_read || cpu_mem_write) && !bus_ready);

    // =========================================================================
    // Write-Through to Bus
    // =========================================================================
    assign bus_wdata = cpu_wdata;
    assign bus_we    = cpu_mem_write;

    // =========================================================================
    // bus_re: Only on misses or MMIO reads, never on hits
    // =========================================================================
    assign bus_re = (cpu_mem_read && !hit && !is_uncached)
                 || (cpu_mem_read &&  is_uncached);

    // =========================================================================
    // bus_addr
    // FIX: Cold miss now drives block-aligned base address, not raw cpu_addr.
    //      This ensures word 0's address is correctly presented on the bus
    //      during the initiation cycle before is_refilling asserts.
    // =========================================================================
    always @(*) begin
        if (is_refilling)
            // Drive address for current refill word
            bus_addr = {miss_addr[31:4], refill_cnt[1:0], 2'b00};
        else if (is_uncached)
            bus_addr = cpu_addr;
        else
            // Cold miss or hit: drive block-aligned base so RAM sees
            // word 0's address on the very first cycle
            bus_addr = is_refilling ? {miss_addr[31:4], refill_cnt[1:0], 2'b00}
                       : {cpu_addr[31:4], 4'b0000};
    end

    // =========================================================================
    // Write-Back to Cache on Hit
    // =========================================================================
    always @(posedge clk) begin
        if (cpu_mem_write && hit)
            cache_data[index][word_select] <= cpu_wdata;
    end

    // =========================================================================
    // Refill FSM
    //
    // Correct pipeline (sync RAM: data appears one cycle after address):
    //
    //   Cycle 0: !is_refilling, cold miss -> bus_addr = block base (word 0)
    //   Cycle 1: is_refilling=1, cnt=0   -> bus_addr = word 0, no capture yet
    //   Cycle 2: cnt=1 -> bus_addr=word 1, capture word 0 into [0]
    //   Cycle 3: cnt=2 -> bus_addr=word 2, capture word 1 into [1]
    //   Cycle 4: cnt=3 -> bus_addr=word 3, capture word 2 into [2]
    //   Cycle 5: cnt=4 -> drain: capture word 3 into [3], mark valid, done
    // =========================================================================

    always @(posedge clk) begin
        if (rst) begin
            valid_bits   <= 64'h0;
            refill_cnt   <= 3'd0;
            is_refilling <= 1'b0;
        end
        // Start refill
        else if ((read_miss || write_miss) && !is_refilling) begin
            is_refilling <= 1'b1;
            refill_cnt   <= 3'd0;

            miss_addr  <= cpu_addr;
            miss_tag   <= tag;
            miss_index <= index;
        end
        // Refill pipeline
        else if (is_refilling && bus_ready) begin

            // write previous cycle's data
            if (refill_cnt > 0)
                cache_data[miss_index][refill_cnt - 1] <= bus_rdata;

            refill_cnt <= refill_cnt + 3'd1;

            // last cycle: mark valid
            if (refill_cnt == 3'd4) begin
                cache_tags[miss_index] <= miss_tag;
                valid_bits[miss_index] <= 1'b1;
                is_refilling <= 1'b0;
                refill_cnt <= 3'd0;
            end
        end
    end
    // =========================================================================
    // Read Data Mux to CPU
    // =========================================================================
    always @(*) begin
        if      (is_uncached) cpu_rdata = bus_rdata;
        else if (hit)         cpu_rdata = cache_data[index][word_select];
        else                  cpu_rdata = 32'h0;
    end

endmodule