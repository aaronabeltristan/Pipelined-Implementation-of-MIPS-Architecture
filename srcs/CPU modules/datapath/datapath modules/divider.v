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
    
    reg [WIDTH-1:0] dividend_latch, divisor_latch;
    reg signed_op_reg;
    reg quotient_neg;
    reg remainder_neg;

    assign busy = (state != IDLE || start);

    // Calculation Wires
    wire [WIDTH*2-1:0] shifted_reg = {combined_reg[WIDTH*2-2:0], 1'b0};
    wire [WIDTH-1:0]   upper_shifted = shifted_reg[WIDTH*2-1 : WIDTH];

    // Absolute Value for LZC and unsigned calculation
    wire [WIDTH-1:0] abs_dividend = (signed_op_reg && dividend_latch[WIDTH-1]) ? -dividend_latch : dividend_latch;
    wire [WIDTH-1:0] abs_divisor  = (signed_op_reg && divisor_latch[WIDTH-1])  ? -divisor_latch  : divisor_latch;

    // --- REFINED 32-BIT LZC LOGIC (Combinational) ---
    reg [5:0] lzc;
    always @(*) begin
        if (abs_dividend == 0) begin
            lzc = 6'd32;
        end else begin
            lzc = 6'd0;
            // Binary search style priority encoding
            if (abs_dividend[31:16] == 16'b0) lzc = lzc + 16;
            if (abs_dividend[31-lzc -: 8] == 8'b0)  lzc = lzc + 8;
            if (abs_dividend[31-lzc -: 4] == 4'b0)  lzc = lzc + 4;
            if (abs_dividend[31-lzc -: 2] == 2'b0)  lzc = lzc + 2;
            if (abs_dividend[31-lzc]      == 1'b0)  lzc = lzc + 1;
        end
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE;
            done  <= 1'b0;
            {quotient, remainder, count} <= 0;
            {dividend_latch, divisor_latch, divisor_reg, combined_reg} <= 0;
        end else begin
            case (state)
                IDLE: begin
                    done <= 1'b0;
                    if (start) begin
                        dividend_latch <= dividend;
                        divisor_latch  <= divisor;
                        signed_op_reg  <= signed_op;
                        
                        if (divisor == 0) begin
                            quotient  <= 32'hFFFFFFFF; 
                            remainder <= dividend;
                            done      <= 1'b1;
                            state     <= IDLE;
                        end else begin
                            state <= PREPARE;
                        end
                    end
                end

                PREPARE: begin
                    // Determine signs
                    quotient_neg  <= signed_op_reg && (dividend_latch[WIDTH-1] ^ divisor_latch[WIDTH-1]);
                    remainder_neg <= signed_op_reg && dividend_latch[WIDTH-1];

                    // Prepare operands
                    divisor_reg   <= abs_divisor;
                    
                    // Load absolute dividend and skip leading zeros using the refined LZC
                    // This jumps the counter directly to the first significant bit
                    combined_reg <= { {WIDTH{1'b0}}, abs_dividend } << lzc;
                    count <= lzc;
                    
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
                    // Adjust signs for output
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