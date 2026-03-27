/*
    DATAPATH V2 CURRENT STATUS:
    1. STAGE: FETCH (F)
        - Program Counter logic with stall capability (pc_write/F_stall).
        - PC incrementer (PC + 4).
        - Next PC selection logic handling: Sequential -> Branch -> Jump -> Jump Register.
    
    2. STAGE: DECODE (D)
        - IF/ID Pipeline Register with Synchronous Flush and Stall (D_stall).
        - Full Instruction Parsing and Register File access.
        - Early Branch Resolution & Jump Target Calculation.
        - Decode-Stage Forwarding (D_fwd_a/b) for the Branch Comparator and JR.

    3. STAGE: EXECUTE (EX)
        - ID/EX Pipeline Register with "Bubble" (Flush) capability for Hazards.
        - ALU with support for R-type, I-type, and Shifts.
        - Execute-Stage Forwarding (E_fwd_a/b) from MEM and WB stages.

    4. STAGES: MEMORY (MEM) & WRITE-BACK (WB)
        - EX/MEM and MEM/WB Pipeline Registers.
        - Data Memory interface (M_read_mem_data, M_data_addr, etc.).
        - Final WB Mux for selecting ALU result, Memory data, or PC+4 (Link).

    5. CONTROL & HAZARDS:
        - Forwarding Unit: Handles EX-EX, MEM-EX, and WB-EX/ID data hazards.
        - Hazard Detection Unit: Manages Load-Use and Branch-ALU stalls via 
          F_stall, D_stall, and id_ex_bubble.
*/

module datapath_v2 (
    input wire clk,
    input wire rst,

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
    wire [31:0] branchne_mux_out;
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
    
    // flushes when doing jump, jr, or branch
    assign branch_taken = ((cu_in_branch & is_zero) || (cu_in_branchne & ~is_zero)) && D_stall;
    assign jump_taken = cu_in_jump && D_stall;
    assign jr_taken_safe = jr_taken && D_stall;
    assign D_flush = branch_taken || jump_taken || jr_taken_safe;
    
    // ID-EX Wire Connections
    wire E_mem_read;
    wire E_mem_write;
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

    // ALU Source B Mux Select
    wire [31:0] alu_src_b; 

    // ALU connections
    wire [31:0] E_alu_result, M_alu_result, W_alu_result;
    
    // EX-MEM stage Connections
    wire [1:0] M_mem_to_reg;
    wire [31:0] M_pc_plus4;

    // MEM-WB stage Connections
    wire [1:0] W_mem_to_reg;
    wire [31:0] W_pc_plus4;
    wire [31:0] W_mem_data;

    // Forwarding Signals Connections
    wire [1:0] D_forward_a, D_forward_b;
    wire [1:0] E_forward_a, E_forward_b;
    wire [31:0] fwd_ex_src_a, fwd_ex_src_b;

    // Hazard Detection Wires
    wire id_ex_bubble;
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

    // Forwarding A Mux for Decode Stage
    mux4 #(.WIDTH(32)) D_fwd_a_mux (
        .sel(D_forward_a), // forward a 
        .in0(read_data_a),
        .in1(write_data),
        .in2(M_alu_result),
        .out(D_src_a)
    );

    // Forwarding B Mux for Decode Stage
    mux4 #(.WIDTH(32)) D_fwd_b_mux (
        .sel(D_forward_b),
        .in0(read_data_b),
        .in1(write_data),
        .in2(M_alu_result),
        .out(D_src_b)
    );

    // Write Register MUX
    mux4 #(.WIDTH(5)) reg_dst_mux (
        .sel(cu_in_reg_dst),
        .in0(D_rt),
        .in1(D_rd),
        .in2(5'd31),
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
        .JR_taken(jr_taken)

    );

    ID_EX id_ex (
        .clk(clk),
        .rst(rst),
        .id_ex_bubble(id_ex_bubble), // load-use hazard correction

        // 5 control signals from decode stage
        .cu_id_ALU_src(cu_in_alu_src),
        .cu_id_mem_read(cu_in_mem_read),
        .cu_id_mem_write(cu_in_mem_write),
        .cu_id_reg_write(cu_in_reg_write),
        .cu_id_mem_to_reg(cu_in_mem_to_reg),

        // 1 R-Type Control signals from decode stage
        .ru_id_alu_ctrl(alu_control),

        // 5 datapath inputs from decode stage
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

        // 5 control signals to execute stage
        .cu_ex_ALU_src(E_alu_src),
        .cu_ex_mem_read(E_mem_read),
        .cu_ex_mem_write(E_mem_write),
        .cu_ex_reg_write(E_reg_write),
        .cu_ex_mem_to_reg(E_mem_to_reg),

        // 1 R-Type Control to execute stage
        .ru_ex_alu_ctrl(E_alu_control),
        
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
        .ex_write_reg(E_write_reg)
    );

    // Execute Stage Forwarding A MUX
    mux4 #(.WIDTH(32)) E_fwd_a_mux (
        .sel(E_forward_a),
        .in0(E_src_a),      // ID/EX Register
        .in1(write_data),   // WB Stage
        .in2(M_alu_result), // MEM Stage
        .out(fwd_ex_src_a)
    );

    // Execute Stage Forwarding B Mux
    mux4 #(.WIDTH(32)) E_fwd_b_mux (
        .sel(E_forward_b),
        .in0(E_src_b),
        .in1(write_data),
        .in2(M_alu_result),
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

    EX_MEM ex_mem (
        .clk(clk),
        .rst(rst),

        // control signals from execute stage
        .cu_ex_mem_read(E_mem_read),
        .cu_ex_mem_write(E_mem_write),
        .cu_ex_reg_write(E_reg_write),
        .cu_ex_mem_to_reg(E_mem_to_reg),

        // datapath inputs from execute stage
        .ex_alu_result(E_alu_result),
        .ex_data2(fwd_ex_src_b),
        .ex_write_reg(E_write_reg),
        .ex_pc_plus4(E_pc_plus4),

        // control signals to memory stage
        .cu_mem_mem_read(M_mem_read),
        .cu_mem_mem_write(M_mem_write),
        .cu_mem_reg_write(M_reg_write),
        .cu_mem_mem_to_reg(M_mem_to_reg),

        // datapath outputs to memory stage
        .mem_alu_result(M_data_addr),
        .mem_data2(M_write_mem_data),
        .mem_write_reg(M_write_reg),
        .mem_pc_plus4(M_pc_plus4)
    );

    assign M_alu_result = M_data_addr;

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

        // control signals to writeback stage
        .cu_wb_reg_write(W_reg_write),
        .cu_wb_mem_to_reg(W_mem_to_reg),
        
        // datapath outputs to writeback stage
        .wb_data_from_memory(W_mem_data),
        .wb_alu_result(W_alu_result),
        .wb_pc_plus4(W_pc_plus4),
        .wb_write_reg(W_write_reg)
    );

    // Memory to Register MUX
    mux4 #(.WIDTH(32)) mem_to_reg_mux (
        .sel(W_mem_to_reg),
        .in0(W_alu_result),
        .in1(W_mem_data),
        .in2(W_pc_plus4),
        .out(write_data)
    );

    // Forwarding Unit for Branch and Load-ALU Hazards
    forwarding_unit fwd_unit (
        .id_rs(D_rs), .id_rt(D_rt),
        .ex_rs(E_rs), .ex_rt(E_rt),
        .M_write_reg(M_write_reg),
        .M_reg_write(M_reg_write),
        .W_write_reg(W_write_reg),
        .W_reg_write(W_reg_write),
        .D_forward_a(D_forward_a),
        .D_forward_b(D_forward_b),
        .E_forward_a(E_forward_a),
        .E_forward_b(E_forward_b)
    );


    // Hazard Detection Unit
    hazard_detection_unit hdu (
        .D_rs(D_rs),
        .D_rt(D_rt),
        .E_rt(E_rt),
        .E_write_reg(E_write_reg),
        .E_mem_read(E_mem_read),
        .E_reg_write(E_reg_write),
        .M_write_reg(M_write_reg),
        .M_mem_read(M_mem_read),
        .branch_taken_D(branch_in_decode),
        .pc_write(F_stall),     // Maps to PC write enable
        .if_id_write(D_stall), // Maps to IF/ID write enable
        .id_ex_bubble(id_ex_bubble)  // Maps to ID/EX clear/bubble
    );

    reg [31:0] instruction_count;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            instruction_count <= 0;
        end else begin
            // We count an instruction as "done" when it is in the MEM/WB register
            // and it isn't a "bubble" (NOP) inserted by the Hazard Unit.
            // Also check if it's an instruction that actually does something.
            if (W_reg_write || M_mem_write || jump_taken || branch_taken) begin
                instruction_count <= instruction_count + 1;
            end
        end
    end
endmodule