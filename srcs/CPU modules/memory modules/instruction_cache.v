//   A 1KB direct-mapped instruction cache with 64 cache lines, each holding
//   4 words (32-bit). Provides fast instruction fetch for the CPU with
//   stall signaling on cache misses. Supports synchronous refill from
//   a dual-port RAM (DPRAM) and handles pipelined word loading.
//
// Interface:
//   clk         - System clock
//   rst         - Synchronous reset
//   cpu_pc      - CPU program counter input
//   instruction - Fetched instruction output
//   stall       - High when cache miss/refill stalls CPU
//   ram_dout_a  - Data output from DPRAM
//   ram_addr_a  - Address output to DPRAM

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

    // 64 Blocks, each holding 4 Words -> 1KB Cache
    reg [31:0] cache_data [0:63][0:3];
    reg [21:0] cache_tags [0:63];
    reg [63:0] valid_bits;

    // Address Breakdown
    wire [21:0] current_tag  = cpu_pc[31:10];
    wire [5:0]  index        = cpu_pc[9:4];
    wire [1:0]  word_select  = cpu_pc[3:2];

    // Hit Logic
    wire hit = valid_bits[index] && (cache_tags[index] == current_tag);

    // Refill State Machine
    reg [2:0] refill_cnt;
    reg       is_refilling;

    always @(*) begin
        stall       = 1'b1;
        instruction = 32'h0;
        ram_addr_a  = {cpu_pc[31:4], 4'b0000};

        if (hit && !is_refilling) begin
            stall       = 1'b0;
            instruction = cache_data[index][word_select];
            ram_addr_a  = cpu_pc;
        end else if (is_refilling) begin
            stall      = 1'b1;
            ram_addr_a = {cpu_pc[31:4], refill_cnt[1:0], 2'b00};
        end
    end

    always @(posedge clk) begin
        if (rst) begin
            valid_bits   <= 64'h0;
            refill_cnt   <= 3'd0;
            is_refilling <= 1'b0;
        end else if (stall && !is_refilling) begin
            is_refilling <= 1'b1;
            refill_cnt   <= 3'd0;
        end else if (is_refilling) begin
            if (refill_cnt == 3'd4) begin
                cache_data[index][2'b11] <= ram_dout_a;
                cache_tags[index]        <= current_tag;
                valid_bits[index]        <= 1'b1;
                is_refilling             <= 1'b0;
                refill_cnt               <= 3'd0;
            end else begin
                if (refill_cnt > 0)
                    cache_data[index][refill_cnt - 1] <= ram_dout_a;
                refill_cnt <= refill_cnt + 3'd1;
            end
        end
    end

endmodule