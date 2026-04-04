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