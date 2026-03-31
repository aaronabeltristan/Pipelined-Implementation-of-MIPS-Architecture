module multiplier(
    input clk,
    input rst,          // Added rst for safety
    input start,
    input is_signed,
    input [31:0] multiplicand,
    input [31:0] multiplier,
    output busy,
    output reg [63:0] product
);
    
    reg signed [32:0] MD_reg; 
    reg        [32:0] MR_reg;
    
    // --- FIXED BUSY LOGIC ---
    reg state; 
    // State 0: Idle
    // State 1: Operands latched, Tree calculating, done

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= 1'b0;
            product <= 64'd0;
        end else begin
            case (state)
                1'b0: if (start) state <= 1'b1; // Move to calc
                1'b1: state <= 1'b0;            // Done in one cycle
                default: state <= 1'b0;
            endcase
        end
    end

    // Busy is high as long as we are not in Idle
    assign busy = (start || state == 1'b1);

    // --- OPERAND LATCHING ---
    // Only latch when we FIRST see start and are not already busy
    always @(posedge clk) begin
        if (start && state == 2'b00) begin
            if (is_signed) begin
                MD_reg <= {multiplicand[31], multiplicand};
                MR_reg <= {multiplier[31], multiplier};
            end else begin
                MD_reg <= {1'b0, multiplicand};
                MR_reg <= {1'b0, multiplier};
            end   
        end
    end
    
    wire signed [63:0] raw_pp [0:16]; // Changed to 16 to hold exactly 17 rows (0 to 16)
    // Manual Window Mapping
    booth_encoder_radix4 M0  (MD_reg, {MR_reg[1],  MR_reg[0],  1'b0},       raw_pp[0]);
    booth_encoder_radix4 M1  (MD_reg, {MR_reg[3],  MR_reg[2],  MR_reg[1]},  raw_pp[1]);
    booth_encoder_radix4 M2  (MD_reg, {MR_reg[5],  MR_reg[4],  MR_reg[3]},  raw_pp[2]);
    booth_encoder_radix4 M3  (MD_reg, {MR_reg[7],  MR_reg[6],  MR_reg[5]},  raw_pp[3]);
    booth_encoder_radix4 M4  (MD_reg, {MR_reg[9],  MR_reg[8],  MR_reg[7]},  raw_pp[4]);
    booth_encoder_radix4 M5  (MD_reg, {MR_reg[11], MR_reg[10], MR_reg[9]},  raw_pp[5]);
    booth_encoder_radix4 M6  (MD_reg, {MR_reg[13], MR_reg[12], MR_reg[11]}, raw_pp[6]);
    booth_encoder_radix4 M7  (MD_reg, {MR_reg[15], MR_reg[14], MR_reg[13]}, raw_pp[7]);
    booth_encoder_radix4 M8  (MD_reg, {MR_reg[17], MR_reg[16], MR_reg[15]}, raw_pp[8]);
    booth_encoder_radix4 M9  (MD_reg, {MR_reg[19], MR_reg[18], MR_reg[17]}, raw_pp[9]);
    booth_encoder_radix4 M10 (MD_reg, {MR_reg[21], MR_reg[20], MR_reg[19]}, raw_pp[10]);
    booth_encoder_radix4 M11 (MD_reg, {MR_reg[23], MR_reg[22], MR_reg[21]}, raw_pp[11]);
    booth_encoder_radix4 M12 (MD_reg, {MR_reg[25], MR_reg[24], MR_reg[23]}, raw_pp[12]);
    booth_encoder_radix4 M13 (MD_reg, {MR_reg[27], MR_reg[26], MR_reg[25]}, raw_pp[13]);
    booth_encoder_radix4 M14 (MD_reg, {MR_reg[29], MR_reg[28], MR_reg[27]}, raw_pp[14]);
    booth_encoder_radix4 M15 (MD_reg, {MR_reg[31], MR_reg[30], MR_reg[29]}, raw_pp[15]);
    
    // M16 handles the final sign-extended bits. 
    booth_encoder_radix4 M16 (MD_reg, {MR_reg[32], MR_reg[32], MR_reg[31]}, raw_pp[16]);
    
    // Alignment of partial products
    wire [63:0] aligned_pp [0:16];
    assign aligned_pp[0]  = raw_pp[0];               // Shift by 0
    assign aligned_pp[1]  = raw_pp[1]  <<< 2;        // Shift by 2
    assign aligned_pp[2]  = raw_pp[2]  <<< 4;        // Shift by 4
    assign aligned_pp[3]  = raw_pp[3]  <<< 6;        // Shift by 6
    assign aligned_pp[4]  = raw_pp[4]  <<< 8;        // Shift by 8
    assign aligned_pp[5]  = raw_pp[5]  <<< 10;       // Shift by 10
    assign aligned_pp[6]  = raw_pp[6]  <<< 12;       // Shift by 12
    assign aligned_pp[7]  = raw_pp[7]  <<< 14;       // Shift by 14
    assign aligned_pp[8]  = raw_pp[8]  <<< 16;       // Shift by 16
    assign aligned_pp[9]  = raw_pp[9]  <<< 18;       // Shift by 18
    assign aligned_pp[10] = raw_pp[10] <<< 20;       // Shift by 20
    assign aligned_pp[11] = raw_pp[11] <<< 22;       // Shift by 22
    assign aligned_pp[12] = raw_pp[12] <<< 24;       // Shift by 24
    assign aligned_pp[13] = raw_pp[13] <<< 26;       // Shift by 26
    assign aligned_pp[14] = raw_pp[14] <<< 28;       // Shift by 28
    assign aligned_pp[15] = raw_pp[15] <<< 30;       // Shift by 30
    assign aligned_pp[16] = raw_pp[16] <<< 32;       // Shift by 32
    
    
    // WALLACE TREE STAGES 
    // Stage 1: 17 rows -> 12 rows (5 groups of 3, 1 group of 2)
    wire [63:0] s1_pp [0:11];
    compressor_3to2 stg1_C0 (aligned_pp[0],  aligned_pp[1],  aligned_pp[2],  s1_pp[0], s1_pp[1]);
    compressor_3to2 stg1_C1 (aligned_pp[3],  aligned_pp[4],  aligned_pp[5],  s1_pp[2], s1_pp[3]);
    compressor_3to2 stg1_C2 (aligned_pp[6],  aligned_pp[7],  aligned_pp[8],  s1_pp[4], s1_pp[5]);
    compressor_3to2 stg1_C3 (aligned_pp[9],  aligned_pp[10], aligned_pp[11], s1_pp[6], s1_pp[7]);
    compressor_3to2 stg1_C4 (aligned_pp[12], aligned_pp[13], aligned_pp[14], s1_pp[8], s1_pp[9]);
    compressor_2to2 stg1_C5 (aligned_pp[15], aligned_pp[16],                 s1_pp[10], s1_pp[11]);

    // Stage 2: 12 rows -> 8 rows (4 groups of 3)
    wire [63:0] s2_pp [0:7];
    compressor_3to2 stg2_C0 (s1_pp[0], s1_pp[1],  s1_pp[2],  s2_pp[0], s2_pp[1]);
    compressor_3to2 stg2_C1 (s1_pp[3], s1_pp[4],  s1_pp[5],  s2_pp[2], s2_pp[3]);
    compressor_3to2 stg2_C2 (s1_pp[6], s1_pp[7],  s1_pp[8],  s2_pp[4], s2_pp[5]);
    compressor_3to2 stg2_C3 (s1_pp[9], s1_pp[10], s1_pp[11], s2_pp[6], s2_pp[7]);

    // Stage 3: 8 rows -> 6 rows (2 groups of 3, 1 group of 2)
    wire [63:0] s3_pp [0:5];
    compressor_3to2 stg3_C0 (s2_pp[0], s2_pp[1], s2_pp[2], s3_pp[0], s3_pp[1]);
    compressor_3to2 stg3_C1 (s2_pp[3], s2_pp[4], s2_pp[5], s3_pp[2], s3_pp[3]);
    compressor_2to2 stg3_C2 (s2_pp[6], s2_pp[7],           s3_pp[4], s3_pp[5]);

    // Stage 4: 6 rows -> 4 rows (2 groups of 3)
    wire [63:0] s4_pp [0:3];
    compressor_3to2 stg4_C0 (s3_pp[0], s3_pp[1], s3_pp[2], s4_pp[0], s4_pp[1]);
    compressor_3to2 stg4_C1 (s3_pp[3], s3_pp[4], s3_pp[5], s4_pp[2], s4_pp[3]);

    // Stage 5: 4 rows -> 3 rows (1 group of 3, 1 leftover passes through)
    wire [63:0] s5_pp [0:2];
    compressor_3to2 stg5_C0 (s4_pp[0], s4_pp[1], s4_pp[2], s5_pp[0], s5_pp[1]);
    assign s5_pp[2] = s4_pp[3]; // Just passes straight down

    // Stage 6: 3 rows -> 2 rows (1 group of 3)
    wire [63:0] final_sum;
    wire [63:0] final_carry;
    compressor_3to2 stg6_C0 (s5_pp[0], s5_pp[1], s5_pp[2], final_sum, final_carry);

    // --- PRODUCT REGISTRATION ---
    always @(posedge clk) begin
        // The product is ready when moving from state 1 to state 2
        if (state == 1'b1) begin
            product <= final_sum + final_carry; 
        end
        end
endmodule