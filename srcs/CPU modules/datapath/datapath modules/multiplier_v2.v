module multiplier_v2 (
    input clk,
    input rst,
    input start_mul,
    input [32:0] multiplicand,
    input [32:0] multiplier,
    output [63:0] product,
    output done
);
    
    wire [32:0] MD = multiplicand;
    wire [32:0] MR = multiplier;
    
    wire [63:0] final_sum;
    wire [63:0] final_carry;
    wire signed [63:0] raw_pp [0:16];

    // --- PARTIAL PRODUCT GENERATION ---
    booth_encoder_radix4 M0  (MD, {MR[1],  MR[0],  1'b0},   raw_pp[0]);
    booth_encoder_radix4 M1  (MD, {MR[3],  MR[2],  MR[1]},  raw_pp[1]);
    booth_encoder_radix4 M2  (MD, {MR[5],  MR[4],  MR[3]},  raw_pp[2]);
    booth_encoder_radix4 M3  (MD, {MR[7],  MR[6],  MR[5]},  raw_pp[3]);
    booth_encoder_radix4 M4  (MD, {MR[9],  MR[8],  MR[7]},  raw_pp[4]);
    booth_encoder_radix4 M5  (MD, {MR[11], MR[10], MR[9]},  raw_pp[5]);
    booth_encoder_radix4 M6  (MD, {MR[13], MR[12], MR[11]}, raw_pp[6]);
    booth_encoder_radix4 M7  (MD, {MR[15], MR[14], MR[13]}, raw_pp[7]);
    booth_encoder_radix4 M8  (MD, {MR[17], MR[16], MR[15]}, raw_pp[8]);
    booth_encoder_radix4 M9  (MD, {MR[19], MR[18], MR[17]}, raw_pp[9]);
    booth_encoder_radix4 M10 (MD, {MR[21], MR[20], MR[19]}, raw_pp[10]);
    booth_encoder_radix4 M11 (MD, {MR[23], MR[22], MR[21]}, raw_pp[11]);
    booth_encoder_radix4 M12 (MD, {MR[25], MR[24], MR[23]}, raw_pp[12]);
    booth_encoder_radix4 M13 (MD, {MR[27], MR[26], MR[25]}, raw_pp[13]);
    booth_encoder_radix4 M14 (MD, {MR[29], MR[28], MR[27]}, raw_pp[14]);
    booth_encoder_radix4 M15 (MD, {MR[31], MR[30], MR[29]}, raw_pp[15]);
    booth_encoder_radix4 M16 (MD, {1'b0,   MR[32], MR[31]}, raw_pp[16]);
    
    // Alignment - must be signed so arithmetic left-shift preserves sign extension
    wire signed [63:0] aligned_pp [0:16]; // ? FIXED: was plain wire [63:0]
    assign aligned_pp[0]  = raw_pp[0];
    assign aligned_pp[1]  = raw_pp[1]  <<< 2;
    assign aligned_pp[2]  = raw_pp[2]  <<< 4;
    assign aligned_pp[3]  = raw_pp[3]  <<< 6;
    assign aligned_pp[4]  = raw_pp[4]  <<< 8;
    assign aligned_pp[5]  = raw_pp[5]  <<< 10;
    assign aligned_pp[6]  = raw_pp[6]  <<< 12;
    assign aligned_pp[7]  = raw_pp[7]  <<< 14;
    assign aligned_pp[8]  = raw_pp[8]  <<< 16;
    assign aligned_pp[9]  = raw_pp[9]  <<< 18;
    assign aligned_pp[10] = raw_pp[10] <<< 20;
    assign aligned_pp[11] = raw_pp[11] <<< 22;
    assign aligned_pp[12] = raw_pp[12] <<< 24;
    assign aligned_pp[13] = raw_pp[13] <<< 26;
    assign aligned_pp[14] = raw_pp[14] <<< 28;
    assign aligned_pp[15] = raw_pp[15] <<< 30;
    assign aligned_pp[16] = raw_pp[16] <<< 32;
    
    // WALLACE TREE STAGES 
    // Stage 1: 17 ? 12
    wire [63:0] s1_pp [0:11];
    compressor_3to2 stg1_C0 (aligned_pp[0],  aligned_pp[1],  aligned_pp[2],  s1_pp[0],  s1_pp[1]);
    compressor_3to2 stg1_C1 (aligned_pp[3],  aligned_pp[4],  aligned_pp[5],  s1_pp[2],  s1_pp[3]);
    compressor_3to2 stg1_C2 (aligned_pp[6],  aligned_pp[7],  aligned_pp[8],  s1_pp[4],  s1_pp[5]);
    compressor_3to2 stg1_C3 (aligned_pp[9],  aligned_pp[10], aligned_pp[11], s1_pp[6],  s1_pp[7]);
    compressor_3to2 stg1_C4 (aligned_pp[12], aligned_pp[13], aligned_pp[14], s1_pp[8],  s1_pp[9]);
    compressor_2to2 stg1_C5 (aligned_pp[15], aligned_pp[16],                 s1_pp[10], s1_pp[11]);

    // Stage 2: 12 ? 8
    wire [63:0] s2_pp [0:7];
    compressor_3to2 stg2_C0 (s1_pp[0], s1_pp[1],  s1_pp[2],  s2_pp[0], s2_pp[1]);
    compressor_3to2 stg2_C1 (s1_pp[3], s1_pp[4],  s1_pp[5],  s2_pp[2], s2_pp[3]);
    compressor_3to2 stg2_C2 (s1_pp[6], s1_pp[7],  s1_pp[8],  s2_pp[4], s2_pp[5]);
    compressor_3to2 stg2_C3 (s1_pp[9], s1_pp[10], s1_pp[11], s2_pp[6], s2_pp[7]);

    // Stage 3: 8 ? 6
    wire [63:0] s3_pp [0:5];
    compressor_3to2 stg3_C0 (s2_pp[0], s2_pp[1], s2_pp[2], s3_pp[0], s3_pp[1]);
    compressor_3to2 stg3_C1 (s2_pp[3], s2_pp[4], s2_pp[5], s3_pp[2], s3_pp[3]);
    compressor_2to2 stg3_C2 (s2_pp[6], s2_pp[7],           s3_pp[4], s3_pp[5]);

    // Stage 4: 6 ? 4
    wire [63:0] s4_pp [0:3];
    compressor_3to2 stg4_C0 (s3_pp[0], s3_pp[1], s3_pp[2], s4_pp[0], s4_pp[1]);
    compressor_3to2 stg4_C1 (s3_pp[3], s3_pp[4], s3_pp[5], s4_pp[2], s4_pp[3]);

    // Stage 5: 4 ? 3
    wire [63:0] s5_pp [0:2];
    compressor_3to2 stg5_C0 (s4_pp[0], s4_pp[1], s4_pp[2], s5_pp[0], s5_pp[1]);
    assign s5_pp[2] = s4_pp[3];

    // Stage 6: 3 ? 2
    compressor_3to2 stg6_C0 (s5_pp[0], s5_pp[1], s5_pp[2], final_sum, final_carry);

    assign done = 1'b1;

    // --- FINAL OUTPUT ---
    assign product = final_sum + final_carry;
    
endmodule