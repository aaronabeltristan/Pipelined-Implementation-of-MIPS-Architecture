// MIPS_CPU
// This module represents a pipelined MIPS CPU integrating the datapath and control unit
// It connects to instruction and data caches and handles stalls from caches

// Clock and Reset
// clk - system clock
// rst - synchronous reset

// Instruction Cache Interface
// instr_address - address sent to instruction memory
// instr_data - instruction data fetched from instruction memory
// icache_stall - stall signal from instruction cache

// Data Cache Interface
// data_address - address sent to data memory
// data_write_data - data to write to memory
// data_mem_write - memory write enable
// data_mem_read - memory read enable
// data_read_data - data read from memory
// dcache_stall - stall signal from data cache

// Control Wires
// reg_write - enable write to register file
// mem_write - enable write to memory
// mem_read - enable read from memory
// branch - branch if equal
// branchne - branch if not equal
// jump - jump instruction
// reg_dst - select destination register for writeback
// mem_to_reg - select data to write back to register
// alu_src - select ALU operand B
// alu_op - ALU operation code

// Feedback Wires from Datapath to Control
// opcode - instruction opcode from decode stage
// funct - instruction function field from decode stage

// Datapath Instance
// cpu_datapath - instance of datapath_v2
// handles instruction fetch, decode, execute, memory, writeback stages
// handles forwarding, hazards, HI/LO registers, multiply/divide operations

// Control Unit Instance
// cpu_control - instance of control_unit
// generates control signals based on opcode and funct fields from the datapath

module MIPS_CPU (
    input clk,
    input rst,
    
    // Instruction Cache Interface
    output [31:0] instr_address,
    input  [31:0] instr_data,

    // Data Cache Interface
    output [31:0] data_address,
    output [31:0] data_write_data,
    output        data_mem_write,
    output        data_mem_read,
    input  [31:0] data_read_data,

    // Cache Stalls
    input icache_stall,
    input dcache_stall
);

    // Control Wires
    wire reg_write, mem_write, mem_read;
    wire branch, branchne, jump;
    wire [1:0] reg_dst;
    wire [1:0] mem_to_reg;
    wire [1:0] alu_src;
    wire [2:0] alu_op;
    
    // Feedback Wires from Datapath to Control
    wire [5:0] opcode;
    wire [5:0] funct;

    // Datapath Instance
    datapath_v2 cpu_datapath (
        .clk(clk),
        .rst(rst),
        .icache_stall(icache_stall),
        .dcache_stall(dcache_stall),

        // control signals from control unit
        .cu_in_reg_write(reg_write), 
        .cu_in_mem_write(mem_write), 
        .cu_in_mem_read(mem_read),  
        .cu_in_alu_src(alu_src),   
        .cu_in_branch(branch),    
        .cu_in_branchne(branchne),  
        .cu_in_jump(jump), 
        .cu_in_reg_dst(reg_dst),
        .cu_in_mem_to_reg(mem_to_reg),
        .cu_in_alu_op(alu_op), 

        // outputs to control unit
        .D_opcode(opcode),
        .D_funct(funct),    

        // Instruction Memory Interface
        .F_instruction_addr(instr_address),
        .F_instruction(instr_data),

        // Data Memory Interface
        .M_data_addr(data_address),
        .M_write_mem_data(data_write_data),
        .M_mem_write(data_mem_write),
        .M_mem_read(data_mem_read),
        .M_read_mem_data(data_read_data)   
    );

    // Control Unit Instance
    control_unit cpu_control (
        .opcode(opcode),
        .funct(funct),
        .reg_write(reg_write),
        .mem_write(mem_write),
        .mem_read(mem_read),
        .reg_dst(reg_dst),
        .alu_src(alu_src),
        .branch(branch),
        .branchne(branchne),
        .jump(jump),
        .mem_to_reg(mem_to_reg),
        .alu_op(alu_op)
    );

endmodule