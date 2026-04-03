module instruction_memory (
    input  wire [31:0] address,
    output reg  [31:0] instruction
);

    reg [31:0] instruction_mem [0:255];
    integer i;

    initial begin
        // Initialize memory to 0 (NOPs)
        for (i = 0; i < 256; i = i + 1)
            instruction_mem[i] = 32'h00000000;

        // ============================================================
        // TEST SUITE: LOADED FROM IMAGE HEX
        // Functionality: Likely Recursive Factorial ($a0 = 6)
        // ============================================================
        
        // --- Main Program ---
        instruction_mem[0]  = 32'h20040006; // addi $a0, $zero, 6   (Set input n=6)
        instruction_mem[1]  = 32'h201d00fc; // addi $sp, $zero, 252 (Initialize Stack Pointer)
        instruction_mem[2]  = 32'h0c000006; // jal  address 0x18    (Jump to function)
        instruction_mem[3]  = 32'hac020080; // sw   $v0, 128($zero) (Store result)
        instruction_mem[4]  = 32'hac030084; // sw   $v1, 132($zero) (Store result hi)
        instruction_mem[5]  = 32'h08000005; // j    5               (Halt/Loop)

        // --- Subroutine (Starts at index 6 / Address 0x18) ---
        instruction_mem[6]  = 32'h23bdfff8; // addi $sp, $sp, -8    (Grow stack)
        instruction_mem[7]  = 32'hafa40004; // sw   $a0, 4($sp)     (Save $a0)
        instruction_mem[8]  = 32'hafbf0000; // sw   $ra, 0($sp)     (Save $ra)
        instruction_mem[9]  = 32'h20080002; // addi $t0, $zero, 2   
        instruction_mem[10] = 32'h0088402a; // slt  $t0, $a0, $t0   (Base case check)
        instruction_mem[11] = 32'h11000003; // beq  $t0, $zero, 3   (If n >= 2, branch)
        instruction_mem[12] = 32'h20020001; // addi $v0, $zero, 1   (Return 1)
        instruction_mem[13] = 32'h23bd0008; // addi $sp, $sp, 8     (Pop stack)
        instruction_mem[14] = 32'h03e00008; // jr   $ra             (Return)
        
        // --- Recursive Step ---
        instruction_mem[15] = 32'h2084ffff; // addi $a0, $a0, -1    (n = n - 1)
        instruction_mem[16] = 32'h0c000006; // jal  6               (Recursive call)
        instruction_mem[17] = 32'h8fbf0000; // lw   $ra, 0($sp)     (Restore $ra)
        instruction_mem[18] = 32'h8fa40004; // lw   $a0, 4($sp)     (Restore $a0)
        instruction_mem[19] = 32'h23bd0008; // addi $sp, $sp, 8     (Pop stack)
        instruction_mem[20] = 32'h00440018; // mult $v0, $a0        (v0 = v0 * a0)
        instruction_mem[21] = 32'h00001810; // mfhi $v1             (Get Hi)
        instruction_mem[22] = 32'h00001012; // mflo $v0             (Get Lo)
        instruction_mem[23] = 32'h03e00008; // jr   $ra             (Final return)

    end

    always @(*) begin
        // MIPS uses byte addresses; [9:2] converts 0, 4, 8 to indices 0, 1, 2
        instruction = instruction_mem[address[9:2]];
    end

endmodule

// // module instruction_memory (
// //     input  wire [31:0] address,
// //     output reg  [31:0] instruction
// // );

// //     reg [31:0] instruction_mem [0:255];
// //     integer i;

// //     initial begin
// //         for (i = 0; i < 256; i = i + 1)
// //             instruction_mem[i] = 32'h00000000;

// //         // ============================================================
// //         // TEST SUITE: DIV INSTRUCTION VALIDATION
// //         // ============================================================

// //         // Register usage:
// //         // t0 = dividend - reg8
// //         // t1 = divisor - reg9
// //         // s0 = quotient - reg16
// //         // s1 = remainder - reg17

// //         // ============================================================
// //         // TEST 1: Basic positive division (10 / 3)
// //         // Expected: Q=3, R=1
// //         // ============================================================
// //         instruction_mem[0] = 32'h2008000A; // addi $t0, $zero, 10
// //         instruction_mem[1] = 32'h20090003; // addi $t1, $zero, 3
// //         instruction_mem[2] = 32'h0109001A; // div  $t0, $t1
// //         instruction_mem[3] = 32'h00008012; // mflo $s0
// //         instruction_mem[4] = 32'h00008810; // mfhi $s1

// //         // ============================================================
// //         // TEST 2: Negative dividend (-7 / 3)
// //         // Expected: Q=-2, R=-1
// //         // ============================================================
// //         instruction_mem[5] = 32'h2008FFF9; // addi $t0, $zero, -7
// //         instruction_mem[6] = 32'h20090003; // addi $t1, $zero, 3
// //         instruction_mem[7] = 32'h0109001A; // div
// //         instruction_mem[8] = 32'h00009012; // mflo $s2
// //         instruction_mem[9] = 32'h00009810; // mfhi $s3

// //         // ============================================================
// //         // TEST 3: Negative divisor (7 / -3)
// //         // Expected: Q=-2, R=1
// //         // ============================================================
// //         instruction_mem[10] = 32'h20080007; // addi $t0, 7
// //         instruction_mem[11] = 32'h2009FFFD; // addi $t1, -3
// //         instruction_mem[12] = 32'h0109001A; // div
// //         instruction_mem[13] = 32'h0000A012; // mflo $s4
// //         instruction_mem[14] = 32'h0000A810; // mfhi $s5

// //         // ============================================================
// //         // TEST 4: Both negative (-8 / -2)
// //         // Expected: Q=4, R=0
// //         // ============================================================
// //         instruction_mem[15] = 32'h2008FFF8; // -8
// //         instruction_mem[16] = 32'h2009FFFE; // -2
// //         instruction_mem[17] = 32'h0109001A;
// //         instruction_mem[18] = 32'h0000B012; // mflo $s6
// //         instruction_mem[19] = 32'h0000B810; // mfhi $s7

// //         // ============================================================
// //         // TEST 5: Zero dividend (0 / 5)
// //         // Expected: Q=0, R=0
// //         // ============================================================
// //         instruction_mem[20] = 32'h20080000;
// //         instruction_mem[21] = 32'h20090005;
// //         instruction_mem[22] = 32'h0109001A;
// //         instruction_mem[23] = 32'h0000C012; // mflo $t8
// //         instruction_mem[24] = 32'h0000C810; // mfhi $t9

// //         // ============================================================
// //         // TEST 6: Max positive (0x7FFFFFFF / 2)
// //         // Expected: Q=1073741823, R=1
// //         // ============================================================
// //         instruction_mem[25] = 32'h3C087FFF; // lui
// //         instruction_mem[26] = 32'h3508FFFF; // ori
// //         instruction_mem[27] = 32'h20090002;
// //         instruction_mem[28] = 32'h0109001A;
// //         instruction_mem[29] = 32'h0000D012; // mflo $s0
// //         instruction_mem[30] = 32'h0000D810; // mfhi $s1

// //         // ============================================================
// //         // TEST 7: Overflow case (-2^31 / -1)
// //         // Expected: Q=0x80000000, R=0
// //         // ============================================================
// //         instruction_mem[31] = 32'h3C088000;
// //         instruction_mem[32] = 32'h2009FFFF;
// //         instruction_mem[33] = 32'h0109001A;
// //         instruction_mem[34] = 32'h0000E012;
// //         instruction_mem[35] = 32'h0000E810;

// //         // ============================================================
// //         // TEST 8: Back-to-back DIV (pipeline stress)
// //         // ============================================================
// //         instruction_mem[36] = 32'h20080014; // 20
// //         instruction_mem[37] = 32'h20090004; // 4
// //         instruction_mem[38] = 32'h0109001A; // div

// //         instruction_mem[39] = 32'h20080015; // 21
// //         instruction_mem[40] = 32'h20090005; // 5
// //         instruction_mem[41] = 32'h0109001A; // div again immediately

// //         instruction_mem[42] = 32'h0000F012; // mflo (should be 4)
// //         instruction_mem[43] = 32'h0000F810; // mfhi (should be 1)

// //         // ============================================================
// //         // TEST 9: Divide by 1
// //         // ============================================================
// //         instruction_mem[44] = 32'h20080037; // 55
// //         instruction_mem[45] = 32'h20090001;
// //         instruction_mem[46] = 32'h0109001A;
// //         instruction_mem[47] = 32'h00008012;
// //         instruction_mem[48] = 32'h00008810;

// //         // ============================================================
// //         // TEST 10: Divide by itself
// //         // Expected: Q=1, R=0
// //         // ============================================================
// //         instruction_mem[49] = 32'h2008002A; // 42
// //         instruction_mem[50] = 32'h0108001A; // div $t0, $t0
// //         instruction_mem[51] = 32'h00009012;
// //         instruction_mem[52] = 32'h00009810;

// //         // ============================================================
// //         // TEST 11: Longest Possible Unsigned Division (Max / 1)
// //         // Dividend: 0xFFFFFFFF (4,294,967,295)
// //         // Divisor:  0x00000001
// //         // Expected: Q=0xFFFFFFFF, R=0
// //         // ============================================================
// //         instruction_mem[53] = 32'h3C08FFFF; // lui  $t0, 0xFFFF
// //         instruction_mem[54] = 32'h3508FFFF; // ori  $t0, $t0, 0xFFFF (t0 = 0xFFFFFFFF)
// //         instruction_mem[55] = 32'h20090001; // addi $t1, $zero, 1      (t1 = 1)
// //         instruction_mem[56] = 32'h0109001B; // divu $t0, $t1           (Unsigned DIV)
// //         instruction_mem[57] = 32'h0000A012; // mflo $s4                (Quotient)
// //         instruction_mem[58] = 32'h0000A810; // mfhi $s5                (Remainder)
        
// //         // Update HALT LOOP to point to the new end (Instruction 60)
// //         instruction_mem[59] = 32'h0800003C; // j 60 (Infinite loop)

// //     end

// //     always @(*) begin
// //         instruction = instruction_mem[address[9:2]];
// //     end

// // endmodule

// // /*module instruction_memory (
// //     input  wire [31:0] address,
// //     output reg  [31:0] instruction
// // );
// //     reg [31:0] instruction_mem [0:255]; 
// //     integer i;

// //     initial begin
// //         for (i = 0; i < 256; i = i + 1)
// //             instruction_mem[i] = 32'h00000000;
    
// //         // Case 1: The MIPS "Ghost" Overflow (-2147483648 / -1)
// //         // Expected: Q -> $s0 (Reg 16), R -> $s1 (Reg 17)
// //         instruction_mem[0] = 32'h3C088000; // lui  $t0, 0x8000      ($t0 = 0x80000000)
// //         instruction_mem[1] = 32'h2009FFFF; // addi $t1, $zero, -1   ($t1 = 0xFFFFFFFF)
// //         instruction_mem[2] = 32'h0109001A; // div  $t0, $t1         (Internal Lo/Hi update)
// //         instruction_mem[3] = 32'h00008012; // mflo $s0              (rd=16, result: 0x80000000)
// //         instruction_mem[4] = 32'h00008810; // mfhi $s1              (rd=17, result: 0)
    
// //         // Case 2: Max Positive / 3 (0x7FFFFFFF / 3)
// //         // Expected: Q -> $s2 (Reg 18), R -> $s3 (Reg 19)
// //         instruction_mem[5] = 32'h3C087FFF; // lui  $t0, 0x7FFF
// //         instruction_mem[6] = 32'h3508FFFF; // ori  $t0, $t0, 0xFFFF ($t0 = 0x7FFFFFFF)
// //         instruction_mem[7] = 32'h20090003; // addi $t1, $zero, 3
// //         instruction_mem[8] = 32'h0109001A; // div  $t0, $t1
// //         instruction_mem[9] = 32'h00009012; // mflo $s2              (rd=18, result: 715827882)
// //         instruction_mem[10] = 32'h00009810; // mfhi $s3              (rd=19, result: 1)
    
// //         // Case 3: Negative Remainder (-7 / 3)
// //         // Expected: Q -> $s4 (Reg 20), R -> $s5 (Reg 21)
// //         instruction_mem[11] = 32'h2008FFF9; // addi $t0, $zero, -7
// //         instruction_mem[12] = 32'h20090003; // addi $t1, $zero, 3
// //         instruction_mem[13] = 32'h0109001A; // div  $t0, $t1
// //         instruction_mem[14] = 32'h0000A012; // mflo $s4              (rd=20, result: -2)
// //         instruction_mem[15] = 32'h0000A810; // mfhi $s5              (rd=21, result: -1)
    
// //         // Case 4: LZC and Odd alignment check (13 / 2)
// //         // Expected: Q -> $s6 (Reg 22), R -> $s7 (Reg 23)
// //         instruction_mem[16] = 32'h2008000D; // addi $t0, $zero, 13
// //         instruction_mem[17] = 32'h20090002; // addi $t1, $zero, 2
// //         instruction_mem[18] = 32'h0109001A; // div  $t0, $t1
// //         instruction_mem[19] = 32'h0000B012; // mflo $s6              (rd=22, result: 6)
// //         instruction_mem[20] = 32'h0000B810; // mfhi $s7              (rd=23, result: 1)
    
// //         instruction_mem[21] = 32'h08000015; // j 21 (Self-loop/Halt at index 21)
// //     end

// //     always @(*) begin
// //         // Corrected address mapping (MIPS uses byte addresses, so shift by 2)
// //         instruction = instruction_mem[address[9:2]];
// //     end
// // endmodule*/
    // module instruction_memory (
    // input  wire [31:0] address,
    // output reg  [31:0] instruction
    // );
    // reg [31:0] instruction_mem [0:255]; 
    // integer i;

    // initial begin
    //     for (i = 0; i < 256; i = i + 1)
    //         instruction_mem[i] = 32'h00000000;
    //     // Test ? : Matrix Division 
            
    //     /*t0 - t3 = Matrix B values (reg 8 - reg 11)
    //     t4 - t7 = Matrix A values (reg 12 - reg 15)
            
    //     s0 = determinant (reg 16)
    //     s1 - s2 = used to store temp values (reg 17 - reg 18)
    //     s3 - s6 = Final Matrix values (reg 19 - reg 22) 
            
    //     a0 = used to store the values of reg 12 and reg 14 for calculation (reg 4)
    //     a1 = used to store the values of reg 13 and reg 15 for calculation (reg 5)
    //     v0 = used to store the result of the matrix calculation function (reg 2)*/
            
            
            
    //     // ===== Setting up the value of matrix A and matrix B =======
            
    //     // Matrix B (4,2,1,3)
            
    //     /*(4,2
    //         1,3)*/
            
    //     instruction_mem[0] = 32'b001000_01000_01000_0000_0000_0000_0100; // addi $t0, $t0, 4
    //     instruction_mem[1] = 32'b001000_01001_01001_0000_0000_0000_0010; // addi $t1, $t1, 2
    //     instruction_mem[2] = 32'b001000_01010_01010_0000_0000_0000_0001; // addi $t2, $t2, 1
    //     instruction_mem[3] = 32'b001000_01011_01011_0000_0000_0000_0011; // addi $t3, $t3, 3
            
    //     // Matrix A (20,40,10,30)
    //     instruction_mem[4] = 32'b001000_01100_01100_0000_0000_0001_0100; // addi $t4, $t4, 20
    //     instruction_mem[5] = 32'b001000_01101_01101_0000_0000_0010_1000; // addi $t5, $t5, 40
    //     instruction_mem[6] = 32'b001000_01110_01110_0000_0000_0000_1010; // addi $t6, $t6, 10
    //     instruction_mem[7] = 32'b001000_01111_01111_0000_0000_0001_1110; // addi $t7, $t7, 30
            
    //     // ==== Determinant ($s0) =====
    //     // det = (t0xt3) - (t1xt2) = (4x3) - (2x1) 
            
    //     // $t0(4) x $t3 (3)
    //     instruction_mem[8] = 32'b000000_01000_01011_00000_00000_011001; // multu $t0, $t3
    //     instruction_mem[9] = 32'b000000_00000_00000_10001_00000_010010; // mflo $s1
    //     // $t1(2) x $t2 (1)
    //     instruction_mem[10] = 32'b000000_01001_01010_00000_00000_011001; // multu $t1, $t2
    //     instruction_mem[11] = 32'b000000_00000_00000_10010_00000_010010; // mflo $s2
            
    //     // subtract $s1 and $s2, then store in $s0
    //     instruction_mem[12] = 32'b000000_10001_10010_10000_00000_100010; // sub $s0, $s1, $s2
            
    //     // ======= Negation and Swap (3,-2,-1,4) =========
    //     instruction_mem[13] = 32'b001000_01000_11000_0000_0000_0000_0000; // addi $t8, $t0, 0
    //     instruction_mem[14] = 32'b001000_01011_01000_0000_0000_0000_0000; // addi $t0, $t3, 0
    //     instruction_mem[15] = 32'b000000_00000_01001_01001_00000_100010; // sub $t1, $zero, $t1
    //     instruction_mem[16] = 32'b000000_00000_01010_01010_00000_100010; // sub $t2, $zero, $t2
    //     instruction_mem[17] = 32'b001000_11000_01011_0000_0000_0000_0000; // addi $t3, $t0, 0
            
            
    //     /*(3,-2
    //         -1,4)*/
            
            
    //     // Multiply Matrix A with Inverse Matrix B then divide with determinant
            
    //     // Initialize values to be used in the matrix calculate helper function
    //     instruction_mem[18] = 32'b001000_01100_00100_0000_0000_0000_0000; // addi $a0, $t4, 0; 
    //     instruction_mem[19] = 32'b001000_01101_00101_0000_0000_0000_0000; // addi $a1, $t5, 0;
            
    //     // (20 x 3) + (40 x -1) / 10 ($s0) [A11] 
    //     instruction_mem[20] = 32'h0C000032; // jal mem[50] 
    //     instruction_mem[21] = 32'b001000_00010_10011_0000_0000_0000_0000; // addi $s3, $v0, 0;
            
    //     // (20 x -2) + (40 x 4) / 10 ($s0) [A12]
    //     instruction_mem[22] = 32'h0C000037; // jal mem[55]
    //     instruction_mem[23] = 32'b001000_00010_10100_0000_0000_0000_0000; // addi $s4, $v0, 0;
    //     instruction_mem[24] = 32'h00000000; // nop 
            
    //     // Initialize values to be used in the matrix calculate helper function
    //     instruction_mem[25] = 32'b001000_01110_00100_0000_0000_0000_0000; // addi $a0, $t6, 0; 
    //     instruction_mem[26] = 32'b001000_01111_00101_0000_0000_0000_0000; // addi $a1, $t7, 0;
            
    //     // (10 x 3) + (30 x -1) / 10 ($s0)  [A21]
    //     instruction_mem[27] = 32'h0C000032; // jal mem[50]                                    
    //     instruction_mem[28] = 32'b001000_00010_10101_0000_0000_0000_0000; // addi $s5, $v0, 0;
            
    //     // (10 x 3) + (30 x -1) / 10 ($s0) [A22]
    //     instruction_mem[29] = 32'h0C000037; // jal mem[55]                                    
    //     instruction_mem[30] = 32'b001000_00010_10110_0000_0000_0000_0000; // addi $s6, $v0, 0;
    //     instruction_mem[31] = 32'h00000000; // nop       
            
    //     instruction_mem[32] = 32'h08000020; // j mem[32] -- Halt                                     
            
            
    //     // ====== Matrix Compute Helper (first col of inverse matrix) ====== 
            
    //     instruction_mem[50] = 32'b000000_01000_00100_00000_00000_011000; // mult $a0, $t0
    //     instruction_mem[51] = 32'b000000_00000_00000_10001_00000_010010; // mflo $s1
                    
    //     instruction_mem[52] = 32'b000000_01010_00101_00000_00000_011000; // mult $a1, $t2
    //     instruction_mem[53] = 32'b000000_00000_00000_10010_00000_010010; // mflo $s2
            
    //     instruction_mem[54] = 32'h0800003B; // j mem[59]
            
    //     // ====== Matrix Compute Helper (second col of inverse matrix) ====== 
    //     instruction_mem[55] = 32'b000000_01001_00100_00000_00000_011000; // mult $a0, $t1
    //     instruction_mem[56] = 32'b000000_00000_00000_10001_00000_010010; // mflo $s1
            
    //     instruction_mem[57] = 32'b000000_01011_00101_00000_00000_011000; // mult $a1, $t3
    //     instruction_mem[58] = 32'b000000_00000_00000_10010_00000_010010; // mflo $s2
            
    //     // Adds the value from both multiplication values then divides by the determinant
    //     instruction_mem[59] = 32'b000000_10001_10010_11000_00000_100000; // add $t8, $s1, $s2
    //     instruction_mem[60] = 32'b000000_11000_10000_00000_00000_011010; // div $t8, $s0
    //     instruction_mem[61] = 32'b000000_00000_00000_00010_00000_010010; // mflo $v0
            
    //     instruction_mem[62] = 32'b000000_11111_00000_00000_00000_001000; // jr $ra 
            
            
    //     /*Final Output:
    //         s3 : 2
    //         s4: 12
    //         s5: 0
    //         s6: 10  */      
            
    // end

    // always @(*) begin
    //     instruction = instruction_mem[address[9:2]];
    // end
    // endmodule