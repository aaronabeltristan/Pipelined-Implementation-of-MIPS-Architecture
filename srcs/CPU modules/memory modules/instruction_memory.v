/*
    SELECTION SORT — Instruction Memory
    =====================================
    Algorithm:
        for i = 0 to n-1:
            min_idx = i
            for j = i+1 to n:
                if arr[j] < arr[min_idx]: min_idx = j
            swap arr[i] and arr[min_idx]

    Register Map:
        $s6 ($22) — base address (256 / 0x100)
        $s0 ($16) — scratch for array initialization
        $t0 ($8)  — outer loop index i
        $t1 ($9)  — inner loop index j
        $t2 ($10) — min_idx
        $t3 ($11) — byte address of arr[j]  / arr[i]
        $t4 ($12) — byte address of arr[min_idx]
        $t5 ($13) — n (pass count)
        $t6 ($14) — n-1 (loop bound)
        $t7 ($15) — arr[j]  / arr[i]   (load temp)
        $t8 ($24) — arr[min_idx]        (load temp)
        $t9 ($25) — comparison result

    Instruction Layout:
        [0  – 20] : Array initialization  (10 elements at 0x100)
        [21 – 22] : Algorithm setup       (n=10, i=0)
        [23 – 25] : outer_loop check      (i < n-1 ?)
        [26 – 27] : min_idx = i, j = i+1
        [28 – 29] : inner_loop check      (j < n ?)
        [30 – 40] : inner_loop body       (find minimum)
        [41 – 50] : do_swap + i++         (swap and back to outer)
        [51 – 71] : exit + output         (write sorted values to 0x3FC)

    Branch Offsets (all in instruction words, from PC+4):
        [25] beq $t1,$zero -> exit      : +25  (51 - 26  = 25)
        [29] beq $t3,$zero -> do_swap   : +11  (41 - 30  = 11)
        [37] beq $t9,$zero -> skip      : +1   (39 - 38  =  1)
        [40] beq $z, $z   -> inner_loop : -13  (28 - 41  = -13)
        [50] beq $z, $z   -> outer_loop : -28  (23 - 51  = -28)
*/

module instruction_memory (
    input  wire [31:0] address,
    output reg  [31:0] instruction
);
    reg [31:0] instruction_mem [0:255]; // 256 words (1 KB)
    integer i;

    initial begin
        for (i = 0; i < 256; i = i + 1)
            instruction_mem[i] = 32'h00000000; // NOP
        instruction_mem[0] = 32'h2010_0005;
        instruction_mem[1] = 32'h2011_000A;
        instruction_mem[2] = 32'h3612_0035; // ori  $s2, $s0, 0x35
        instruction_mem[3] = 32'h0211_9825;

        /*
        // ── Array Initialization ─────────────────────────────────────────
        // Values: {5, 3, 2, 9, 5, 15, 8, 4, 6, 1}
        instruction_mem[0]  = 32'h20160100; // addi $s6, $zero, 256  (base = 0x100)
        instruction_mem[1]  = 32'h20100005; // addi $s0, $zero, 5
        instruction_mem[2]  = 32'hAED00000; // sw   $s0, 0($s6)
        instruction_mem[3]  = 32'h20100003; // addi $s0, $zero, 3
        instruction_mem[4]  = 32'hAED00004; // sw   $s0, 4($s6)
        instruction_mem[5]  = 32'h20100002; // addi $s0, $zero, 2
        instruction_mem[6]  = 32'hAED00008; // sw   $s0, 8($s6)
        instruction_mem[7]  = 32'h20100009; // addi $s0, $zero, 9
        instruction_mem[8]  = 32'hAED0000C; // sw   $s0, 12($s6)
        instruction_mem[9]  = 32'h20100005; // addi $s0, $zero, 5
        instruction_mem[10] = 32'hAED00010; // sw   $s0, 16($s6)
        instruction_mem[11] = 32'h2010000F; // addi $s0, $zero, 15
        instruction_mem[12] = 32'hAED00014; // sw   $s0, 20($s6)
        instruction_mem[13] = 32'h20100008; // addi $s0, $zero, 8
        instruction_mem[14] = 32'hAED00018; // sw   $s0, 24($s6)
        instruction_mem[15] = 32'h20100004; // addi $s0, $zero, 4
        instruction_mem[16] = 32'hAED0001C; // sw   $s0, 28($s6)
        instruction_mem[17] = 32'h20100006; // addi $s0, $zero, 6
        instruction_mem[18] = 32'hAED00020; // sw   $s0, 32($s6)
        instruction_mem[19] = 32'h20100001; // addi $s0, $zero, 1
        instruction_mem[20] = 32'hAED00024; // sw   $s0, 36($s6)

        // ── Algorithm Setup ──────────────────────────────────────────────
        instruction_mem[21] = 32'h200D000A; // addi $t5, $zero, 10   (n = 10)
        instruction_mem[22] = 32'h20080000; // addi $t0, $zero, 0    (i = 0)

        // ── Outer Loop (23) ──────────────────────────────────────────────
        instruction_mem[23] = 32'h21AEFFFF; // addi $t6, $t5, -1     (t6 = n-1)
        instruction_mem[24] = 32'h010E482A; // slt  $t1, $t0, $t6    (t1 = i < n-1)
        instruction_mem[25] = 32'h11200019; // beq  $t1, $zero, +25  -> exit [51]

        // ── Set min_idx = i, j = i+1 (26–27) ────────────────────────────
        instruction_mem[26] = 32'h01005020; // add  $t2, $t0, $zero  (min_idx = i)
        instruction_mem[27] = 32'h21090001; // addi $t1, $t0, 1      (j = i+1)

        // ── Inner Loop (28) ──────────────────────────────────────────────
        instruction_mem[28] = 32'h012D582A; // slt  $t3, $t1, $t5    (t3 = j < n)
        instruction_mem[29] = 32'h1160000B; // beq  $t3, $zero, +11  -> do_swap [41]

        // load arr[j]
        instruction_mem[30] = 32'h00095880; // sll  $t3, $t1, 2      (t3 = j*4)
        instruction_mem[31] = 32'h02CB5820; // add  $t3, $s6, $t3    (t3 = base+j*4)
        instruction_mem[32] = 32'h8D6F0000; // lw   $t7, 0($t3)      (t7 = arr[j])

        // load arr[min_idx]
        instruction_mem[33] = 32'h000A6080; // sll  $t4, $t2, 2      (t4 = min_idx*4)
        instruction_mem[34] = 32'h02CC6020; // add  $t4, $s6, $t4    (t4 = base+min_idx*4)
        instruction_mem[35] = 32'h8D980000; // lw   $t8, 0($t4)      (t8 = arr[min_idx])

        // compare arr[j] < arr[min_idx]
        instruction_mem[36] = 32'h01F8C82A; // slt  $t9, $t7, $t8
        instruction_mem[37] = 32'h13200001; // beq  $t9, $zero, +1   -> skip [39]

        // update min_idx = j
        instruction_mem[38] = 32'h01205020; // add  $t2, $t1, $zero  (min_idx = j)

        // skip_update (39)
        instruction_mem[39] = 32'h21290001; // addi $t1, $t1, 1      (j++)
        instruction_mem[40] = 32'h1000FFF3; // beq  $zero,$zero, -13 -> inner_loop [28]

        // ── Do Swap (41) ─────────────────────────────────────────────────
        // load arr[i]
        instruction_mem[41] = 32'h00085880; // sll  $t3, $t0, 2      (t3 = i*4)
        instruction_mem[42] = 32'h02CB5820; // add  $t3, $s6, $t3    (t3 = base+i*4)
        instruction_mem[43] = 32'h8D6F0000; // lw   $t7, 0($t3)      (t7 = arr[i])

        // load arr[min_idx]
        instruction_mem[44] = 32'h000A6080; // sll  $t4, $t2, 2      (t4 = min_idx*4)
        instruction_mem[45] = 32'h02CC6020; // add  $t4, $s6, $t4    (t4 = base+min_idx*4)
        instruction_mem[46] = 32'h8D980000; // lw   $t8, 0($t4)      (t8 = arr[min_idx])

        // perform swap
        instruction_mem[47] = 32'hAD780000; // sw   $t8, 0($t3)      (arr[i]       = arr[min_idx])
        instruction_mem[48] = 32'hAD8F0000; // sw   $t7, 0($t4)      (arr[min_idx] = arr[i])

        instruction_mem[49] = 32'h21080001; // addi $t0, $t0, 1      (i++)
        instruction_mem[50] = 32'h1000FFE4; // beq  $zero,$zero, -28 -> outer_loop [23]

        // ── Exit + Output (51–71) ─────────────────────────────────────────
        // Write sorted values sequentially to 0x3FC (simulated output port)
        instruction_mem[51] = 32'h8EC80000; // lw   $t0, 0($s6)
        instruction_mem[52] = 32'hAC0803FC; // sw   $t0, 0x3FC($zero)
        instruction_mem[53] = 32'h8EC80004; // lw   $t0, 4($s6)
        instruction_mem[54] = 32'hAC0803FC; // sw   $t0, 0x3FC($zero)
        instruction_mem[55] = 32'h8EC80008; // lw   $t0, 8($s6)
        instruction_mem[56] = 32'hAC0803FC; // sw   $t0, 0x3FC($zero)
        instruction_mem[57] = 32'h8EC8000C; // lw   $t0, 12($s6)
        instruction_mem[58] = 32'hAC0803FC; // sw   $t0, 0x3FC($zero)
        instruction_mem[59] = 32'h8EC80010; // lw   $t0, 16($s6)
        instruction_mem[60] = 32'hAC0803FC; // sw   $t0, 0x3FC($zero)
        instruction_mem[61] = 32'h8EC80014; // lw   $t0, 20($s6)
        instruction_mem[62] = 32'hAC0803FC; // sw   $t0, 0x3FC($zero)
        instruction_mem[63] = 32'h8EC80018; // lw   $t0, 24($s6)
        instruction_mem[64] = 32'hAC0803FC; // sw   $t0, 0x3FC($zero)
        instruction_mem[65] = 32'h8EC8001C; // lw   $t0, 28($s6)
        instruction_mem[66] = 32'hAC0803FC; // sw   $t0, 0x3FC($zero)
        instruction_mem[67] = 32'h8EC80020; // lw   $t0, 32($s6)
        instruction_mem[68] = 32'hAC0803FC; // sw   $t0, 0x3FC($zero)
        instruction_mem[69] = 32'h8EC80024; // lw   $t0, 36($s6)
        instruction_mem[70] = 32'hAC0803FC; // sw   $t0, 0x3FC($zero)
        */
    end

    // Word-aligned read: byte address -> word index via bits [9:2]
    always @(*) begin
        instruction = instruction_mem[address[9:2]]; // BUG FIX: was instr_mem (typo)
    end

endmodule