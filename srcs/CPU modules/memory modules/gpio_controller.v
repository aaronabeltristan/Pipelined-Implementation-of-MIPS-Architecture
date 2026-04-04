//   Metastability-safe GPIO controller for interfacing external pins to CPU.
//   Provides synchronous read/write access to 32-bit external registers.
//   - Writes update external outputs on the rising clock edge when enabled.
//   - Reads are passed through a 2-stage synchronizer to prevent metastability,
//     introducing a 2-cycle latency.
//   - gpio_ready signals completion to the bus controller, indicating when
//     reads/writes can be considered valid.
//
// Interface:
//   clk         - System clock
//   rst         - Synchronous reset
//   en          - Module enable
//   cs          - Chip select for the GPIO peripheral
//   write_en    - Write enable (1 for write, 0 for read)
//   w_data      - Data to be written to external outputs
//   r_data      - Read data from external inputs
//   gpio_ready  - Ready signal to bus controller (completion signal)
//   external_in - 32-bit input from external pins
//   external_out- 32-bit output to external pins

module gpio_controller (
    input  wire        clk,
    input  wire        rst,
    input  wire        en,
    input  wire        cs,
    input  wire        write_en,
    input  wire [31:0] w_data,
    output wire [31:0] r_data,
    output wire        gpio_ready,
    input  wire [31:0] external_in,
    output reg  [31:0] external_out
);

    reg [31:0] sync_stage1;
    reg [31:0] sync_stage2;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            sync_stage1 <= 32'h0;
            sync_stage2 <= 32'h0;
        end else begin
            sync_stage1 <= external_in;
            sync_stage2 <= sync_stage1;
        end
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            external_out <= 32'h0;
        end else if (en && cs && write_en) begin
            external_out <= w_data;
        end
    end

    reg [1:0] read_pipeline;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            read_pipeline <= 2'b00;
        end else begin
            read_pipeline[0] <= en && cs && !write_en;
            read_pipeline[1] <= read_pipeline[0];
        end
    end

    assign gpio_ready = (en && cs && write_en)
                      | read_pipeline[1];

    assign r_data = (en && cs) ? sync_stage2 : 32'h0;

endmodule