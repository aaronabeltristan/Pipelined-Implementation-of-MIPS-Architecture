module MIPS_CPU (
    input clk,
    input rst,
    
    // Instruction Memory Interface
    output [31:0] instr_address,
    input [31:0] instr_data,

    // Data Memory Interface
    output [31:0] data_address,
    output [31:0] data_write_data,
    output data_mem_write,
    output data_mem_read,
    input [31:0] data_read_data
);

    wire reg_write;
    wire mem_write;
    wire mem_read;
    wire reg_dst;
    wire alu_src;
    wire pc_src;
    wire mem_to_reg;
    wire [1:0] alu_op;
    wire [5:0] opcode;

    datapath datapath (
        .clk(clk),
        .rst(rst),
        
        // control signals from control unit
        .reg_write(reg_write),
        .mem_write(mem_write),
        .mem_read(mem_read),
        .reg_dst(reg_dst),
        .alu_src(alu_src),
        .pc_src(pc_src),
        .mem_to_reg(mem_to_reg),
        .alu_op(alu_op),
        .opcode(opcode),

        // Instruction Memory Interface
        .instr_address(instr_address),
        .if_instruction(instr_data),

        // Data Memory Interface
        .data_address(data_address),
        .write_data(data_write_data),
        .mem_write_en(data_mem_write),
        .mem_read_en(data_mem_read),
        .mem_data(data_read_data)   
    );

    control_unit control_unit (
        .opcode(opcode),
        .reg_write(reg_write),
        .mem_write(mem_write),
        .mem_read(mem_read),
        .reg_dst(reg_dst),
        .alu_src(alu_src),
        .pc_src(pc_src),
        .mem_to_reg(mem_to_reg),
        .alu_op(alu_op)
    );


endmodule