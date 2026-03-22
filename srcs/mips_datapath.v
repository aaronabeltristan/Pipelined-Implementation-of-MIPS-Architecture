module mips_datapath (
    input clk,
    input rst,
    
    // ==================== IF Stage Inputs/Outputs ====================
    input [31:0] instruction,           // From instruction memory
    output [31:0] pc,                   // To instruction memory
    
    // ==================== MEM Stage Inputs/Outputs ====================
    input [31:0] mem_read_data,         // From data memory
    output [31:0] mem_addr,             // To data memory (ALU result)
    output [31:0] mem_write_data,       // To data memory
    output mem_read,                    // To data memory
    output mem_write                    // To data memory
);

    // ==================== Wire Declarations ====================
    
    // IF Stage Signals
    wire [31:0] next_pc;
    wire [31:0] pc_plus_4;
    wire pc_write;
    
    // IF/ID Buffer Signals
    wire [31:0] if_id_pc;
    wire [31:0] if_id_instruction;
    
    // ID Stage Signals
    wire [5:0] opcode;
    wire [4:0] rs;
    wire [4:0] rt;
    wire [4:0] rd;
    wire [5:0] funct;
    wire [15:0] immediate;
    wire [31:0] read_data1;
    wire [31:0] read_data2;
    wire [31:0] sign_extended_immediate;
    wire [31:0] zero_extended_immediate;
    
    // Control Signals (from Main Control Unit)
    wire [1:0] ALUOp;
    wire alu_src;
    wire reg_write_id;
    wire mem_read_id;
    wire mem_write_id;
    wire mem_to_reg_id;
    wire branch;
    wire jump;
    
    // ID/EX Buffer Signals
    wire [31:0] id_ex_pc;
    wire [31:0] id_ex_read_data1;
    wire [31:0] id_ex_read_data2;
    wire [31:0] id_ex_sign_extended_immediate;
    wire [4:0] id_ex_rs;
    wire [4:0] id_ex_rt;
    wire [4:0] id_ex_rd;
    wire [4:0] id_ex_shamt;
    wire [4:0] id_ex_alu_control;
    wire id_ex_alu_src;
    wire id_ex_mem_read;
    wire id_ex_mem_write;
    wire id_ex_reg_write;
    wire id_ex_mem_to_reg;
    
    // EX Stage Signals
    wire [4:0] rtype_alu_control;
    wire [31:0] alu_src_mux_out;
    wire [31:0] alu_result;
    wire alu_zero;
    wire alu_overflow;
    wire alu_carry;
    wire [4:0] write_register;
    
    // Forwarding Unit Signals
    wire [1:0] forward_a;
    wire [1:0] forward_b;
    wire [31:0] alu_input_a;
    wire [31:0] alu_input_b;
    
    // EX/MEM Buffer Signals
    wire [31:0] ex_mem_pc;
    wire [31:0] ex_mem_alu_result;
    wire [31:0] ex_mem_write_data;
    wire [4:0] ex_mem_write_register;
    wire ex_mem_mem_read;
    wire ex_mem_mem_write;
    wire ex_mem_reg_write;
    wire ex_mem_mem_to_reg;
    
    // MEM/WB Buffer Signals
    wire [31:0] mem_wb_alu_result;
    wire [31:0] mem_wb_mem_read_data;
    wire [4:0] mem_wb_write_register;
    wire mem_wb_reg_write;
    wire mem_wb_mem_to_reg;
    
    // WB Stage Signals
    wire [31:0] write_data;
    
    // ==================== Instruction Fetch (IF) Stage ====================
    
    // Program Counter
    program_counter pc_inst (
        .clk(clk),
        .rst(rst),
        .next_pc(next_pc),
        .pc_write(pc_write),
        .pc(pc)
    );
    
    // PC + 4 Adder
    adder #(.WIDTH(32)) pc_adder (
        .a(pc),
        .b(32'd4),
        .sum(pc_plus_4)
    );
    
    // IF/ID Pipeline Buffer
    IF_ID if_id_buffer (
        .clk(clk),
        .rst(rst),
        .pc_in(pc_plus_4),
        .instruction_in(instruction),
        .pc_out(if_id_pc),
        .instruction_out(if_id_instruction)
    );
    
    // ==================== Instruction Decode (ID) Stage ====================
    
    // Instruction Decomposition
    assign opcode = if_id_instruction[31:26];
    assign rs = if_id_instruction[25:21];
    assign rt = if_id_instruction[20:16];
    assign rd = if_id_instruction[15:11];
    assign funct = if_id_instruction[5:0];
    assign immediate = if_id_instruction[15:0];
    
    // Register File
    register_file regfile (
        .clk(clk),
        .rst(rst),
        .reg_write(mem_wb_reg_write),
        .read_register1(rs),
        .read_register2(rt),
        .write_register(mem_wb_write_register),
        .write_data(write_data),
        .read_data1(read_data1),
        .read_data2(read_data2)
    );
    
    // Sign Extender
    sign_extender sign_ext (
        .in(immediate),
        .out(sign_extended_immediate)
    );
    
    // ID/EX Pipeline Buffer
    ID_EX id_ex_buffer (
        .clk(clk),
        .rst(rst),
        .pc_in(if_id_pc),
        .read_data1_in(read_data1),
        .read_data2_in(read_data2),
        .sign_extended_immediate_in(sign_extended_immediate),
        .rs_in(rs),
        .rt_in(rt),
        .rd_in(rd),
        .shamt_in(if_id_instruction[10:6]),
        .alu_control_in(5'b00000),  // Placeholder: will be from main control unit
        .alu_src_in(alu_src),
        .mem_read_in(mem_read_id),
        .mem_write_in(mem_write_id),
        .reg_write_in(reg_write_id),
        .mem_to_reg_in(mem_to_reg_id),
        .pc_out(id_ex_pc),
        .read_data1_out(id_ex_read_data1),
        .read_data2_out(id_ex_read_data2),
        .sign_extended_immediate_out(id_ex_sign_extended_immediate),
        .rs_out(id_ex_rs),
        .rt_out(id_ex_rt),
        .rd_out(id_ex_rd),
        .shamt_out(id_ex_shamt),
        .alu_control_out(id_ex_alu_control),
        .alu_src_out(id_ex_alu_src),
        .mem_read_out(id_ex_mem_read),
        .mem_write_out(id_ex_mem_write),
        .reg_write_out(id_ex_reg_write),
        .mem_to_reg_out(id_ex_mem_to_reg)
    );
    
    // ==================== Execute (EX) Stage ====================
    
    // R-Type Control Unit (decodes funct to ALU control)
    rtype_control_unit rtype_ctrl (
        .ALUOp(ALUOp),
        .funct(funct),
        .alu_control(rtype_alu_control)
    );
    
    // Forwarding Unit
    forwarding_unit fwd_unit (
        .id_ex_rs(id_ex_rs),
        .id_ex_rt(id_ex_rt),
        .ex_mem_rd(ex_mem_write_register),
        .ex_mem_reg_write(ex_mem_reg_write),
        .mem_wb_rd(mem_wb_write_register),
        .mem_wb_reg_write(mem_wb_reg_write),
        .forward_a(forward_a),
        .forward_b(forward_b)
    );
    
    // Forwarding Mux A (selects ALU input A)
    mux4 #(.WIDTH(32)) forward_mux_a (
        .sel(forward_a),
        .in0(id_ex_read_data1),
        .in1(ex_mem_alu_result),
        .in2(write_data),
        .in3(32'b0),
        .out(alu_input_a)
    );
    
    // Forwarding Mux B (selects ALU input B before alu_src mux)
    mux4 #(.WIDTH(32)) forward_mux_b (
        .sel(forward_b),
        .in0(id_ex_read_data2),
        .in1(ex_mem_alu_result),
        .in2(write_data),
        .in3(32'b0),
        .out(alu_input_b)
    );
    
    // ALU Source Mux (selects between register and immediate)
    mux2 #(.WIDTH(32)) alu_src_mux (
        .isel(id_ex_alu_src),
        .in0(alu_input_b),
        .in1(id_ex_sign_extended_immediate),
        .out(alu_src_mux_out)
    );
    
    // ALU
    alu alu_inst (
        .a(alu_input_a),
        .b(alu_src_mux_out),
        .alu_control(id_ex_alu_control),
        .shamt(id_ex_shamt),
        .result(alu_result),
        .zero(alu_zero),
        .carry_out(alu_carry),
        .overflow(alu_overflow)
    );
    
    // Write Register Mux (selects between rt and rd)
    mux2 #(.WIDTH(5)) write_reg_mux (
        .isel(1'b0),  // Placeholder: should be controlled by instruction format
        .in0(id_ex_rt),
        .in1(id_ex_rd),
        .out(write_register)
    );
    
    // EX/MEM Pipeline Buffer
    EX_MEM ex_mem_buffer (
        .clk(clk),
        .rst(rst),
        .pc_in(id_ex_pc),
        .alu_result_in(alu_result),
        .write_data_in(alu_input_b),
        .write_register_in(write_register),
        .mem_read_in(id_ex_mem_read),
        .mem_write_in(id_ex_mem_write),
        .reg_write_in(id_ex_reg_write),
        .mem_to_reg_in(id_ex_mem_to_reg),
        .pc_out(ex_mem_pc),
        .alu_result_out(ex_mem_alu_result),
        .write_data_out(ex_mem_write_data),
        .write_register_out(ex_mem_write_register),
        .mem_read_out(ex_mem_mem_read),
        .mem_write_out(ex_mem_mem_write),
        .reg_write_out(ex_mem_reg_write),
        .mem_to_reg_out(ex_mem_mem_to_reg)
    );
    
    // ==================== Memory (MEM) Stage ====================
    
    // Memory control and address outputs
    assign mem_addr = ex_mem_alu_result;        // Address for data memory
    assign mem_write_data = ex_mem_write_data;  // Data to write to memory
    assign mem_read = ex_mem_mem_read;          // Read enable
    assign mem_write = ex_mem_mem_write;        // Write enable
    
    // MEM/WB Pipeline Buffer
    MEM_WB mem_wb_buffer (
        .clk(clk),
        .rst(rst),
        .alu_result_in(ex_mem_alu_result),
        .mem_read_data_in(mem_read_data),
        .write_register_in(ex_mem_write_register),
        .reg_write_in(ex_mem_reg_write),
        .mem_to_reg_in(ex_mem_mem_to_reg),
        .alu_result_out(mem_wb_alu_result),
        .mem_read_data_out(mem_wb_mem_read_data),
        .write_register_out(mem_wb_write_register),
        .reg_write_out(mem_wb_reg_write),
        .mem_to_reg_out(mem_wb_mem_to_reg)
    );
    
    // ==================== Write-Back (WB) Stage ====================
    
    // Write-Back Mux (selects between memory data and ALU result)
    mux2 #(.WIDTH(32)) wb_mux (
        .isel(mem_wb_mem_to_reg),
        .in0(mem_wb_alu_result),
        .in1(mem_wb_mem_read_data),
        .out(write_data)
    );
    
    // PC Source Mux (selects between PC+4 and branch target)
    // Placeholder for branch logic
    assign next_pc = pc_plus_4;
    assign pc_write = 1'b1;  // Always write PC (no stalls in basic version)
    
    // Default control signal assignments (to be replaced by actual control unit)
    assign ALUOp = 2'b10;          // R-type
    assign alu_src = 1'b0;         // Register source
    assign reg_write_id = 1'b1;    // Enable write
    assign mem_read_id = 1'b0;     // No memory read
    assign mem_write_id = 1'b0;    // No memory write
    assign mem_to_reg_id = 1'b0;   // ALU to register
    assign branch = 1'b0;          // No branch
    assign jump = 1'b0;            // No jump

endmodule
