// Dual Port RAM
// Shared Space but different ports
// Serves as the main memory
module DPRAM (
    // Clock generation
    input clk,
    
    // PORT A - Instruction
    input wire [31:0] addr_a, // address of Instruction
    output wire [31:0] dout_a, // instruction for address A

    // PORT B = Data 
    input wire [31:0] addr_b, // address of data
    input wire [31:0] din_b,
    input wire re_b, 
    input wire we_b,
    output reg [31:0] dout_b
);
    
    // 1024 words (4KB Memory) 
    reg [31:0] memory [0:1023];
    integer i;
    initial begin
        for (i = 0; i < 1024; i=i+1) memory[i] = 32'd0;
        // --- Setup Pointers and GPIO ---
        memory[0]  = 32'h34040100; // ori $a0, $zero, 0x100 (Source)
        memory[1]  = 32'h34050200; // ori $a1, $zero, 0x200 (Dest)
        memory[2]  = 32'h20060008; // addi $a2, $zero, 8   (Count)
        memory[3]  = 32'h34084000; // ori $t0, $zero, 0x4000 (GPIO Address)

        // --- Copy Loop ---
        memory[4]  = 32'h8C890000; // lw  $t1, 0($a0)      (Read from Source)
        memory[5]  = 32'hAC890000; // sw  $t1, 0($a1)      (Write to Dest)
        memory[6]  = 32'hAD090000; // sw  $t1, 0($t0)      Store to GPIO ($t0)
        memory[7]  = 32'h20840004; // addi $a0, $a0, 4     (Next Source)
        memory[8]  = 32'h20A50004; // addi $a1, $a1, 4     (Next Dest)
        memory[9]  = 32'h20C6FFFF; // addi $a2, $a2, -1    (Decrement Count)
        memory[10] = 32'h14C0FFF9; // bne  $a2, $zero, -7  (Loop back to memory[4])
        memory[11] = 32'h0800000B; // j    11 (Halt)

        // --- Source Data (at 0x100 / index 64) ---
        memory[64] = 32'h00000001; 
        memory[65] = 32'h00000002;
        memory[66] = 32'h00000004;
        memory[67] = 32'h00000008;
        memory[68] = 32'h00000010;
        memory[69] = 32'h00000020;
        memory[70] = 32'h00000040;
        memory[71] = 32'h00000080;
    end

    // initial begin
    //     // Functionality: Recursive Factorial ($a0 = 20)
        
    //     // --- Main Program ---
    //     memory[0]  = 32'h2004000C; // addi $a0, $zero, 12  (Set input n=6)
    //     memory[1]  = 32'h201d0190; // addi $sp, $zero, 400 (Initialize Stack Pointer, word address 100 )
    //     memory[2]  = 32'h0c000006; // jal  address 0x18    (Jump to function)
    //     memory[3]  = 32'hac020080; // sw   $v0, 128($zero) (Store result)
    //     memory[4]  = 32'hac030084; // sw   $v1, 132($zero) (Store result hi)
    //     memory[5]  = 32'h08000005; // j    5               (Halt/Loop)

    //     // --- Subroutine (Starts at index 6 / Address 0x18) ---
    //     memory[6]  = 32'h23bdfff8; // addi $sp, $sp, -8    (Grow stack)
    //     memory[7]  = 32'hafa40004; // sw   $a0, 4($sp)     (Save $a0)
    //     memory[8]  = 32'hafbf0000; // sw   $ra, 0($sp)     (Save $ra)
    //     memory[9]  = 32'h20080002; // addi $t0, $zero, 2   
    //     memory[10] = 32'h0088402a; // slt  $t0, $a0, $t0   (Base case check)
    //     memory[11] = 32'h11000003; // beq  $t0, $zero, 3   (If n >= 2, branch)
    //     memory[12] = 32'h20020001; // addi $v0, $zero, 1   (Return 1)
    //     memory[13] = 32'h23bd0008; // addi $sp, $sp, 8     (Pop stack)
    //     memory[14] = 32'h03e00008; // jr   $ra             (Return)
        
    //     // --- Recursive Step ---
    //     memory[15] = 32'h2084ffff; // addi $a0, $a0, -1    (n = n - 1)
    //     memory[16] = 32'h0c000006; // jal  6               (Recursive call)
    //     memory[17] = 32'h8fbf0000; // lw   $ra, 0($sp)     (Restore $ra)
    //     memory[18] = 32'h8fa40004; // lw   $a0, 4($sp)     (Restore $a0)
    //     memory[19] = 32'h23bd0008; // addi $sp, $sp, 8     (Pop stack)
    //     memory[20] = 32'h00440018; // mult $v0, $a0        (v0 = v0 * a0)
    //     memory[21] = 32'h00001810; // mfhi $v1             (Get Hi)
    //     memory[22] = 32'h00001012; // mflo $v0             (Get Lo)
    //     memory[23] = 32'h03e00008; // jr   $ra             (Final return)
    // end

    // =========================================================================
    // Port A: Instruction Fetch — Synchronous read
    // FIX #1: Was combinational (assign). Must be registered to match the
    //         1-cycle latency the instruction cache refill pipeline assumes.
    // =========================================================================
    reg [31:0] dout_a_reg;
    always @(posedge clk) begin
        dout_a_reg <= memory[addr_a[11:2]];
    end
    assign dout_a = dout_a_reg;

    // =========================================================================
    // Port B: Data Read / Write
    // FIX #2: Removed tri-state (Z) on internal register — undefined in fabric.
    // FIX #3: Write-first forwarding makes read-write collision behaviour
    //         explicit and tool-independent.
    // =========================================================================
    always @(posedge clk) begin
        if (we_b)
            memory[addr_b[11:2]] <= din_b;

        if (re_b) begin
            // Write-first: if writing and reading same address, forward new data
            if (we_b && (addr_b[11:2] == addr_b[11:2]))
                dout_b <= din_b;
            else
                dout_b <= memory[addr_b[11:2]];
        end else begin
            dout_b <= 32'h0; // defined idle — no tri-state
        end
    end

    
endmodule