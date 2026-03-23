module datapath (
    input wire clk,
    input wire rst,

    // control signals
    input wire reg_write,
    input wire reg_dst,
    input wire alu_src,
    input wire mem_to_reg,
    input wire [1:0] alu_op,

    // instruction bus
    output wire [31:0] instr_address,
    input wire [31:0] if_instruction,

    // data bus
    output wire [31:0] data_address,
    output wire [31:0] write_data,
    input wire [31:0] mem_data
);

    // Related IF wire declarations
    wire [31:0] pc_plus4;
    wire [31:0] next_pc;

    // Related ID wire declarations
    wire [31:0] id_pc_plus4;
    wire [31:0] id_instruction;


    // PC Source MUX
    mux2 #(.WIDTH(32)) pc_src_mux (
        .sel(1'b0), // For now, always select PC+4 (will be updated for branch/jump instructions in future implementation)
        .a(pc_plus4),
        .b(32'b0), // Placeholder for branch/jump target address
        .y(next_pc)
    );

    // Program Counter
    program_counter pc (
        .clk(clk),
        .rst(rst),
        .next_pc(next_pc),
        .pc_write(1'b1), // Always allow PC to update for simplicity (will be handled by hazard detection in future implementation)
        .pc(instr_address)
    );

    // PC Adder
    adder #(.WIDTH(32)) pc_adder (
        .a(instr_address),
        .b(32'd4),
        .sum(pc_plus4)
    );

    // IF/ID Pipeline Register
    IF_ID if_id (
        .clk(clk),
        .rst(rst),
        .if_id_write(1'b1), // Always allow IF/ID pipeline register to update for simplicity (will be handled by hazard detection in future implementation)
        .if_pc_plus4(pc_plus4),
        .if_instruction(if_instruction),
        .id_pc_plus4(id_pc_plus4),
        .id_instruction(id_instruction)
    );  


    
endmodule