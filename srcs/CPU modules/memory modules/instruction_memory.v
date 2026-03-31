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
        // Clear memory
        for (i = 0; i < 256; i = i + 1) instruction_mem[i] = 32'h00000000;
    
        // --- LOAD HIGH NUMBERS ---
        // $s0 = 0x7FFFFFFF (Large positive signed)
        instruction_mem[0] = 32'h3C107FFF; // lui  $s0, 0x7FFF
        instruction_mem[1] = 32'h3610FFFF; // ori  $s0, $s0, 0xFFFF
        
        // $s1 = 0x0000000A (Multiplier = 10)
        instruction_mem[2] = 32'h2011000A; // addi $s1, $zero, 10
    
        // --- THE "HIGH" MULTIPLICATION ---
        // 0x7FFFFFFF * 10 = 0x4_FFFF_FFF6
        // HI should become 0x00000004
        // LO should become 0xFFFFFFF6
        instruction_mem[3] = 32'h0211001A; // div $s0, $s1 
        
        // --- MOVE AND TEST ---
        // These will test your D-stage forwarding of the large values
        instruction_mem[4] = 32'h00004012; // mflo $t0 (Expect 0xFFFFFFF6)
        instruction_mem[5] = 32'h00004810; // mfhi $t1 (Expect 0x00000004)

        // --- SECOND MULT (Small) ---
        // This ensures the pipeline clears the high values correctly
        instruction_mem[6] = 32'h20120002; // addi $s2, $zero, 2
        instruction_mem[7] = 32'h02520018; // mult $s2, $s2 (2*2 = 4)
        instruction_mem[8] = 32'h00005012; // mflo $t2 (Expect 4)
        instruction_mem[9] = 32'h00005810; // mfhi $t3 (Expect 0)
    end

    // Word-aligned read: byte address -> word index via bits [9:2]
    always @(*) begin
        instruction = instruction_mem[address[9:2]];
    end

endmodule