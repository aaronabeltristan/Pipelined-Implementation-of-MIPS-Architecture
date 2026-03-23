module ID_EX_tb;
    reg clk;
    reg rst;

    // Control signals driven by a simple decoder in the testbench
    reg cu_id_ALU_src;
    reg [1:0] cu_id_ALU_op;
    reg cu_id_mem_read;
    reg cu_id_mem_write;
    reg cu_id_branch;
    reg cu_id_reg_write;
    reg cu_id_mem_to_reg;

    // Wires from IF/ID stage
    wire [31:0] id_pc_plus4;
    wire [31:0] id_instruction;

    // datapath related wires (fed into ID/EX)
    wire [31:0] id_data1;
    wire [31:0] id_data2;
    wire [31:0] id_immediate;
    wire [4:0] id_rs;
    wire [4:0] id_rt;
    wire [4:0] id_rd;
    wire [5:0] id_funct;

    // datapath outputs to EX stage
    wire [31:0] ex_data1;
    wire [31:0] ex_data2;
    wire [4:0] ex_rs;
    wire [4:0] ex_rt;
    wire [4:0] ex_rd;
    wire [5:0] ex_funct;
    wire [31:0] ex_immediate;
    wire [31:0] ex_pc_plus4;

    // control signal outputs to EX stage
    wire cu_ex_ALU_src;
    wire [1:0] cu_ex_ALU_op;
    wire cu_ex_mem_read;
    wire cu_ex_mem_write;
    wire cu_ex_branch;
    wire cu_ex_reg_write;
    wire cu_ex_mem_to_reg;

    // Simple program counter + adder + instruction memory + IF/ID chain
    wire [31:0] pc;
    wire [31:0] next_pc;
    wire [31:0] if_instruction;

    adder add_pc(.a(pc), .b(32'd4), .sum(next_pc));
    program_counter pc0(.clk(clk), .rst(rst), .pc_write(1'b1), .next_pc(next_pc), .pc(pc));
    instruction_memory imem(.address(pc), .instruction(if_instruction));
    IF_ID if_id0(.clk(clk), .rst(rst), .if_id_write(1'b1), .if_pc_plus4(next_pc), .if_instruction(if_instruction), .id_pc_plus4(id_pc_plus4), .id_instruction(id_instruction));

    // Sign extender and register file
    sign_extender se0(.input_data(id_instruction[15:0]), .output_data(id_immediate));
    register_file rf0(.clk(clk), .rst(rst), .reg_write(1'b0), .read_reg1(id_instruction[25:21]), .read_reg2(id_instruction[20:16]), .write_reg(5'd0), .write_data(32'd0), .read_data1(id_data1), .read_data2(id_data2));

    // Map register/field wires
    assign id_rs = id_instruction[25:21];
    assign id_rt = id_instruction[20:16];
    assign id_rd = id_instruction[15:11];
    assign id_funct = id_instruction[5:0];

    // Instantiate the ID/EX pipeline register
    ID_EX id_ex0 (
        .clk(clk),
        .rst(rst),
        .cu_id_ALU_src(cu_id_ALU_src),
        .cu_id_ALU_op(cu_id_ALU_op),
        .cu_id_mem_read(cu_id_mem_read),
        .cu_id_mem_write(cu_id_mem_write),
        .cu_id_branch(cu_id_branch),
        .cu_id_reg_write(cu_id_reg_write),
        .cu_id_mem_to_reg(cu_id_mem_to_reg),
        .id_data1(id_data1),
        .id_data2(id_data2),
        .id_immediate(id_immediate),
        .id_rs(id_rs),
        .id_rt(id_rt),
        .id_rd(id_rd),
        .id_funct(id_funct),
        .id_pc_plus4(id_pc_plus4),
        .ex_data1(ex_data1),
        .ex_data2(ex_data2),
        .ex_rs(ex_rs),
        .ex_rt(ex_rt),
        .ex_rd(ex_rd),
        .ex_funct(ex_funct),
        .ex_immediate(ex_immediate),
        .ex_pc_plus4(ex_pc_plus4),
        .cu_ex_ALU_src(cu_ex_ALU_src),
        .cu_ex_ALU_op(cu_ex_ALU_op),
        .cu_ex_mem_read(cu_ex_mem_read),
        .cu_ex_mem_write(cu_ex_mem_write),
        .cu_ex_branch(cu_ex_branch),
        .cu_ex_reg_write(cu_ex_reg_write),
        .cu_ex_mem_to_reg(cu_ex_mem_to_reg)
    );

    // Simple control decoder (testbench-level) based on opcode
    always @(*) begin
        // Default values
        cu_id_ALU_src = 1'b0;
        cu_id_ALU_op = 2'b00;
        cu_id_mem_read = 1'b0;
        cu_id_mem_write = 1'b0;
        cu_id_branch = 1'b0;
        cu_id_reg_write = 1'b0;
        cu_id_mem_to_reg = 1'b0;

        case (id_instruction[31:26])
            6'b000000: begin // R-type
                cu_id_reg_write = 1'b1;
                cu_id_ALU_src = 1'b0;
                cu_id_ALU_op = 2'b10;
            end
            6'b100011: begin // lw
                cu_id_reg_write = 1'b1;
                cu_id_ALU_src = 1'b1;
                cu_id_ALU_op = 2'b00;
                cu_id_mem_read = 1'b1;
                cu_id_mem_to_reg = 1'b1;
            end
            6'b101011: begin // sw
                cu_id_ALU_src = 1'b1;
                cu_id_ALU_op = 2'b00;
                cu_id_mem_write = 1'b1;
            end
            6'b001000: begin // addi
                cu_id_reg_write = 1'b1;
                cu_id_ALU_src = 1'b1;
                cu_id_ALU_op = 2'b00;
            end
            6'b000100: begin // beq
                cu_id_ALU_src = 1'b0;
                cu_id_ALU_op = 2'b01;
                cu_id_branch = 1'b1;
            end
            default: begin end
        endcase
    end

    // Clock generation
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // Test sequence and waveform
    initial begin
        $dumpfile("ID_EX_tb.vcd");
        $dumpvars(0, ID_EX_tb);

        rst = 1'b1;
        #20 rst = 1'b0; // release reset after two clock edges

        // Let simulation run for some cycles to observe pipeline latching
        #500;
        $finish;
    end

endmodule