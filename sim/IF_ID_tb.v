`timescale 1ns/1ps
module IF_ID_tb;
    reg clk;
    reg rst;
    reg pc_write;
    reg if_id_write;

    wire [31:0] pc;
    wire [31:0] next_pc;
    wire [31:0] instruction;
    wire [31:0] id_pc_plus4;
    wire [31:0] id_instruction;

    // Instantiate adder to compute pc + 4
    adder adder0 (
        .a(pc),
        .b(32'd4),
        .sum(next_pc)
    );

    // Program counter
    program_counter pc0 (
        .clk(clk),
        .rst(rst),
        .pc_write(pc_write),
        .next_pc(next_pc),
        .pc(pc)
    );

    // Instruction memory (word-addressed by pc)
    instruction_memory im0 (
        .address(pc),
        .instruction(instruction)
    );

    // IF/ID pipeline register
    IF_ID if_id0 (
        .clk(clk),
        .rst(rst),
        .if_id_write(if_id_write),
        .if_pc_plus4(next_pc),
        .if_instruction(instruction),
        .id_pc_plus4(id_pc_plus4),
        .id_instruction(id_instruction)
    );

    initial begin
        $dumpfile("IF_ID_tb.vcd");
        $dumpvars(0, IF_ID_tb);

        clk = 0; rst = 1; pc_write = 0; if_id_write = 0;
        #12;

        // Release reset and enable writes
        rst = 0; pc_write = 1; if_id_write = 1;

        // Run several cycles to observe PC, fetched instruction, and IF/ID outputs
        repeat (8) begin
            #10; // one full clock period (clk toggles every 5)
            $display("time=%0t pc=%08h next_pc=%08h instr=%08h id_pc4=%08h id_instr=%08h", $time, pc, next_pc, instruction, id_pc_plus4, id_instruction);
        end

        // Test hold: disable if_id write for one cycle and change instruction memory input
        if_id_write = 0; #10;
        $display("(hold) time=%0t pc=%08h next_pc=%08h instr=%08h id_pc4=%08h id_instr=%08h", $time, pc, next_pc, instruction, id_pc_plus4, id_instruction);

        #10 $finish;
    end

    // 50% duty-cycle clock
    always #5 clk = ~clk;

endmodule
