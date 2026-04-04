module gpio_controller (
    input  wire        clk,
    input  wire        rst,
    input  wire        en,
    input  wire        cs,
    input  wire        write_en,
    input  wire [31:0] w_data,
    output wire [31:0] r_data,
    output wire        gpio_ready,      // Added: completion signal to bus_controller

    // Physical Pins
    input  wire [31:0] external_in,
    output reg  [31:0] external_out
);

    // =========================================================================
    // Two-stage synchroniser for external_in.
    // Async external pins must not feed directly into the CPU data path.
    // Two FF stages reduce metastability probability to negligible levels.
    // The 2-cycle latency here is what dictates the read_pipeline depth below.
    // =========================================================================
    reg [31:0] sync_stage1;
    reg [31:0] sync_stage2;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            sync_stage1 <= 32'h0;
            sync_stage2 <= 32'h0;
        end else begin
            sync_stage1 <= external_in;  // stage 1: capture raw pin
            sync_stage2 <= sync_stage1;  // stage 2: metastability resolved
        end
    end

    // =========================================================================
    // Output Register
    // Writes are registered — external_out updates on the clock edge following
    // the cycle where cs, write_en, and en are all asserted.
    // =========================================================================
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            external_out <= 32'h0;
        end else if (en && cs && write_en) begin
            external_out <= w_data;
        end
    end

    // =========================================================================
    // gpio_ready: Completion signal back to bus_controller.
    //
    // Write path: the bus controller drives cs+write_en for one cycle and the
    //   data is captured on that same rising edge. Ready is asserted the same
    //   cycle so the cache stall is released at the next clock.
    //
    // Read path: sync_stage2 is only valid 2 cycles after external_in is
    //   sampled. A 2-bit shift register delays the read-initiation pulse by
    //   exactly 2 cycles to match synchroniser latency.
    //
    //   Cycle 0: cs=1, write_en=0  → read_pipeline[0] set
    //   Cycle 1: read_pipeline[1]  ← read_pipeline[0], sync_stage1 valid
    //   Cycle 2: gpio_ready=1      ← read_pipeline[1], sync_stage2 valid 
    // =========================================================================
    reg [1:0] read_pipeline;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            read_pipeline <= 2'b00;
        end else begin
            read_pipeline[0] <= en && cs && !write_en; // read initiated
            read_pipeline[1] <= read_pipeline[0];       // delayed one more cycle
        end
    end

    assign gpio_ready = (en && cs && write_en)  // writes: same-cycle ready
                      |  read_pipeline[1];       // reads: ready after 2 cycles

    // =========================================================================
    // Read Data Output
    // Gated by en and cs — returns 0 when peripheral is inactive.
    // sync_stage2 ensures metastability-safe data.
    // =========================================================================
    assign r_data = (en && cs) ? sync_stage2 : 32'h0;

endmodule