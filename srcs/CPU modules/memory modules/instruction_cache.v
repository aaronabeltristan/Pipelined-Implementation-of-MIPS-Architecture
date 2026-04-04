module instruction_cache (
    input wire clk,
    input wire rst,
    // CPU Interface
    input  wire [31:0] cpu_pc,
    output reg  [31:0] instruction,
    output reg         stall,
    // DPRAM Interface (PORT A)
    input  wire [31:0] ram_dout_a,
    output reg  [31:0] ram_addr_a
);

    // =========================================================================
    // Cache Storage: 64 Blocks, each holding 4 Words -> 1KB Cache
    // =========================================================================
    reg [31:0] cache_data [0:63][0:3];
    reg [21:0] cache_tags [0:63];

    // FIX #1: valid_bits was [15:0] (16 bits). Index is 6-bit (0-63),
    // so valid_bits must have 64 bits - one per cache line.
    reg [63:0] valid_bits;

    // =========================================================================
    // Address Breakdown
    // =========================================================================
    wire [21:0] current_tag  = cpu_pc[31:10];
    wire [5:0]  index        = cpu_pc[9:4];
    wire [1:0]  word_select  = cpu_pc[3:2];

    // =========================================================================
    // Hit Logic
    // =========================================================================
    wire hit = valid_bits[index] && (cache_tags[index] == current_tag);

    // =========================================================================
    // Refill State Machine
    // FIX #2: refill_cnt expanded from 2-bit to 3-bit.
    // We need to count 0-4 (5 states) to properly pipeline the synchronous RAM:
    //   Cycle 0: drive addr for word 0  (cnt=0)
    //   Cycle 1: drive addr for word 1, capture word 0 (cnt=1)
    //   Cycle 2: drive addr for word 2, capture word 1 (cnt=2)
    //   Cycle 3: drive addr for word 3, capture word 2 (cnt=3)
    //   Cycle 4: "drain" cycle - no new addr, capture word 3, finalize (cnt=4)
    // =========================================================================
    reg [2:0] refill_cnt;
    reg       is_refilling;

    // =========================================================================
    // FIX #3: Combinational block now has a full default assignment for all
    // outputs, preventing inferred latches in synthesis. A cold miss
    // (!hit && !is_refilling) falls through to the safe defaults.
    //
    // FIX #4: stall is asserted on BOTH cold miss and active refill,
    // so the sequential block immediately sees stall=1 on the very first
    // miss cycle and begins refill without a one-cycle gap.
    // =========================================================================
    always @(*) begin
        // --- Safe defaults (cold miss falls through to these) ---
        stall       = 1'b1;
        instruction = 32'h0;
        // Point RAM at the start of the missed block by default
        ram_addr_a  = {cpu_pc[31:4], 4'b0000};

        if (hit && !is_refilling) begin
            // Cache hit: deliver instruction immediately, no stall
            stall       = 1'b0;
            instruction = cache_data[index][word_select];
            // Speculatively address next PC to keep RAM warm
            ram_addr_a  = cpu_pc;
        end else if (is_refilling) begin
            // Active refill: keep stalling, drive the correct refill word address.
            // refill_cnt tracks the address being *issued* this cycle.
            // On the drain cycle (cnt==4) we don't need a new address, but
            // driving word 3's address again is harmless.
            stall      = 1'b1;
            ram_addr_a = {cpu_pc[31:4], refill_cnt[1:0], 2'b00};
        end
        // Cold miss: stall=1, ram_addr_a = block base (defaults above)
    end

    // =========================================================================
    // Sequential Update Logic
    // =========================================================================
    always @(posedge clk) begin
    if (rst) begin
        valid_bits   <= 64'h0;
        refill_cnt   <= 3'd0;
        is_refilling <= 1'b0;
    end

    // --- Initiate refill on cold miss ---
    // Stay at cnt=0 so word 0's address remains on the bus for a full cycle
    else if (stall && !is_refilling) begin
        is_refilling <= 1'b1;
        refill_cnt   <= 3'd0;   // was 3'd1 — that skipped word 0
    end

    // --- Active refill pipeline ---
    else if (is_refilling) begin
        if (refill_cnt == 3'd4) begin
            // Drain cycle: RAM output is word 3
            cache_data[index][2'b11] <= ram_dout_a;
            cache_tags[index]        <= current_tag;
            valid_bits[index]        <= 1'b1;
            is_refilling             <= 1'b0;
            refill_cnt               <= 3'd0;
        end else begin
            // Capture previous word (pipelined sync RAM), guarded at cnt=0
            // since there is no valid RAM output yet on the first refill cycle
            if (refill_cnt > 0)
                cache_data[index][refill_cnt - 1] <= ram_dout_a;
            refill_cnt <= refill_cnt + 3'd1;
        end
    end
end

endmodule