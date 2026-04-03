//module divider #(parameter WIDTH = 32) (
//    input  wire               clk,
//    input  wire               rst,
//    input  wire               start,
//    input  wire               signed_op,
//    input  wire [WIDTH-1:0]   dividend,
//    input  wire [WIDTH-1:0]   divisor,
//    output reg  [WIDTH-1:0]   quotient,
//    output reg  [WIDTH-1:0]   remainder,
//    output wire               busy,
//    output reg                done
//);

//    // --- State Machine ---
//    localparam IDLE = 1'b0, CALC = 1'b1;
//    reg state;
//    reg [5:0] count;

//    // --- High-Speed Registers ---
//    reg signed [WIDTH+2:0] p_rem; // Partial Remainder (Redundant/Signed)
//    reg [WIDTH-1:0] q_acc, q_minus_1; // OTF Quotient Conversion registers
//    reg [WIDTH-1:0] d_reg;
//    reg q_neg, r_neg;

//    assign busy = (state != IDLE || start);

//    // --- Pre-processing (Cycle 0) ---
//    wire [WIDTH-1:0] abs_dividend = (signed_op && dividend[WIDTH-1]) ? -dividend : dividend;
//    wire [WIDTH-1:0] abs_divisor  = (signed_op && divisor[WIDTH-1])  ? -divisor  : divisor;

//    // --- Digit Selection Logic (P-D Approximation) ---
//    // In optimized ASIC/FPGA, this is a LUT looking at ~4 bits of p_rem and ~3 bits of d_reg
//    reg signed [2:0] q_digit;
//    always @(*) begin
//        casez (p_rem[WIDTH+2:WIDTH-1]) // Look at the top 4 bits of the remainder
//            4'b01??: q_digit = 3'sd2;  // Positive large
//            4'b001?: q_digit = 3'sd1;  // Positive small
//            4'b000?: q_digit = 3'sd0;  // Near zero
//            4'b111?: q_digit = 3'sd0;  // Near zero
//            4'b110?: q_digit = -3'sd1; // Negative small
//            4'b10??: q_digit = -3'sd2; // Negative large
//            default: q_digit = 3'sd0;
//        endcase
//    end

//    // --- On-The-Fly (OTF) Logic ---
//    // Updates Q and Q-1 in parallel to avoid a final subtraction
//    reg [WIDTH-1:0] next_q, next_q_m1;
//    always @(*) begin
//        case (q_digit)
//            3'sd2:  begin next_q = {q_acc[WIDTH-3:0], 2'b10};      next_q_m1 = {q_acc[WIDTH-3:0], 2'b01};      end
//            3'sd1:  begin next_q = {q_acc[WIDTH-3:0], 2'b01};      next_q_m1 = {q_acc[WIDTH-3:0], 2'b00};      end
//            3'sd0:  begin next_q = {q_acc[WIDTH-3:0], 2'b00};      next_q_m1 = {q_minus_1[WIDTH-3:0], 2'b11};  end
//            -3'sd1: begin next_q = {q_minus_1[WIDTH-3:0], 2'b11};  next_q_m1 = {q_minus_1[WIDTH-3:0], 2'b10};  end
//            -3'sd2: begin next_q = {q_minus_1[WIDTH-3:0], 2'b10};  next_q_m1 = {q_minus_1[WIDTH-3:0], 2'b01};  end
//            default: begin next_q = q_acc; next_q_m1 = q_minus_1; end
//        endcase
//    end

//    // --- Sequential Logic ---
//    always @(posedge clk or posedge rst) begin
//        if (rst) begin
//            state <= IDLE;
//            done  <= 0;
//        end else begin
//            case (state)
//                IDLE: begin
//                    done <= 1'b0;
//                    if (start) begin
//                        if (divisor == 0) begin
//                            quotient <= 32'hFFFFFFFF; remainder <= dividend;
//                            done <= 1'b1;
//                        end else begin
//                            d_reg <= abs_divisor;
//                            q_neg <= signed_op && (dividend[WIDTH-1] ^ divisor[WIDTH-1]);
//                            r_neg <= signed_op && dividend[WIDTH-1];
//                            p_rem <= {3'b0, abs_dividend};
//                            q_acc <= 0;
//                            q_minus_1 <= 0;
//                            count <= 0;
//                            state <= CALC;
//                        end
//                    end
//                end

//                CALC: begin
//                    if (count < (WIDTH/2)) begin
//                        // Remainder Update: w[j+1] = 4*w[j] - q[j]*d
//                        case (q_digit)
//                            3'sd2:  p_rem <= (p_rem << 2) - (d_reg << 1);
//                            3'sd1:  p_rem <= (p_rem << 2) - d_reg;
//                            3'sd0:  p_rem <= (p_rem << 2);
//                            -3'sd1: p_rem <= (p_rem << 2) + d_reg;
//                            -3'sd2: p_rem <= (p_rem << 2) + (d_reg << 1);
//                        endcase
                        
//                        q_acc     <= next_q;
//                        q_minus_1 <= next_q_m1;
//                        count     <= count + 1;
//                    end else begin
//                        // Final Correction (Restoration)
//                        // If p_rem is negative, we use the "Q-1" register and add D to remainder
//                        if (p_rem < 0) begin
//                            quotient  <= q_neg ? -(q_acc - 1) : (q_acc - 1);
//                            remainder <= r_neg ? -(p_rem[WIDTH-1:0] + d_reg) : (p_rem[WIDTH-1:0] + d_reg);
//                        end else begin
//                            quotient  <= q_neg ? -q_acc : q_acc;
//                            remainder <= r_neg ? -p_rem[WIDTH-1:0] : p_rem[WIDTH-1:0];
//                        end
//                        done  <= 1'b1;
//                        state <= IDLE;
//                    end
//                end
//            endcase
//        end
//    end
//endmodule

module divider #(parameter WIDTH = 32) (
    input  wire              clk,
    input  wire              rst,
    input  wire              start,
    input  wire              signed_op,
    input  wire [WIDTH-1:0]  dividend,
    input  wire [WIDTH-1:0]  divisor,
    output reg  [WIDTH-1:0]  quotient,
    output reg  [WIDTH-1:0]  remainder,
    output wire              busy,
    output reg               done
);

    localparam IDLE = 1'b0, CALC = 1'b1;

    reg             state;
    reg [5:0]       count;
    reg [WIDTH-1:0] d1, d2, d3; 
    reg [WIDTH*2:0] combined_reg; // Extra bit for overflow handling during subtraction
    reg             quotient_neg, remainder_neg;

    assign busy = (state != IDLE || start);

    // --- Inputs & Signs ---
    wire [WIDTH-1:0] abs_dividend = (signed_op && dividend[WIDTH-1]) ? -dividend : dividend;
    wire [WIDTH-1:0] abs_divisor  = (signed_op && divisor[WIDTH-1])  ? -divisor  : divisor;

    // LZC - Must be even to keep 2-bit pairs aligned
    integer i;
    wire [5:0] lzc;
    msb_search(abs_dividend,lzc,);

    // --- Radix-4 Step Logic ---
    // In each step, we shift left by 2.
    wire [WIDTH*2:0] next_shift = {combined_reg[WIDTH*2-2:0], 2'b00};
    wire [WIDTH-1:0] current_rem = next_shift[WIDTH*2-1 : WIDTH];
    
    reg [1:0]       q_seg;
    reg [WIDTH-1:0] rem_sub;

    always @(*) begin
        if (current_rem >= d3) begin
            q_seg = 2'b11; 
            rem_sub = current_rem - d3; 
        end
        else if (current_rem >= d2) begin q_seg = 2'b10; rem_sub = current_rem - d2; end
        else if (current_rem >= d1) begin q_seg = 2'b01; rem_sub = current_rem - d1; end
        else                        begin q_seg = 2'b00; rem_sub = current_rem;      end
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE;
            done <= 0;
            {quotient, remainder, combined_reg, d1, d2, d3} <= 0;
        end else begin
            case (state)
                IDLE: begin
                    done <= 1'b0;
                    if (start) begin
                        if (divisor == 0) begin
                            quotient <= 32'hFFFFFFFF; remainder <= dividend;
                            done <= 1'b1;
                        end else begin
                            d1 <= abs_divisor;
                            d2 <= abs_divisor << 1;
                            d3 <= (abs_divisor << 1) + abs_divisor;
                            
                            quotient_neg  <= signed_op && (dividend[WIDTH-1] ^ divisor[WIDTH-1]);
                            remainder_neg <= signed_op && dividend[WIDTH-1];
                            
                            // Initialize combined_reg with abs_dividend shifted by LZC
                            combined_reg <= {1'b0, {WIDTH{1'b0}}, abs_dividend} << lzc;
                            count <= lzc;
                            state <= CALC;
                        end
                    end
                end

                CALC: begin
                    if (count < WIDTH) begin
                        combined_reg <= {1'b0, rem_sub, next_shift[WIDTH-1:2], q_seg};
                        count <= count + 2;
                    end else begin
                        // Final result extraction
                        quotient  <= quotient_neg  ? -combined_reg[WIDTH-1:0] : combined_reg[WIDTH-1:0];
                        remainder <= remainder_neg ? -combined_reg[WIDTH*2-1:WIDTH] : combined_reg[WIDTH*2-1:WIDTH];
                        done  <= 1'b1;
                        state <= IDLE;
                    end
                end
            endcase
        end
    end
endmodule

/*module divider #(parameter WIDTH = 32) (
    input  wire              clk,
    input  wire              rst,
    input  wire              start,
    input  wire              signed_op,
    input  wire [WIDTH-1:0]  dividend,
    input  wire [WIDTH-1:0]  divisor,
    output reg  [WIDTH-1:0]  quotient,
    output reg  [WIDTH-1:0]  remainder,
    output wire              busy,
    output reg               done
);

    localparam IDLE = 1'b0, CALC = 1'b1;

    reg         state;
    reg [5:0]   count;
    reg [WIDTH-1:0] divisor_reg;
    reg [WIDTH*2-1:0] combined_reg;
    
    reg quotient_neg, remainder_neg;

    assign busy = (state != IDLE || start);

    // Combinational helpers for the "IDLE -> CALC" transition
    wire [WIDTH-1:0] abs_dividend = (signed_op && dividend[WIDTH-1]) ? -dividend : dividend;
    wire [WIDTH-1:0] abs_divisor  = (signed_op && divisor[WIDTH-1])  ? -divisor  : divisor;

    // Fast LZC (Priority Encoder)
    integer i;
    reg [5:0] lzc;
    always @(*) begin
        lzc = WIDTH;
        for (i = 0; i < WIDTH; i = i + 1) begin
            if (abs_dividend[i]) lzc = (WIDTH-1) - i;
        end
    end

    // Internal calculation wires
    wire [WIDTH*2-1:0] shifted_reg = {combined_reg[WIDTH*2-2:0], 1'b0};
    wire [WIDTH-1:0]   upper_shifted = shifted_reg[WIDTH*2-1 : WIDTH];
    
    // Sign adjustment logic (used to drive output directly from CALC)
    wire [WIDTH-1:0] final_q = (upper_shifted >= divisor_reg) ? 
                               {shifted_reg[WIDTH-1:1], 1'b1} : shifted_reg[WIDTH-1:0];
    wire [WIDTH-1:0] final_r = (upper_shifted >= divisor_reg) ? 
                               (upper_shifted - divisor_reg) : upper_shifted;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state    <= IDLE;
            done     <= 1'b0;
            count    <= 0;
            {quotient, remainder, divisor_reg, combined_reg} <= 0;
        end else begin
            case (state)
                IDLE: begin
                    done <= 1'b0;
                    if (start) begin
                        if (divisor == 0) begin
                            quotient  <= 32'hFFFFFFFF;
                            remainder <= dividend;
                            done      <= 1'b1;
                        end else begin
                            // PREPARE logic moved here: 0-cycle setup
                            divisor_reg   <= abs_divisor;
                            quotient_neg  <= signed_op && (dividend[WIDTH-1] ^ divisor[WIDTH-1]);
                            remainder_neg <= signed_op && dividend[WIDTH-1];
                            combined_reg  <= { {WIDTH{1'b0}}, abs_dividend } << lzc;
                            count         <= lzc;
                            state         <= CALC;
                        end
                    end
                end

                CALC: begin
                    if (count < WIDTH-1) begin
                        if (upper_shifted >= divisor_reg)
                            combined_reg <= { (upper_shifted - divisor_reg), shifted_reg[WIDTH-1:0] | 1'b1 };
                        else
                            combined_reg <= shifted_reg;
                        count <= count + 1;
                    end else begin
                        // FINISH logic moved here: 0-cycle exit
                        quotient  <= quotient_neg  ? -final_q : final_q;
                        remainder <= remainder_neg ? -final_r : final_r;
                        done      <= 1'b1;
                        state     <= IDLE;
                    end
                end
            endcase
        end
    end
endmodule*/