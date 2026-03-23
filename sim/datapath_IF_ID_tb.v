module datapath_IF_ID_tb;
    reg clk;
    reg rst;
    reg [31:0] mem [0:4]; 
    wire [31:0] if_instruction; 
    wire [31:0] instr_address;
    
    // Fix: Removed the space in if_instruction
    assign if_instruction = mem[instr_address[9:2]];

    datapath dut (
        .clk(clk),
        .rst(rst),
        .reg_write(1'b0), 
        .reg_dst(1'b0),   
        .alu_src(1'b0),   
        .mem_to_reg(1'b0),
        .alu_op(2'b00),   
        .instr_address(instr_address),  
        .if_instruction(if_instruction), 
        .data_address(),   
        .write_data(),     
        .mem_data()        
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk; 
    end

    initial begin
        // Setup for Waveform Viewing (GTKWave)
        $dumpfile("mips_IF_ID_stage.vcd");
        $dumpvars(0, datapath_IF_ID_tb);

        // Monitoring the flow
        $monitor("Time: %0t | PC: %h | Instr In: %h", $time, instr_address, if_instruction);

        mem[0] = 32'h00001FF0; 
        mem[1] = 32'h12345678; 
        mem[2] = 32'h9abcdef0; 
        mem[3] = 32'hffffffff; 
        mem[4] = 32'h0000ffff; 

        rst = 1; 
        #10;
        rst = 0; 

        #100; // Increased time to see more cycles
        $finish;
    end
endmodule