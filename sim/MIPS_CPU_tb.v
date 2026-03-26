`timescale 1ns / 1ps

module MIPS_CPU_tb();

    // Inputs to CPU
    reg clk;
    reg rst;
    reg [31:0] instr_data;
    wire [31:0] data_read_data;

    // Outputs from CPU
    wire [31:0] instr_address;
    wire [31:0] data_address;
    wire [31:0] data_write_data;
    wire data_mem_write;
    wire data_mem_read;

    // Instantiate the CPU
    MIPS_CPU dut (
        .clk(clk),
        .rst(rst),
        .instr_address(instr_address),
        .instr_data(instr_data),
        .data_address(data_address),
        .data_write_data(data_write_data),
        .data_mem_write(data_mem_write),
        .data_mem_read(data_mem_read),
        .data_read_data(data_read_data)
    );

    // Simple Behavioral Instruction Memory (Mock ROM)
    // In a real project, use $readmemh("program.hex", instr_mem);
    reg [31:0] instr_mem [0:63]; 
    always @(*) begin
        // Address is byte-addressed, so we shift right by 2 for word-indexing
        instr_data = instr_mem[instr_address[7:2]];
    end

    // Simple Behavioral Data Memory (Mock RAM)
    reg [31:0] data_mem [0:63];
    always @(posedge clk) begin
        if (data_mem_write) begin
            data_mem[data_address[7:2]] <= data_write_data;
        end
    end
    assign data_read_data = data_mem[data_address[7:2]];

    // Clock Generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk; // 100MHz clock
    end

    // Test Sequence
    initial begin
        // addi $t0, $zero, 10  ? rt=8  (01000)
        // addi $t1, $zero, 20  ? rt=9  (01001)
        // add  $t2, $t0, $t1   ? rs=8, rt=9, rd=10
        // sw   $t2, 4($zero)   ? rt=10 (01010)
        
        instr_mem[0] = 32'h2008000a; // addi $t0, $zero, 10
        instr_mem[1] = 32'h20090014; // addi $t1, $zero, 20
        instr_mem[2] = 32'h01095020; // add  $t2, $t0, $t1
        instr_mem[3] = 32'hac0a0004; // sw   $t2, 4($zero)
        instr_mem[4] = 32'h00000000;
        instr_mem[5] = 32'h00000000;
        instr_mem[6] = 32'h00000000;
        instr_mem[7] = 32'h00000000;

        // 2. Apply Reset
        rst = 1;
        #10;
        rst = 0;

        // 3. Wait for the pipeline to finish
        // Since it's 5 stages, the 'sw' will hit memory around cycle 8-9
        #200;

        // 4. Check if Data Memory at address 4 has the value 30 (10 + 20)
        if (data_mem[1] === 32'd30) begin
            $display("SUCCESS: 10 + 20 = 30 stored in memory.");
        end else begin
            $display("FAILURE: Expected 30, got %d", data_mem[1]);
        end

        $finish;
    end

    // Waveform monitoring
    initial begin
        $dumpfile("cpu_sim.vcd");
        $dumpvars(0, MIPS_CPU_tb);
    end

    task print_stages;
        input [31:0] if_i, id_i, ex_i, mem_i, wb_i;
        begin
            $display("Cycle %0t", $time);
            $display("  IF  : %h  %s", if_i,  decode(if_i));
            $display("  ID  : %h  %s", id_i,  decode(id_i));
            $display("  EX  : %h  %s", ex_i,  decode(ex_i));
            $display("  MEM : %h  %s", mem_i, decode(mem_i));
            $display("  WB  : %h  %s", wb_i,  decode(wb_i));
            $display("----------------------------");
        end
    endtask
    
    function [63:0] decode;
        input [31:0] instr;
        case (instr[31:26])
            6'b000000: decode = "R-type ";
            6'b001000: decode = "addi   ";
            6'b100011: decode = "lw     ";
            6'b101011: decode = "sw     ";
            6'b000100: decode = "beq    ";
            32'd0:     decode = "NOP    ";
            default:   decode = "unknown";
        endcase
    endfunction

    always @(posedge clk) begin
        print_stages(
            dut.datapath.if_stage_instr,
            dut.datapath.id_stage_instr,
            dut.datapath.ex_stage_instr,
            dut.datapath.mem_stage_instr,
            dut.datapath.wb_stage_instr
        );
        $display("  ex_rs=%0d ex_rt=%0d", 
            dut.datapath.ex_rs, 
            dut.datapath.ex_rt);
        $display("  mem_write_reg=%0d wb_write_reg=%0d", 
            dut.datapath.mem_write_reg, 
            dut.datapath.wb_write_reg);
        $display("  cu_mem_reg_write=%0d cu_wb_reg_write=%0d", 
            dut.datapath.cu_mem_reg_write, 
            dut.datapath.cu_wb_reg_write);
        $display("  forward_a=%0d forward_b=%0d", 
            dut.datapath.forward_a, 
            dut.datapath.forward_b);
        $display("  alu_src_a=%0d alu_fwd_b=%0d alu_result=%0d", 
            dut.datapath.alu_src_a, 
            dut.datapath.alu_fwd_b,
            dut.datapath.alu_result);
        $display("  read_data1=%0d read_data2=%0d",
            dut.datapath.read_data1,
            dut.datapath.read_data2);
        $display("  wb_write_data=%0d wb_write_reg=%0d cu_wb_reg_write=%0d",
            dut.datapath.wb_write_data,
            dut.datapath.wb_write_reg,
            dut.datapath.cu_wb_reg_write);
        $display("----------------------------");
    end

endmodule