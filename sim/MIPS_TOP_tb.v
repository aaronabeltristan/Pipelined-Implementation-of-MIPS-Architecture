module MIPS_TOP_tb;

    reg clk, rst;
    reg [31:0] input_port;
    wire [31:0] output_port;
    MIPS_TOP dut (
        .clk(clk),
        .rst(rst),
        .input_port(output_port),
        .output_port(output_port)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk; // 10ns clock period
    end

    // Test sequence
    initial begin
        // Initialize reset
        rst = 1;
        input_port = 32'hDEAD_BEEF;
        #10; // Hold reset for 10ns
        rst = 0;

        // Wait for some time to let the CPU execute instructions
        #200;

        // Finish simulation
        $finish;
    end
    
endmodule