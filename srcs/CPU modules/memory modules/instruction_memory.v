module instruction_memory (
    input  wire [31:0] address,
    output reg  [31:0] instruction
);
    reg [31:0] instruction_mem [0:255]; 
    integer i;

    initial begin
        for (i = 0; i < 256; i = i + 1)
            instruction_mem[i] = 32'h00000000;
        // Test ? : Matrix Division 
        /*
        t0 - t3 = Matrix B values (reg 8 - reg 11)
        t4 - t7 = Matrix A values (reg 12 - reg 15)
        
        s0 = determinant (reg 16)
        s1 - s2 = used to store temp values (reg 17 - reg 18)
        s3 - s6 = Final Matrix values (reg 19 - reg 22) 
        
        a0 = used to store the values of reg 12 and reg 14 for calculation (reg 4)
        a1 = used to store the values of reg 13 and reg 15 for calculation (reg 5)
        v0 = used to store the result of the matrix calculation function (reg 2)
        
        */
        
        // ===== Setting up the value of matrix A and matrix B =======
        
        // Matrix B (4,2,1,3)
        /*
        (4,2
         1,3)
        */
        instruction_mem[0] = 32'b001000_01000_01000_0000_0000_0000_0100; // addi $t0, $t0, 4
        instruction_mem[1] = 32'b001000_01001_01001_0000_0000_0000_0010; // addi $t1, $t1, 2
        instruction_mem[2] = 32'b001000_01010_01010_0000_0000_0000_0001; // addi $t2, $t2, 1
        instruction_mem[3] = 32'b001000_01011_01011_0000_0000_0000_0011; // addi $t3, $t3, 3
        
        // Matrix A (20,40,10,30)
        instruction_mem[4] = 32'b001000_01100_01100_0000_0000_0001_0100; // addi $t4, $t4, 20
        instruction_mem[5] = 32'b001000_01101_01101_0000_0000_0010_1000; // addi $t5, $t5, 40
        instruction_mem[6] = 32'b001000_01110_01110_0000_0000_0000_1010; // addi $t6, $t6, 10
        instruction_mem[7] = 32'b001000_01111_01111_0000_0000_0001_1110; // addi $t7, $t7, 30
        
        // ==== Determinant ($s0) =====
        // det = (t0xt3) - (t1xt2) = (4x3) - (2x1) 
        
        // $t0(4) x $t3 (3)
        instruction_mem[8] = 32'b000000_01000_01011_00000_00000_011001; // multu $t0, $t3
        instruction_mem[9] = 32'b000000_00000_00000_10001_00000_010010; // mflo $s1
        // $t1(2) x $t2 (1)
        instruction_mem[10] = 32'b000000_01001_01010_00000_00000_011001; // multu $t1, $t2
        instruction_mem[11] = 32'b000000_00000_00000_10010_00000_010010; // mflo $s2
        
        // subtract $s1 and $s2, then store in $s0
        instruction_mem[12] = 32'b000000_10001_10010_10000_00000_100010; // sub $s0, $s1, $s2
        
        // ======= Negation and Swap (3,-2,-1,4) =========
        instruction_mem[13] = 32'b001000_01000_11000_0000_0000_0000_0000; // addi $t8, $t0, 0
        instruction_mem[14] = 32'b001000_01011_01000_0000_0000_0000_0000; // addi $t0, $t3, 0
        instruction_mem[15] = 32'b000000_00000_01001_01001_00000_100010; // sub $t1, $zero, $t1
        instruction_mem[16] = 32'b000000_00000_01010_01010_00000_100010; // sub $t2, $zero, $t2
        instruction_mem[17] = 32'b001000_11000_01011_0000_0000_0000_0000; // addi $t3, $t0, 0
        
        /*
        (3,-2
         -1,4)
        */
        
        // Multiply Matrix A with Inverse Matrix B then divide with determinant
        
        // Initialize values to be used in the matrix calculate helper function
        instruction_mem[18] = 32'b001000_01100_00100_0000_0000_0000_0000; // addi $a0, $t4, 0; 
        instruction_mem[19] = 32'b001000_01101_00101_0000_0000_0000_0000; // addi $a1, $t5, 0;
        
        // (20 x 3) + (40 x -1) / 10 ($s0) [A11] 
        instruction_mem[20] = 32'h0C000032; // jal mem[50] 
        instruction_mem[21] = 32'b001000_00010_10011_0000_0000_0000_0000; // addi $s3, $v0, 0;
        
        // (20 x -2) + (40 x 4) / 10 ($s0) [A12]
        instruction_mem[22] = 32'h0C000037; // jal mem[55]
        instruction_mem[23] = 32'b001000_00010_10100_0000_0000_0000_0000; // addi $s4, $v0, 0;
        instruction_mem[24] = 32'h00000000; // nop 
        
        // Initialize values to be used in the matrix calculate helper function
        instruction_mem[25] = 32'b001000_01110_00100_0000_0000_0000_0000; // addi $a0, $t6, 0; 
        instruction_mem[26] = 32'b001000_01111_00101_0000_0000_0000_0000; // addi $a1, $t7, 0;
        
        // (10 x 3) + (30 x -1) / 10 ($s0)  [A21]
        instruction_mem[27] = 32'h0C000032; // jal mem[50]                                    
        instruction_mem[28] = 32'b001000_00010_10101_0000_0000_0000_0000; // addi $s5, $v0, 0;
        
        // (10 x 3) + (30 x -1) / 10 ($s0) [A22]
        instruction_mem[29] = 32'h0C000037; // jal mem[55]                                    
        instruction_mem[30] = 32'b001000_00010_10110_0000_0000_0000_0000; // addi $s6, $v0, 0;
        instruction_mem[31] = 32'h00000000; // nop       
        
        instruction_mem[32] = 32'h08000020; // j mem[32] -- Halt                                     
        
        
        // ====== Matrix Compute Helper (first col of inverse matrix) ====== 
        
        instruction_mem[50] = 32'b000000_01000_00100_00000_00000_011000; // mult $a0, $t0
        instruction_mem[51] = 32'b000000_00000_00000_10001_00000_010010; // mflo $s1
                  
        instruction_mem[52] = 32'b000000_01010_00101_00000_00000_011000; // mult $a1, $t2
        instruction_mem[53] = 32'b000000_00000_00000_10010_00000_010010; // mflo $s2
        
        instruction_mem[54] = 32'h0800003B; // j mem[59]
        
        // ====== Matrix Compute Helper (second col of inverse matrix) ====== 
        instruction_mem[55] = 32'b000000_01001_00100_00000_00000_011000; // mult $a0, $t1
        instruction_mem[56] = 32'b000000_00000_00000_10001_00000_010010; // mflo $s1
        
        instruction_mem[57] = 32'b000000_01011_00101_00000_00000_011000; // mult $a1, $t3
        instruction_mem[58] = 32'b000000_00000_00000_10010_00000_010010; // mflo $s2
        
        // Adds the value from both multiplication values then divides by the determinant
        instruction_mem[59] = 32'b000000_10001_10010_11000_00000_100000; // add $t8, $s1, $s2
        instruction_mem[60] = 32'b000000_11000_10000_00000_00000_011010; // div $t8, $s0
        instruction_mem[61] = 32'b000000_00000_00000_00010_00000_010010; // mflo $v0
        
        instruction_mem[62] = 32'b000000_11111_00000_00000_00000_001000; // jr $ra 
        
        /*
        Final Output:
            s3 : 2
            s4: 12
            s5: 0
            s6: 10        
        */
    end

    always @(*) begin
        instruction = instruction_mem[address[9:2]];
    end
endmodule