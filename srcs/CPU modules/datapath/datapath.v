module datapath (
    input wire clk,
    input wire rst,

    // control signals
    input wire reg_write,
    input wire mem_write,
    input wire mem_read,
    input wire reg_dst,
    input wire alu_src,
    input wire pc_src,
    input wire mem_to_reg,
    input wire [1:0] alu_op,
    output wire [5:0] opcode,

    // instruction bus
    output wire [31:0] instr_address,
    input wire [31:0] if_instruction,

    // data bus
    output wire [31:0] data_address,
    output wire [31:0] write_data,
    output wire mem_write_en,
    output wire mem_read_en,
    input wire [31:0] mem_data
);

    // Related IF wire declarations
    wire [31:0] pc_plus4;
    wire [31:0] next_pc;

    // Related ID wire declarations
    wire [31:0] id_pc_plus4;
    wire [31:0] id_instruction;
    wire [31:0] read_data1;
    wire [31:0] read_data2;
    wire [31:0] sign_ext_imm;
    wire [25:0] addr26;
    wire [15:0] imm16;
    wire [5:0] funct;
    wire [4:0] shamt;
    wire [4:0] rs;
    wire [4:0] rt;
    wire [4:0] rd;
    wire cu_id_reg_write;
    wire cu_id_mem_write;
    wire cu_id_mem_read;
    wire cu_id_reg_dst;
    wire cu_id_ALU_src;
    wire cu_id_pc_src;
    wire cu_id_mem_to_reg;
    wire [1:0] cu_id_ALU_op;

    // Related EX wire declarations
    wire [31:0] ex_data1;
    wire [31:0] ex_data2;
    wire [4:0] ex_rs;
    wire [4:0] ex_rt;
    wire [4:0] ex_rd;
    wire [5:0] ex_funct;
    wire [4:0] ex_shamt;
    wire [31:0] ex_immediate;
    wire [31:0] ex_pc_plus4;
    wire cu_ex_ALU_src;
    wire [1:0] cu_ex_ALU_op;
    wire cu_ex_mem_read;
    wire cu_ex_mem_write;
    wire cu_ex_pc_src;
    wire cu_ex_reg_dst;
    wire cu_ex_reg_write;
    wire cu_ex_mem_to_reg;
    wire [31:0] branch_imm;
    wire [31:0] branch_target;
    wire [31:0] alu_src_a;
    wire [31:0] alu_fwd_b;
    wire [31:0] alu_src_b;
    wire [3:0] alu_ctrl;
    wire [31:0] alu_result;
    wire alu_zero;
    wire [4:0] ex_write_reg;

    // Related MEM wire declarations
    wire [31:0] mem_alu_result;
    wire [31:0] mem_data2;
    wire [4:0] mem_write_reg;
    wire mem_zero;
    wire [31:0] mem_pc_branch_target;
    wire cu_mem_mem_read;
    wire cu_mem_mem_write;
    wire cu_mem_pc_src;
    wire cu_mem_reg_write;
    wire cu_mem_mem_to_reg;
    wire branch;

    // Related WB wire declarations
    wire [31:0] wb_data_from_memory;
    wire [31:0] wb_alu_result;
    wire [4:0] wb_write_reg;
    wire cu_wb_reg_write;
    wire cu_wb_mem_to_reg;
    wire [31:0] wb_write_data;

    // Forwarding unit wire declarations
    wire [1:0] forward_a;
    wire [1:0] forward_b;

    // Hazard Detection Unit wire declarations
    wire pc_write;
    wire if_id_write;
    wire control_mux_sel;


    // PC Source MUX
    mux2 #(.WIDTH(32)) pc_src_mux (
        .sel(branch), // For now, always select PC+4 (will be updated for branch/jump instructions in future implementation)
        .a(pc_plus4),
        .b(mem_pc_branch_target), // Placeholder for branch/jump target address
        .y(next_pc)
    );

    // Program Counter
    program_counter pc (
        .clk(clk),
        .rst(rst),
        .next_pc(next_pc),
        .pc_write(pc_write), // Always allow PC to update for simplicity (will be handled by hazard detection in future implementation)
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
        .if_id_write(if_id_write), // Always allow IF/ID pipeline register to update for simplicity (will be handled by hazard detection in future implementation)
        .if_pc_plus4(pc_plus4),
        .if_instruction(if_instruction),
        .id_pc_plus4(id_pc_plus4),
        .id_instruction(id_instruction)
    );

    assign opcode = id_instruction[31:26]; // opcode field for control unit
    assign funct = id_instruction[5:0]; // funct field for R-type instructions (used by ALU control)
    assign shamt = id_instruction[10:6]; // shamt field for shift instructions

    // Register File
    assign rs = id_instruction[25:21]; // rs field
    assign rt = id_instruction[20:16]; // rt field
    assign rd = id_instruction[15:11]; // rd field
    assign imm16 = id_instruction[15:0]; // immediate field
    assign addr26 = id_instruction[25:0]; // address field for jump instructions

    register_file regfile (
        .clk(clk),
        .rst(rst),
        .reg_write(cu_wb_reg_write),
        .read_reg1(rs), // rs
        .read_reg2(rt), // rt
        .write_reg(wb_write_reg), // Write register from WB stage
        .write_data(wb_write_data), // Write data from WB stage
        .read_data1(read_data1),
        .read_data2(read_data2)
    );

    // Sign Extender for immediate values
    sign_extender sign_ext (
        .input_data(imm16),
        .output_data(sign_ext_imm)
    );  

    // ID/EX Pipeline Register
    ID_EX id_ex (
    .clk(clk),
    .rst(rst),

    // EX control signals
    .cu_id_ALU_src(cu_id_ALU_src),
    .cu_id_ALU_op(cu_id_ALU_op),
    .cu_id_reg_dst(cu_id_reg_dst),

    // MEM Control signals
    .cu_id_mem_read(cu_id_mem_read), 
    .cu_id_mem_write(cu_id_mem_write),
    .cu_id_pc_src(cu_id_pc_src),

    // WB Contr ol signals
    .cu_id_reg_write(cu_id_reg_write),
    .cu_id_mem_to_reg(cu_id_mem_to_reg),

    // datapath related inputs
    .id_data1(read_data1),
    .id_data2(read_data2),
    .id_immediate(sign_ext_imm),
    .id_rs(rs),
    .id_rt(rt),
    .id_rd(rd),
    .id_funct(funct),
    .id_shamt(shamt),
    .id_pc_plus4(id_pc_plus4),

    // datapath outputs to EX stage
    .ex_data1(ex_data1),
    .ex_data2(ex_data2),
    .ex_rs(ex_rs),
    .ex_rt(ex_rt),
    .ex_rd(ex_rd),
    .ex_funct(ex_funct),
    .ex_shamt(ex_shamt),
    .ex_immediate(ex_immediate),
    .ex_pc_plus4(ex_pc_plus4),

    // control signal outputs to EX stage
    .cu_ex_ALU_src(cu_ex_ALU_src),
    .cu_ex_ALU_op(cu_ex_ALU_op),
    .cu_ex_mem_read(cu_ex_mem_read),
    .cu_ex_mem_write(cu_ex_mem_write),
    .cu_ex_pc_src(cu_ex_pc_src),
    .cu_ex_reg_dst(cu_ex_reg_dst),
    .cu_ex_reg_write(cu_ex_reg_write),
    .cu_ex_mem_to_reg(cu_ex_mem_to_reg)
    );

    // Shift Left 2
    shifter shift_left_imm (
        .input_data(ex_immediate),
        .output_data(branch_imm)
    );

    // Adder for branch target calculation
    adder #(.WIDTH(32)) branch_target_adder (
        .a(ex_pc_plus4),
        .b(branch_imm),
        .sum(branch_target)
    );

    // ALU Source A MUX with forwarding
    mux4 #(.WIDTH(32)) alu_fwdA_mux (
        .sel(forward_a),
        .in0(ex_data1), // No forwarding
        .in1(wb_write_data), // Forward from WB stage
        .in2(mem_alu_result), // Forward from MEM stage
        .in3(32'd0), // Unused, can be set to 0
        .out(alu_src_a)
    );

    // ALU Source B MUX 
    mux4 #(.WIDTH(32)) alu_fwdB_mux (
        .sel(forward_b),
        .in0(ex_data2), // No forwarding
        .in1(wb_write_data), // Forward from WB stage
        .in2(mem_alu_result), // Forward from MEM stage
        .in3(32'd0), // Unused, can be set to 0
        .out(alu_fwd_b)
    );

    mux2 #(.WIDTH(32)) alu_src_b_mux (
        .sel(cu_ex_ALU_src),
        .a(alu_fwd_b), // Output from forwarding MUX
        .b(ex_immediate), // Immediate value from ID/EX register
        .y(alu_src_b)
    );

    // ALU 
    ALU alu (
        .A(alu_src_a),
        .B(alu_src_b),
        .shamt(ex_shamt),
        .alu_ctrl(alu_ctrl),
        .result(alu_result),
        .zero(alu_zero)
    );

    // ALU Control Unit
    ALU_controller alu_control (
        .ALU_op(cu_ex_ALU_op),
        .funct(ex_funct),
        .ALU_control(alu_ctrl)
    );

    // Register Destination MUX
    mux2 #(.WIDTH(5)) reg_dst_mux (
        .sel(cu_ex_reg_dst),
        .a(ex_rt),
        .b(ex_rd),
        .y(ex_write_reg)
    );

    // EX/MEM Pipeline Register
    EX_MEM ex_mem (
        .clk(clk),
        .rst(rst),

        // control signal inputs from EX stage
        .cu_ex_mem_read(cu_ex_mem_read),
        .cu_ex_mem_write(cu_ex_mem_write),
        .cu_ex_pc_src(cu_ex_pc_src),

        .cu_ex_reg_write(cu_ex_reg_write),
        .cu_ex_mem_to_reg(cu_ex_mem_to_reg),

        // datapath related inputs from EX stage
        .ex_write_reg(ex_write_reg),
        .ex_alu_result(alu_result),
        .ex_data2(alu_fwd_b), // Data to be written to memory for store instructions (after forwarding)
        .ex_zero(alu_zero),
        .ex_pc_branch_target(branch_target),

        // datapath outputs to MEM stage
        .mem_alu_result(mem_alu_result),
        .mem_data2(mem_data2),
        .mem_write_reg(mem_write_reg),
        .mem_zero(mem_zero),
        .mem_pc_branch_target(mem_pc_branch_target),

        // control signal outputs to MEM stage
        .cu_mem_mem_read(cu_mem_mem_read),
        .cu_mem_mem_write(cu_mem_mem_write),
        .cu_mem_reg_write(cu_mem_reg_write),
        .cu_mem_mem_to_reg(cu_mem_mem_to_reg),
        .cu_mem_pc_src(cu_mem_pc_src)
    );

    assign data_address = mem_alu_result;
    assign write_data = mem_data2;
    assign mem_write_en = cu_mem_mem_write;
    assign mem_read_en = cu_mem_mem_read;

    // Branch Decision
    assign branch = cu_mem_pc_src & mem_zero;

    // MEM/WB Pipeline Register
    MEM_WB mem_wb (
        .clk(clk),
        .rst(rst),

        // control signal inputs from MEM stage
        .cu_mem_reg_write(cu_mem_reg_write),
        .cu_mem_mem_to_reg(cu_mem_mem_to_reg),

        // datapath related inputs from MEM stage
        .data_from_memory(mem_data),
        .mem_alu_result(mem_alu_result),
        .mem_write_reg(mem_write_reg),

        // datapath outputs to WB stage
        .wb_data_from_memory(wb_data_from_memory),
        .wb_alu_result(wb_alu_result),
        .wb_write_reg(wb_write_reg),

        // control signal outputs to WB stage
        .cu_wb_reg_write(cu_wb_reg_write),
        .cu_wb_mem_to_reg(cu_wb_mem_to_reg)
    );

    // Memory to Register MUX for Write Back stage
    mux2 #(.WIDTH(32)) mem_to_reg_mux (
        .sel(cu_wb_mem_to_reg),
        .a(wb_alu_result),
        .b(wb_data_from_memory),
        .y(wb_write_data)
    );

    // Forwarding unit
    forwarding_unit fwd_unit (
        .cu_mem_reg_write(cu_mem_reg_write),
        .cu_wb_reg_write(cu_wb_reg_write),
        .ex_mem_write_reg(mem_write_reg),
        .mem_wb_write_reg(wb_write_reg),
        .id_ex_rs(ex_rs),
        .id_ex_rt(ex_rt),
        .forward_a(forward_a),
        .forward_b(forward_b)
    );

    // Hazard Detection Unit
    hazard_detection_unit hazard_unit (
        .id_ex_rt(ex_rt),
        .id_ex_mem_read(cu_ex_mem_read),
        .if_id_rs(rs),
        .if_id_rt(rt),
        .pc_write(pc_write),
        .if_id_write(if_id_write),
        .control_mux_sel(control_mux_sel)
     ); 

     // Control MUX to inject NOP in case of hazard
        mux2 #(.WIDTH(9)) control_mux (
            .sel(control_mux_sel),
            .a({reg_write, mem_write, mem_read, reg_dst, alu_src, pc_src, mem_to_reg, alu_op}), // Original control signals
            .b(9'b0), // NOP (all control signals set to 0)
            .y({cu_id_reg_write, cu_id_mem_write, cu_id_mem_read, cu_id_reg_dst, cu_id_ALU_src, cu_id_pc_src, cu_id_mem_to_reg, cu_id_ALU_op})
        );

    // ============================================================
    // Stage Checker (for simulation/debug only)
    // ============================================================
    reg [31:0] if_stage_instr;
    reg [31:0] id_stage_instr;
    reg [31:0] ex_stage_instr;
    reg [31:0] mem_stage_instr;
    reg [31:0] wb_stage_instr;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            if_stage_instr  <= 32'd0;
            id_stage_instr  <= 32'd0;
            ex_stage_instr  <= 32'd0;
            mem_stage_instr <= 32'd0;
            wb_stage_instr  <= 32'd0;
        end else begin
            if_stage_instr  <= if_instruction;       // IF  — raw instruction from memory
            id_stage_instr  <= id_instruction;       // ID  — after IF/ID register
            ex_stage_instr  <= id_stage_instr;       // EX  — after ID/EX register
            mem_stage_instr <= ex_stage_instr;       // MEM — after EX/MEM register
            wb_stage_instr  <= mem_stage_instr;      // WB  — after MEM/WB register
        end
    end

    // Instruction decoder for waveform display
    wire [5:0] if_op  = if_stage_instr[31:26];
    wire [5:0] id_op  = id_stage_instr[31:26];
    wire [5:0] ex_op  = ex_stage_instr[31:26];
    wire [5:0] mem_op = mem_stage_instr[31:26];
    wire [5:0] wb_op  = wb_stage_instr[31:26];
endmodule