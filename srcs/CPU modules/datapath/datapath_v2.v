// datapath_v2
// This module represents the main datapath of a pipelined MIPS CPU
// It integrates the instruction fetch, decode, execute, memory, and writeback stages
// It handles forwarding, hazards, HI/LO registers, multiply/divide operations, and memory access

// Clock and Reset
// clk - system clock
// rst - synchronous reset

// Pipeline Stall Inputs
// icache_stall - stall signal from instruction cache
// dcache_stall - stall signal from data cache

// Control Signals from Control Unit
// cu_in_reg_write - write to register file
// cu_in_mem_write - write to memory
// cu_in_mem_read - read from memory
// cu_in_branch - branch if equal
// cu_in_branchne - branch if not equal
// cu_in_jump - jump instruction
// cu_in_alu_src - select ALU source (register or immediate)
// cu_in_reg_dst - select destination register for writeback
// cu_in_mem_to_reg - select data to write back to register file
// cu_in_alu_op - ALU operation code

// Outputs to Control Unit
// D_opcode - opcode of current instruction in decode stage
// D_funct - function field of current instruction in decode stage

// Instruction Bus
// F_instruction - instruction fetched from instruction memory
// F_instruction_addr - program counter address of fetched instruction

// Data Bus
// M_read_mem_data - data read from memory
// M_data_addr - address to access in memory
// M_write_mem_data - data to write to memory
// M_mem_write - memory write enable
// M_mem_read - memory read enable

// Program Counter and Next PC Logic
// F_pc_plus4 - PC + 4
// branch_target_addr - calculated branch target address
// jump_target_addr - calculated jump target address
// branch_mux_out - output of branch selection mux
// jump_mux_out - output of jump selection mux
// next_pc_addr - next value of PC
// branch_taken - indicates a branch is taken
// jump_taken - indicates a jump instruction is taken
// jr_taken_safe - indicates a JR instruction is taken
// F_stall - stall signal to program counter

// IF/ID Pipeline Registers
// D_pc_plus4 - PC + 4 value stored in decode stage
// D_instruction - instruction stored in decode stage
// D_signedimm - sign extended immediate
// D_zeroimm - zero extended immediate
// D_upperimm - upper immediate for LUI
// D_addr26 - 26-bit address for jump instructions
// D_imm16 - 16-bit immediate
// D_shamt - shift amount
// D_rs, D_rt, D_rd - source and destination register indices

// Register File
// read_data_a, read_data_b - data read from register file
// write_data - data to write to register file
// W_reg_write - write enable from writeback stage
// W_write_reg - destination register in writeback stage

// HI and LO Registers
// hi_data_out, lo_data_out - outputs from HI and LO registers
// W_hi_write, W_lo_write - write enable for HI and LO
// W_res_hi, W_res_lo - data to write to HI and LO
// D_hi_lo, E_hi_lo, M_hi_lo, W_hi_lo - selected HI/LO value across stages
// D_forward_hi, D_forward_lo - forwarding select for HI and LO
// actual_hi, actual_lo - final forwarded HI/LO values

// Forwarding for GPR and ALU
// D_src_a, D_src_b - final decoded source operands after forwarding
// E_src_a, E_src_b - execute stage source operands
// fwd_ex_src_a, fwd_ex_src_b - forwarded ALU inputs
// E_alu_result, M_alu_result, W_alu_result - results at different stages
// E_final_result - final ALU or HI/LO result after selection

// ALU and MDU
// alu_src_b - ALU source B after selection
// E_mdu_result - result of multiply/divide unit
// mdu_busy - indicates MDU is busy

// Branch and Jump Calculation
// branch_offset - branch immediate shifted by 2
// pc_upper4 - upper 4 bits of PC for jump calculation
// jump_target_addr - calculated jump address
// branch_target_addr - calculated branch address
// is_zero - comparator output for branch equality

// Pipeline Registers
// IF_ID - stores instruction and PC+4 from fetch to decode
// ID_EX - stores control signals and operands from decode to execute
// EX_MEM - stores control signals and results from execute to memory
// MEM_WB - stores control signals and results from memory to writeback

// Multiplexer Selections
// hi_or_lo - select HI or LO for move instructions
// reg_dst_mux - select destination register for writeback
// alu_src_b_mux - select ALU operand B
// alu_result_mux - select between ALU result or HI/LO
// mem_to_reg_mux - select data to write back to register

// Hazard Detection and Forwarding
// forwarding_unit - generates forwarding signals for GPR and HI/LO
// hazard_detection_unit - generates stall and bubble signals for hazards

module datapath_v2 (
    input wire clk,
    input wire rst,
    input wire icache_stall,
    input wire dcache_stall,

    // from control unit
    input wire cu_in_reg_write,
    input wire cu_in_mem_write,
    input wire cu_in_mem_read,
    input wire cu_in_branch,
    input wire cu_in_branchne,
    input wire cu_in_jump,
    input wire [1:0] cu_in_alu_src,
    input wire [1:0] cu_in_reg_dst,
    input wire [1:0] cu_in_mem_to_reg,
    input wire [2:0] cu_in_alu_op,

    // to control unit
    output wire [5:0] D_opcode,
    output wire [5:0] D_funct,

    // Instruction Bus
    input wire [31:0] F_instruction,
    output wire [31:0] F_instruction_addr,

    // Data Bus
    input wire [31:0] M_read_mem_data,
    output wire [31:0] M_data_addr,
    output wire [31:0] M_write_mem_data,
    output wire M_mem_write,
    output wire M_mem_read
);

    // Program Counter Connections
    wire [31:0] F_pc_plus4;
    wire [31:0] branch_target_addr;
    wire [31:0] jump_target_addr;
    wire [31:0] branch_mux_out;
    wire [31:0] jump_mux_out;
    wire [31:0] next_pc_addr;
    wire is_zero; // for branches AND with the control signal
    wire branch_taken;
    wire jump_taken;
    wire jr_taken_safe;
    wire jr_taken;
    wire F_stall;

    // IF-ID Wires Connections
    wire D_stall;
    wire D_flush;
    wire [31:0] D_pc_plus4;
    wire [31:0] D_instruction;
    wire [31:0] D_signedimm;
    wire [31:0] D_zeroimm;
    wire [31:0] D_upperimm;
    wire [25:0] D_addr26;
    wire [15:0] D_imm16;
    wire [4:0] D_shamt;
    wire [4:0] D_rs, D_rt, D_rd;

    // Register File Connections
    wire [31:0] read_data_a, read_data_b;
    wire [31:0] write_data;

    // HI/LO Register Connections
    wire [31:0] hi_data_out, lo_data_out;

    // MFLO and MFHI MUX Connections
    wire [1:0] hi_or_lo;
    wire [31:0] D_hi_lo, E_hi_lo, M_hi_lo, W_hi_lo;

    // MTLO and MTHI MUX Connections
    wire [31:0] E_res_lo, E_res_hi;

    // Forwarding Mux for HI and LO mux
    wire [1:0] D_forward_hi, D_forward_lo;
    wire [31:0] actual_lo;
    wire [31:0] actual_hi;

    // Forwarding MUX Connections
    wire [31:0] D_src_a, D_src_b;

    // Write Register Select Mux Connections
    wire [4:0] D_write_reg, E_write_reg, M_write_reg, W_write_reg;

    // RegWrite Control Signal Connections
    wire E_reg_write, M_reg_write, W_reg_write;

    // Branch Offset and Instruction Upper 4
    wire [3:0] pc_upper4;
    wire [31:0] branch_offset;

    // R-Type Controller Connections
    wire [3:0] alu_control;
    wire D_mul, D_div, D_is_signed, D_mflo, D_mfhi, D_mtlo, D_mthi, D_hi_write, D_lo_write;

    // flushes when doing jump, jr, or branch
    assign branch_taken = ((cu_in_branch & is_zero) || (cu_in_branchne & ~is_zero)) && D_stall;
    assign jump_taken = cu_in_jump && D_stall;
    assign jr_taken_safe = jr_taken && D_stall;
    assign D_flush = branch_taken || jump_taken || jr_taken_safe;
    
    // ID-EX Wire Connections
    wire E_mem_read;
    wire E_mem_write;
    wire E_bubble;
    wire E_stall;
    wire [1:0] E_alu_src;
    wire [1:0] E_mem_to_reg;
    wire [3:0] E_alu_control;
    wire [31:0] E_src_a, E_src_b;
    wire [31:0] E_signedimm;
    wire [31:0] E_zeroimm;
    wire [31:0] E_upperimm;
    wire [4:0] E_shamt;
    wire [31:0] E_pc_plus4;
    wire [4:0] E_rs, E_rt, E_rd;
    wire E_mul, E_div, E_is_signed, E_mflo, E_mfhi, E_mtlo, E_mthi, E_hi_write, E_lo_write;

    // ALU Source B Mux Select
    wire [31:0] alu_src_b; 

    // ALU connections
    wire [31:0] E_alu_result, M_alu_result, W_alu_result;

    // ALU Result MUX Connection
    wire is_mfhi_mflo;
    wire [31:0] E_final_result;

    // MDU connections
    wire [63:0] E_mdu_result;
    wire mdu_busy;

    
    // EX-MEM stage Connections
    wire M_stall;
    wire [1:0] M_mem_to_reg;
    wire [31:0] M_pc_plus4;
    wire M_hi_write, M_lo_write, M_mflo, M_mfhi;
    wire [31:0] M_res_lo, M_res_hi;


    // MEM-WB stage Connections
    wire [1:0] W_mem_to_reg;
    wire [31:0] W_pc_plus4;
    wire [31:0] W_mem_data;
    wire W_hi_write, W_lo_write, W_mflo, W_mfhi;
    wire [31:0] W_res_lo, W_res_hi;

    // Forwarding Signals Connections
    wire [1:0] D_forward_a, D_forward_b;
    wire [1:0] E_forward_a, E_forward_b;
    wire [31:0] fwd_ex_src_a, fwd_ex_src_b;

    // Hazard Detection Wires
    wire branch_in_decode;
    assign branch_in_decode = cu_in_branch || cu_in_branchne;

    // Branch MUX
    mux2 #(.WIDTH(32)) branch_mux (
        .sel(branch_taken),
        .in0(F_pc_plus4),
        .in1(branch_target_addr),
        .out(branch_mux_out)
    );

    // Jump MUX
    mux2 #(.WIDTH(32)) jump_mux (
        .sel(jump_taken),
        .in0(branch_mux_out),
        .in1(jump_target_addr),
        .out(jump_mux_out)
    ); 

    // JR MUX
    mux2 #(.WIDTH(32)) jr_mux (
        .sel(jr_taken_safe),
        .in0(jump_mux_out),
        .in1(D_src_a), // Read Data from register 31 $ra
        .out(next_pc_addr)
    ); 

    // Program Counter
    program_counter PC(
        .clk(clk),
        .rst(rst),
        .pc_write(F_stall), // from hazard unit
        .next_pc(next_pc_addr),
        .pc(F_instruction_addr)
    );

    // PC Adder
    adder #(.WIDTH(32)) pc_adder (
        .a(F_instruction_addr),
        .b(32'd4),
        .sum(F_pc_plus4)
    );

    /*
    IF/ID Stage Buffer which does:
    1. Storing the current instruction and passing of PC plus 4
    2. Enables flushing for Branch and Jump Instructions
    */
    IF_ID if_id (
        .clk(clk),
        .rst(rst),
        .pipeline_flush(D_flush),
        .if_id_write(D_stall),
        .if_pc_plus4(F_pc_plus4),
        .if_instruction(F_instruction),
        .id_pc_plus4(D_pc_plus4),
        .id_instruction(D_instruction)
    );

    assign D_opcode = D_instruction[31:26];
    assign D_funct  = D_instruction[5:0];
    assign D_shamt  = D_instruction[10:6];
    assign D_rs     = D_instruction[25:21];
    assign D_rt     = D_instruction[20:16];
    assign D_rd     = D_instruction[15:11];
    assign D_imm16  = D_instruction[15:0];
    assign D_addr26 = D_instruction[25:0];

    // Register File 
    register_file reg_file (
        .clk(clk),
        .rst(rst),
        .reg_write(W_reg_write),
        .read_reg1(D_rs),
        .read_reg2(D_rt),
        .write_reg(W_write_reg),
        .write_data(write_data), // from mem to reg mux
        .read_data1(read_data_a),
        .read_data2(read_data_b)
    );

    // HI Register
    HI_register HI (
        .clk(clk),
        .rst(rst),
        .write_en(W_hi_write),
        .data_in(W_res_hi),
        .data_out(hi_data_out)
    );

    // LO Register
    LO_register LO (
        .clk(clk),
        .rst(rst),
        .write_en(W_lo_write),
        .data_in(W_res_lo),
        .data_out(lo_data_out)
    );

    // Move from Hi or Lo MUX
    assign hi_or_lo = {D_mfhi, D_mflo};
    
    // D Stage forwarding Hi mux
    mux4 #(.WIDTH(32)) D_forward_hi_mux (
        .sel(D_forward_hi),
        .in0(hi_data_out),
        .in1(W_res_hi),
        .in2(M_res_hi),
        .in3(E_res_hi),
        .out(actual_hi)
    );

    // D Stage forwarding lo mux
    mux4 #(.WIDTH(32)) D_forward_lo_mux (
        .sel(D_forward_lo),
        .in0(lo_data_out),
        .in1(W_res_lo),
        .in2(M_res_lo),
        .in3(E_res_lo),
        .out(actual_lo)
    );


    // Use fresh_lo in your D_HI_LO_mux
    mux4 #(.WIDTH(32)) D_HI_LO_mux (
        .sel(hi_or_lo),
        .in0(32'd0),
        .in1(actual_lo), 
        .in2(actual_hi),
        .in3(32'd0),
        .out(D_hi_lo)
    );

    // Forwarding A Mux for Decode Stage
    mux4 #(.WIDTH(32)) D_fwd_a_mux (
        .sel(D_forward_a), // forward a 
        .in0(read_data_a),
        .in1(write_data),
        .in2(M_alu_result),
        .in3(32'd0),
        .out(D_src_a)
    );

    // Forwarding B Mux for Decode Stage
    mux4 #(.WIDTH(32)) D_fwd_b_mux (
        .sel(D_forward_b),
        .in0(read_data_b),
        .in1(write_data),
        .in2(M_alu_result),
        .in3(32'd0),
        .out(D_src_b)
    );

    // Write Register MUX
    mux4 #(.WIDTH(5)) reg_dst_mux (
        .sel(cu_in_reg_dst),
        .in0(D_rt),
        .in1(D_rd),
        .in2(5'd31),
        .in3(5'd0),
        .out(D_write_reg)
    );

    // Comparator for Branch 
    comparator branch_cmp (
        .a(D_src_a),
        .b(D_src_b),
        .zero(is_zero)
    );

    // Sign Extender Unit for Immediate 16
    sign_extender sign_extend (
        .input_data(D_imm16),
        .output_data(D_signedimm)
    );

    // Zero Extender Unit for Immediate 16
    zero_extender zero_extend (
        .input_data(D_imm16),
        .output_data(D_zeroimm)
    );

    // Upper Immediate for Load Upper Immediate 16
    upper_immediate upper_imm (
        .input_data(D_imm16),
        .output_data(D_upperimm)
    );

    // Jump Target Address Generator
    assign pc_upper4 = D_pc_plus4[31:28];

    jump_addr_calc jump_calc (
        .addr26(D_addr26),
        .upper4(pc_upper4),
        .jump_address(jump_target_addr)
    );

    // Branch Target Adder 
    assign branch_offset = (D_signedimm << 2);

    adder #(.WIDTH(32)) branch_adder (
        .a(D_pc_plus4),
        .b(branch_offset),
        .sum(branch_target_addr)
    );

    // R-Type Controller for ALU, JR, etc
    R_TYPE_Controller r_type_control (
        .ALUOp(cu_in_alu_op),
        .Funct(D_funct),
        .alu_ctrl(alu_control),
        .mul(D_mul),
        .div(D_div),
        .is_signed(D_is_signed),
        .mflo(D_mflo),
        .mfhi(D_mfhi),
        .mtlo(D_mtlo),
        .mthi(D_mthi),
        .hi_write(D_hi_write),
        .lo_write(D_lo_write),
        .JR_taken(jr_taken)
    );

    // ID/EX Pipeline Register
    ID_EX id_ex (
        .clk(clk),
        .rst(rst),
        .id_ex_bubble(E_bubble), // load-use hazard correction
        .id_ex_stall(E_stall),

        // 5 control signals from decode stage
        .cu_id_ALU_src(cu_in_alu_src),
        .cu_id_mem_read(cu_in_mem_read),
        .cu_id_mem_write(cu_in_mem_write),
        .cu_id_reg_write(cu_in_reg_write),
        .cu_id_mem_to_reg(cu_in_mem_to_reg),

        // R-Type Control signals from decode stage
        .ru_id_alu_ctrl(alu_control),
        .ru_id_mul(D_mul),      
        .ru_id_div(D_div),      
        .ru_id_is_signed(D_is_signed),
        .ru_id_mflo(D_mflo),     
        .ru_id_mfhi(D_mfhi),     
        .ru_id_mtlo(D_mtlo),     
        .ru_id_mthi(D_mthi),     
        .ru_id_hi_write(D_hi_write), 
        .ru_id_lo_write(D_lo_write), 

        // datapath inputs from decode stage
        .id_data1(D_src_a),
        .id_data2(D_src_b),
        .id_signed_imm(D_signedimm),
        .id_zero_imm(D_zeroimm),
        .id_upper_imm(D_upperimm),
        .id_shamt(D_shamt),
        .id_pc_plus4(D_pc_plus4),
        .id_rs(D_rs),
        .id_rt(D_rt),
        .id_rd(D_rd),
        .id_write_reg(D_write_reg),
        .id_hi_lo(D_hi_lo),

        // 5 control signals to execute stage
        .cu_ex_ALU_src(E_alu_src),
        .cu_ex_mem_read(E_mem_read),
        .cu_ex_mem_write(E_mem_write),
        .cu_ex_reg_write(E_reg_write),
        .cu_ex_mem_to_reg(E_mem_to_reg),

        // R-Type Control to execute stage
        .ru_ex_alu_ctrl(E_alu_control),
        .ru_ex_mul(E_mul),      
        .ru_ex_div(E_div),      
        .ru_ex_is_signed(E_is_signed),
        .ru_ex_mflo(E_mflo),     
        .ru_ex_mfhi(E_mfhi),     
        .ru_ex_mtlo(E_mtlo),     
        .ru_ex_mthi(E_mthi),     
        .ru_ex_hi_write(E_hi_write), 
        .ru_ex_lo_write(E_lo_write),
        
        // 5 datapath outputs to execute stage
        .ex_data1(E_src_a),
        .ex_data2(E_src_b),
        .ex_signed_imm(E_signedimm),
        .ex_zero_imm(E_zeroimm),
        .ex_upper_imm(E_upperimm),
        .ex_shamt(E_shamt),
        .ex_pc_plus4(E_pc_plus4),
        .ex_rs(E_rs),
        .ex_rt(E_rt),
        .ex_rd(E_rd),
        .ex_write_reg(E_write_reg),
        .ex_hi_lo(E_hi_lo)
    );

    // Execute Stage Forwarding A MUX
    mux4 #(.WIDTH(32)) E_fwd_a_mux (
        .sel(E_forward_a),
        .in0(E_src_a),      // ID/EX Register
        .in1(write_data),   // WB Stage
        .in2(M_alu_result), // MEM Stage
        .in3(32'd0),
        .out(fwd_ex_src_a)
    );

    // Execute Stage Forwarding B Mux
    mux4 #(.WIDTH(32)) E_fwd_b_mux (
        .sel(E_forward_b),
        .in0(E_src_b),
        .in1(write_data),
        .in2(M_alu_result),
        .in3(32'd0),
        .out(fwd_ex_src_b)
    );

    // ALU Source B Mux Select
    mux4 #(.WIDTH(32)) alu_src_b_mux (
        .sel(E_alu_src),
        .in0(fwd_ex_src_b),
        .in1(E_signedimm),
        .in2(E_zeroimm),
        .in3(E_upperimm),
        .out(alu_src_b)
    );

    // ALU
    alu alu_unit (
        .A(fwd_ex_src_a),
        .B(alu_src_b),
        .shamt(E_shamt),
        .alu_ctrl(E_alu_control),
        .result(E_alu_result)
    );

    // MDU
    // mdu mdu_unit (
    //     .clk(clk),
    //     .rst(rst),
    //     .MUL(E_mul),
    //     .DIV(E_div),
    //     .signed_mode(E_is_signed),
    //     .rs(fwd_ex_src_a),
    //     .rt(alu_src_b),
    //     .result(E_mdu_result),
    //     .busy(mdu_busy)
    // );
    
    MDU_v2 mdu_unit (
        .clk(clk),
        .rst(rst),
        .start_mul(E_mul),
        .start_div(E_div),
        .signed_mode(E_is_signed),
        .rs(fwd_ex_src_a),
        .rt(alu_src_b),
        .result(E_mdu_result),
        .busy(mdu_busy)
    );
    

    // Result MUX for MTLO
    mux2 #(.WIDTH(32)) res_lo_mux (
        .sel(E_mtlo),
        .in0(E_mdu_result[31:0]),
        .in1(fwd_ex_src_a),
        .out(E_res_lo)
    );

    // Result MUX for MTHI
    mux2 #(.WIDTH(32)) res_hi_mux (
        .sel(E_mthi),
        .in0(E_mdu_result[63:32]),
        .in1(fwd_ex_src_a),
        .out(E_res_hi)
    );

    // Mux to ex/mem for alu result or hi lo
    assign is_mfhi_mflo = E_mflo || E_mfhi;

    mux2 #(.WIDTH(32)) alu_result_mux (
        .sel(is_mfhi_mflo),
        .in0(E_alu_result),
        .in1(E_hi_lo),
        .out(E_final_result)
    );

    // EX/MEM Pipeline Register
    EX_MEM ex_mem (
        .clk(clk),
        .rst(rst),
        .ex_mem_bubble(E_stall),
        .ex_mem_stall(M_stall),

        // control signals from execute stage
        .cu_ex_mem_read(E_mem_read),
        .cu_ex_mem_write(E_mem_write),
        .cu_ex_reg_write(E_reg_write),
        .cu_ex_mem_to_reg(E_mem_to_reg),

        // R Type Control Signals
        .ru_ex_mflo(E_mflo),
        .ru_ex_mfhi(E_mfhi),
        .ru_ex_hi_write(E_hi_write),
        .ru_ex_lo_write(E_lo_write),

        // datapath inputs from execute stage
        .ex_alu_result(E_final_result),
        .ex_data2(fwd_ex_src_b),
        .ex_write_reg(E_write_reg),
        .ex_pc_plus4(E_pc_plus4),
        .ex_result_lo(E_res_lo),
        .ex_result_hi(E_res_hi),
        .ex_hi_lo(E_hi_lo),

        // control signals to memory stage
        .cu_mem_mem_read(M_mem_read),
        .cu_mem_mem_write(M_mem_write),
        .cu_mem_reg_write(M_reg_write),
        .cu_mem_mem_to_reg(M_mem_to_reg),

        // rtype control signals to memory stage
        .ru_mem_mflo(M_mflo),
        .ru_mem_mfhi(M_mfhi),
        .ru_mem_hi_write(M_hi_write),
        .ru_mem_lo_write(M_lo_write),

        // datapath outputs to memory stage
        .mem_alu_result(M_data_addr),
        .mem_data2(M_write_mem_data),
        .mem_write_reg(M_write_reg),
        .mem_pc_plus4(M_pc_plus4),
        .mem_result_lo(M_res_lo),
        .mem_result_hi(M_res_hi),
        .mem_hi_lo(M_hi_lo)
    );

    assign M_alu_result = M_data_addr;

    // MEM/WB Pipeline Register
    MEM_WB mem_wb (
        .clk(clk),
        .rst(rst),

        // control signals from memory stage
        .cu_mem_reg_write(M_reg_write),
        .cu_mem_mem_to_reg(M_mem_to_reg),

        // datapath input from memory
        .data_from_memory(M_read_mem_data),
        .mem_alu_result(M_alu_result),
        .mem_pc_plus4(M_pc_plus4),
        .mem_write_reg(M_write_reg),
        .mem_result_lo(M_res_lo),
        .mem_result_hi(M_res_hi),
        .mem_hi_lo(M_hi_lo),

        // rtype control signals from memory stage
        .ru_mem_hi_write(M_hi_write),
        .ru_mem_lo_write(M_lo_write),
        .ru_mem_mflo(M_mflo),
        .ru_mem_mfhi(M_mfhi),

        // control signals to writeback stage
        .cu_wb_reg_write(W_reg_write),
        .cu_wb_mem_to_reg(W_mem_to_reg),
        
        // datapath outputs to writeback stage
        .wb_data_from_memory(W_mem_data),
        .wb_alu_result(W_alu_result),
        .wb_pc_plus4(W_pc_plus4),
        .wb_write_reg(W_write_reg),
        .wb_result_lo(W_res_lo),
        .wb_result_hi(W_res_hi),
        .wb_hi_lo(W_hi_lo),

        // rtype control signals to writeback stage
        .ru_wb_hi_write(W_hi_write),
        .ru_wb_lo_write(W_lo_write),
        .ru_wb_mflo(W_mflo),
        .ru_wb_mfhi(W_mfhi)
    );

    // Memory to Register MUX
    mux4 #(.WIDTH(32)) mem_to_reg_mux (
        .sel(W_mem_to_reg),
        .in0(W_alu_result),
        .in1(W_mem_data),
        .in2(W_pc_plus4),
        .in3(W_hi_lo),
        .out(write_data)
    );  
    

    // Forwarding Unit for GPR, Branch, and HI/LO Hazards
    forwarding_unit fwd_unit (
        // ID Stage (Branch/JR)
        .id_rs(D_rs), 
        .id_rt(D_rt),
        
        // EX Stage (ALU Inputs)
        .ex_rs(E_rs), 
        .ex_rt(E_rt),
        .ru_ex_hi_write(E_hi_write),
        .ru_ex_lo_write(E_lo_write),

        // MEM Stage (Forwarding Source 1)
        .M_write_reg(M_write_reg),
        .M_reg_write(M_reg_write),
        .ru_mem_hi_write(M_hi_write),
        .ru_mem_lo_write(M_lo_write),

        // WB Stage (Forwarding Source 2)
        .W_write_reg(W_write_reg),
        .W_reg_write(W_reg_write),
        .ru_wb_hi_write(W_hi_write),
        .ru_wb_lo_write(W_lo_write),

        // Selector Outputs
        .E_forward_a(E_forward_a),
        .E_forward_b(E_forward_b),
        .D_forward_a(D_forward_a),
        .D_forward_b(D_forward_b),
        .D_forward_hi(D_forward_hi), 
        .D_forward_lo(D_forward_lo) 
    );


    // Hazard Detection Unit
    hazard_detection_unit hdu (
        // GPR hazard signals
        .D_rs(D_rs),
        .D_rt(D_rt),
        .E_rt(E_rt),
        .E_write_reg(E_write_reg),
        .E_mem_read(E_mem_read),
        .E_reg_write(E_reg_write),
        .M_write_reg(M_write_reg),
        .M_reg_write(M_reg_write),
        .M_mem_read(M_mem_read),
        .branch_in_decode(branch_in_decode),
        .jr_in_decode(jr_taken),

        // MDU
        .mdu_busy(mdu_busy),

        // Cache 
        .icache_stall(icache_stall),
        .dcache_stall(dcache_stall),

        // HI/LO hazard signals
        .D_mflo(D_mflo),
        .D_mfhi(D_mfhi),
        .E_mflo(E_mflo),
        .E_mfhi(E_mfhi),
        .E_hi_write(E_hi_write),
        .E_lo_write(E_lo_write),
        .M_hi_write(M_hi_write),
        .M_lo_write(M_lo_write),
        .W_hi_write(W_hi_write),
        .W_lo_write(W_lo_write),
    
        // outputs
        .pc_write(F_stall),
        .if_id_write(D_stall),
        .id_ex_stall(E_stall),
        .id_ex_bubble(E_bubble),
        .ex_mem_stall(M_stall)
    );
    
    
endmodule