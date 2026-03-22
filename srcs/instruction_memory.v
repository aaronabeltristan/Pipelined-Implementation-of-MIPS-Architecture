module instruction_memory (
    input [31:0] addr,
    output reg [31:0] instruction
);
    reg [31:0] memory [0:255]; // 256 words of instruction memory

    initial begin
        // Initialize instruction memory with some instructions (for testing)
        memory[0] = 32'h00000000; // NOP
        memory[1] = 32'h00000001; // Example instruction
        memory[2] = 32'h00000002; // Example instruction
        // ... (initialize more instructions as needed)
    end

    always @(*) begin
        instruction = memory[addr[7:2]]; // Fetch instruction based on address (word-aligned)
    end
    
endmodule