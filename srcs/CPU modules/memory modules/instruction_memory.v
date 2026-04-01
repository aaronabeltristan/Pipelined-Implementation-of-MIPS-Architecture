module instruction_memory (
    input  wire [31:0] address,
    output reg  [31:0] instruction
);
    reg [31:0] instruction_mem [0:255]; 
    integer i;

    initial begin
        for (i = 0; i < 256; i = i + 1)
            instruction_mem[i] = 32'h00000000;

        // --- TEST 1: Unsigned Div (0x0000FFFF / 2) ---
        // Byte Addresses: 0, 4, 8, 12, 16
        instruction_mem[0]  = 32'h3C080000; // [0]  lui  $t0, 0x0000
        instruction_mem[1]  = 32'h3508FFFF; // [4]  ori  $t0, $t0, 0xFFFF
        instruction_mem[2]  = 32'h20090002; // [8]  addi $t1, $zero, 2
        instruction_mem[3]  = 32'h0C00001C; // [12] jal  addr 112 (28*4)
        instruction_mem[4]  = 32'h00000000; // [16] nop

        // --- TEST 2: Signed Div (-20 / 7) ---
        // Byte Addresses: 20, 24, 28, 32
        instruction_mem[5]  = 32'h2008FFEC; // [20] addi $t0, $zero, -20
        instruction_mem[6]  = 32'h20090007; // [24] addi $t1, $zero, 7
        instruction_mem[7]  = 32'h0C000020; // [28] jal  addr 128 (32*4)
        instruction_mem[8]  = 32'h00000000; // [32] nop

        // --- TEST 3: Unsigned Mult (0xFFFFFFFF * 0xFFFFFFFF) ---
        // Byte Addresses: 36, 40, 44, 48, 52, 56
        instruction_mem[9]  = 32'h3C08FFFF; // [36] lui  $t0, 0xFFFF
        instruction_mem[10] = 32'h3508FFFF; // [40] ori  $t0, $t0, 0xFFFF
        instruction_mem[11] = 32'h3C09FFFF; // [44] lui  $t1, 0xFFFF
        instruction_mem[12] = 32'h3529FFFF; // [48] ori  $t1, $t1, 0xFFFF
        instruction_mem[13] = 32'h0C000024; // [52] jal  addr 144 (36*4)
        instruction_mem[14] = 32'h00000000; // [56] nop

        // --- TEST 4: Signed Mult (3 * -2) ---
        // Byte Addresses: 60, 64, 68, 72
        instruction_mem[15] = 32'h20080003; // [60] addi $t0, $zero, 3
        instruction_mem[16] = 32'h2009FFFE; // [64] addi $t1, $zero, -2
        instruction_mem[17] = 32'h0C000028; // [68] jal  addr 160 (40*4)
        instruction_mem[18] = 32'h00000000; // [72] nop

        // --- TEST 5: Div by Zero (10 / 0) ---
        // Byte Addresses: 76, 80, 84, 88
        instruction_mem[19] = 32'h2008000A; // [76] addi $t0, $zero, 10
        instruction_mem[20] = 32'h20090000; // [80] addi $t1, $zero, 0
        instruction_mem[21] = 32'h0C00001C; // [84] jal  addr 112 (28*4)
        instruction_mem[22] = 32'h00000000; // [88] nop

        // --- Halt ---
        instruction_mem[27] = 32'h0800001B; // [108] j addr 108 (27*4)

        // --- FUNCTIONS (Target Addresses) ---

        // addr 112: DIVU Path
        instruction_mem[28] = 32'h0109001B; // divu $t0, $t1
        instruction_mem[29] = 32'h00005812; // mflo $t3
        instruction_mem[30] = 32'h00006810; // mfhi $t5
        instruction_mem[31] = 32'h03E00008; // jr   $ra

        // addr 128: DIV Path
        instruction_mem[32] = 32'h0109001A; // div  $t0, $t1
        instruction_mem[33] = 32'h00005812; // mflo $t3
        instruction_mem[34] = 32'h00006810; // mfhi $t5
        instruction_mem[35] = 32'h03E00008; // jr   $ra

        // addr 144: MULTU Path
        instruction_mem[36] = 32'h01090019; // multu $t0, $t1
        instruction_mem[37] = 32'h00005812; // mflo $t3
        instruction_mem[38] = 32'h00006810; // mfhi $t5
        instruction_mem[39] = 32'h03E00008; // jr   $ra

        // addr 160: MULT Path
        instruction_mem[40] = 32'h01090018; // mult $t0, $t1
        instruction_mem[41] = 32'h00005812; // mflo $t3
        instruction_mem[42] = 32'h00006810; // mfhi $t5
        instruction_mem[43] = 32'h03E00008; // jr   $ra
    end

    // Your address[9:2] logic correctly converts byte-address to word-index
    always @(*) begin
        instruction = instruction_mem[address[9:2]];
    end
endmodule