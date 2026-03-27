module instruction_memory (
    input wire [31:0] address,
    output reg [31:0] instruction
);
    reg [31:0] instruction_mem [0:255]; // 256 instructions (1KB)
    integer i;

    initial begin
        // 1. Initialize all memory locations to 0 (NOPs)
        for (i = 0; i < 256; i = i + 1) begin
            instruction_mem[i] = 32'h00000000;
        end

        instruction_mem[0] = 32'h20160100; // addi $s6, $zero, 256
        instruction_mem[1] = 32'h20100005; // addi $s0, $zero, 5
        instruction_mem[2] = 32'hAED00000; // sw $s0, 0($s6)
        instruction_mem[3] = 32'h20100003; // addi $s0, $zero, 3
        instruction_mem[4] = 32'hAED00004; // sw $s0, 4($s6)
        instruction_mem[5] = 32'h20100002; // addi $s0, $zero, 2
        instruction_mem[6] = 32'hAED00008; // sw $s0, 8($s6)
        instruction_mem[7] = 32'h20100009; // addi $s0, $zero, 9
        instruction_mem[8] = 32'hAED0000C; // sw $s0, 12($s6)
        instruction_mem[9] = 32'h20100005; // addi $s0, $zero, 5
        instruction_mem[10] = 32'hAED00010; // sw $s0, 16($s6)
        instruction_mem[11] = 32'h2010000F; // addi $s0, $zero, F
        instruction_mem[12] = 32'hAED00014; // sw $s0, 20($s6)
        instruction_mem[13] = 32'h20100008; // addi $s0, $zero, 8
        instruction_mem[14] = 32'hAED00018; // sw $s0, 24($s6)
        instruction_mem[15] = 32'h20100004; // addi $s0, $zero, 4
        instruction_mem[16] = 32'hAED0001C; // sw $s0, 28($s6)
        instruction_mem[17] = 32'h20100006; // addi $s0, $zero, 6
        instruction_mem[18] = 32'hAED00020; // sw $s0, 32($s6)
        instruction_mem[19] = 32'h20100001; // addi $s0, $zero, 1
        instruction_mem[20] = 32'hAED00024; // sw $s0, 36($s6)
        instruction_mem[21] = 32'h200D000A; // addi $t5, $zero, 10 (pass counter n)
        instruction_mem[22] = 32'h20080000; // addi $t0, $zero, 0 (i=0)
        instruction_mem[23] = 32'h21AEFFFF; // addi $t6, $t5, -1 (n-1)
        instruction_mem[24] = 32'h010E482A; // slt  $t1, $t0, $t6
        instruction_mem[25] = 32'h1120000B; // beq  $t1, $zero, exit_inner (+11)
        instruction_mem[26] = 32'h00085080; // sll  $t2, $t0, 2
        instruction_mem[27] = 32'h02CA5820; // add  $t3, $s6, $t2
        instruction_mem[28] = 32'h8D6F0000; // lw   $t7, 0($t3)
        instruction_mem[29] = 32'h216C0004; // addi $t4, $t3, 4
        instruction_mem[30] = 32'h8D980000; // lw   $t8, 0($t4)
        instruction_mem[31] = 32'h030FC82A; // slt  $t9, $t8, $t7
        instruction_mem[32] = 32'h13200002; // beq  $t9, $zero, +2
        instruction_mem[33] = 32'hAD780000; // sw   $t8, 0($t3)
        instruction_mem[34] = 32'hAD8F0000; // sw   $t7, 0($t4)
        instruction_mem[35] = 32'h21080001; // addi $t0, $t0, 1
        instruction_mem[36] = 32'h1000FFF3; // beq $zero, $zero, inner_loop (-13)
        instruction_mem[37] = 32'h21ADFFFF; // addi $t5, $t5, -1
        instruction_mem[38] = 32'h15A0FFEF; // bne $t5, $zero, outer_loop (-17)
        instruction_mem[39] = 32'h8EC80000; // lw   $t0 0($s6)
        instruction_mem[40] = 32'hAC0803FC; // sw   $t0 3FC($zero)
        instruction_mem[41] = 32'h8EC80004; // lw   $t0 4($s6)
        instruction_mem[42] = 32'hAC0803FC; // sw   $t0 3FC($zero)
        instruction_mem[43] = 32'h8EC80008; // lw   $t0 8($s6)
        instruction_mem[44] = 32'hAC0803FC; // sw   $t0 3FC($zero)
        instruction_mem[45] = 32'h8EC8000C; // lw   $t0 12($s6)
        instruction_mem[46] = 32'hAC0803FC; // sw   $t0 3FC($zero)
        instruction_mem[47] = 32'h8EC80010; // lw   $t0 16($s6)
        instruction_mem[48] = 32'hAC0803FC; // sw   $t0 3FC($zero)
        instruction_mem[49] = 32'h8EC80014; // lw   $t0 20($s6)
        instruction_mem[50] = 32'hAC0803FC; // sw   $t0 3FC($zero)
        instruction_mem[51] = 32'h8EC80018; // lw   $t0 24($s6)
        instruction_mem[52] = 32'hAC0803FC; // sw   $t0 3FC($zero)
        instruction_mem[53] = 32'h8EC8001C; // lw   $t0 28($s6)
        instruction_mem[54] = 32'hAC0803FC; // sw   $t0 3FC($zero)
        instruction_mem[55] = 32'h8EC80020; // lw   $t0 32($s6)
        instruction_mem[56] = 32'hAC0803FC; // sw   $t0 3FC($zero)
        instruction_mem[57] = 32'h8EC80024; // lw   $t0 36($s6)
        instruction_mem[58] = 32'hAC0803FC; // sw   $t0 3FC($zero)
    end

    // Word-aligned access: MIPS uses byte addresses, so we divide by 4 
    // by using bits [9:2] to index our 32-bit word array.
    always @(*) begin
        instruction = instruction_mem[address[9:2]]; 
    end

endmodule