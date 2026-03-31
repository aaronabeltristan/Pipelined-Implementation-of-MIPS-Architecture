module divider #(parameter WIDTH = 32) (
    input  wire              clk,
    input  wire              rst,
    input  wire              start,
    input  wire              signed_op,     // 1 = DIV, 0 = DIVU
    input  wire [WIDTH-1:0]  dividend,
    input  wire [WIDTH-1:0]  divisor,
    output reg  [WIDTH-1:0]  quotient,      // LO
    output reg  [WIDTH-1:0]  remainder,     // HI
    output wire              busy,
    output reg               done
);

    localparam IDLE    = 2'b00,
               PREPARE = 2'b01,
               CALC    = 2'b10,
               FINISH  = 2'b11;

    reg [1:0] state;
    reg [WIDTH-1:0] divisor_reg;
    reg [WIDTH*2-1:0] combined_reg; 
    reg [5:0] count;
    
    // Internal Latches for Sign/Op protection
    reg [WIDTH-1:0] dividend_latch, divisor_latch;
    reg signed_op_reg;
    reg quotient_neg;
    reg remainder_neg;

    assign busy = (state != IDLE || start);

    // Calculation Wires
    wire [WIDTH*2-1:0] shifted_reg = {combined_reg[WIDTH*2-2:0], 1'b0};
    wire [WIDTH-1:0]   upper_shifted = shifted_reg[WIDTH*2-1 : WIDTH];

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE;
            done  <= 1'b0;
            {quotient, remainder, count} <= 0;
        end else begin
            case (state)
                IDLE: begin
                    done <= 1'b0;
                    if (start) begin
                        // --- CRITICAL: LATCH UPON START ---
                        dividend_latch <= dividend;
                        divisor_latch  <= divisor;
                        signed_op_reg  <= signed_op;
                        
                        if (divisor == 0) begin
                            quotient  <= 0;
                            remainder <= 0;
                            done      <= 1'b1;
                            state     <= IDLE;
                        end else begin
                            state <= PREPARE;
                        end
                    end
                end

                PREPARE: begin
                    // Use the LATCHED values, not the input wires
                    quotient_neg  <= signed_op_reg && (dividend_latch[WIDTH-1] ^ divisor_latch[WIDTH-1]);
                    remainder_neg <= signed_op_reg && dividend_latch[WIDTH-1];

                    // Load Absolute values from latches
                    divisor_reg  <= (signed_op_reg && divisor_latch[WIDTH-1])  ? -divisor_latch  : divisor_latch;
                    combined_reg <= { {WIDTH{1'b0}}, (signed_op_reg && dividend_latch[WIDTH-1]) ? -dividend_latch : dividend_latch };
                    
                    count <= 0;
                    state <= CALC;
                end

                CALC: begin
                    if (count < WIDTH) begin
                        if (upper_shifted >= divisor_reg) begin
                            combined_reg <= { (upper_shifted - divisor_reg), shifted_reg[WIDTH-1:1], 1'b1 };
                        end else begin
                            combined_reg <= shifted_reg;
                        end
                        count <= count + 1;
                    end else begin
                        state <= FINISH;
                    end
                end

                FINISH: begin
                    quotient  <= quotient_neg  ? -combined_reg[WIDTH-1:0]   : combined_reg[WIDTH-1:0];
                    remainder <= remainder_neg ? -combined_reg[WIDTH*2-1:WIDTH] : combined_reg[WIDTH*2-1:WIDTH];
                    done  <= 1'b1;
                    state <= IDLE;
                end

                default: state <= IDLE;
            endcase
        end
    end
endmodule