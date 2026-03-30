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

    // State machine encoding
    localparam IDLE    = 2'b00,
               PREPARE = 2'b01,
               CALC    = 2'b10,
               FINISH  = 2'b11;

    reg [1:0] state;
    reg [WIDTH-1:0] divisor_reg;
    reg [WIDTH*2-1:0] combined_reg; // Upper half: Remainder, Lower half: Quotient
    reg [$clog2(WIDTH):0] count;
    reg signed_op_reg;
    
    reg quotient_neg;
    reg remainder_neg;

    assign busy = (state != IDLE);

    // Internal wires for the CALC step logic
    wire [WIDTH*2-1:0] shifted_reg = {combined_reg[WIDTH*2-2:0], 1'b0};
    wire [WIDTH-1:0]   upper_shifted = shifted_reg[WIDTH*2-1 : WIDTH];

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE;
            done  <= 1'b0;
            quotient <= 0;
            remainder <= 0;
            count <= 0;
        end else begin
            case (state)
                IDLE: begin
                    done <= 1'b0;
                    signed_op_reg <= 1'b0;
                    if (start) begin
                        signed_op_reg <= signed_op;
                        if (divisor == 0) begin
                            // MIPS: Divide by zero results are undefined. Thus, quotient and remainder becomes 0.
                            quotient  <= {WIDTH{1'b0}}; 
                            remainder <= {WIDTH{1'b0}};
                            done      <= 1'b1;
                            state     <= IDLE;
                        end else begin
                            state <= PREPARE;
                        end
                    end
                end

                PREPARE: begin
                    // 1. Record signs for MIPS compliance
                    // Quotient is neg if signs differ. Remainder sign = Dividend sign.
                    quotient_neg  <= signed_op_reg && (dividend[WIDTH-1] ^ divisor[WIDTH-1]);
                    remainder_neg <= signed_op_reg && dividend[WIDTH-1];

                    // 2. Load Absolute values
                    divisor_reg  <= (signed_op_reg && divisor[WIDTH-1])  ? -divisor  : divisor;
                    combined_reg <= { {WIDTH{1'b0}}, (signed_op_reg && dividend[WIDTH-1]) ? -dividend : dividend };
                    
                    count <= 0;
                    state <= CALC;
                end

                CALC: begin
                    if (count < WIDTH) begin
                        // Restoring Algorithm:
                        // If the divisor "fits" into the shifted upper half:
                        if (upper_shifted >= divisor_reg) begin
                            // Subtract divisor and set the new quotient bit to 1
                            combined_reg <= { (upper_shifted - divisor_reg), shifted_reg[WIDTH-1:1], 1'b1 };
                        end else begin
                            // Otherwise, just keep the shifted value (quotient bit 0)
                            combined_reg <= shifted_reg;
                        end
                        count <= count + 1;
                    end else begin
                        state <= FINISH;
                    end
                end

                FINISH: begin
                    // Final 2's complement correction based on recorded signs
                    quotient  <= quotient_neg  ? -combined_reg[WIDTH-1:0]   : combined_reg[WIDTH-1:0];
                    remainder <= remainder_neg ? -combined_reg[WIDTH*2-1:WIDTH] : combined_reg[WIDTH*2-1:WIDTH];
                    done      <= 1'b1;
                    state     <= IDLE;
                end

                default: state <= IDLE;
            endcase
        end
    end
endmodule