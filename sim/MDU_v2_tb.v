`timescale 1ns / 1ps

module MDU_v2_tb;

    // Inputs
    reg clk;
    reg rst;
    reg [31:0] rs;
    reg [31:0] rt;
    reg signed_mode;
    reg start_mul;
    reg start_div;

    // Outputs
    wire [63:0] result;
    wire busy;

    // Instantiate the Unit Under Test (UUT)
    MDU_v2 uut (
        .clk(clk), 
        .rst(rst), 
        .rs(rs), 
        .rt(rt), 
        .signed_mode(signed_mode), 
        .start_mul(start_mul), 
        .start_div(start_div), 
        .result(result), 
        .busy(busy)
    );

    // Clock generation (100MHz)
    initial clk = 0;
    always #5 clk = ~clk;

    // Task for Division
    task test_div(input [31:0] a, input [31:0] b, input s_mode);
        begin
            @(negedge clk);
            rs = a;
            rt = b;
            signed_mode = s_mode;
            start_div = 1;
            @(negedge clk);
            start_div = 0;
            
            // Wait for completion
            wait(busy == 1);
            wait(busy == 0);
            
            $display("DIV: %d / %d | Result: %h | Quot: %d Rem: %d", 
                      $signed(a), $signed(b), result, $signed(result[31:0]), $signed(result[63:32]));
            #20;
        end
    endtask

    // Task for Multiplication
    task test_mul(input [31:0] a, input [31:0] b, input s_mode);
        begin
            @(negedge clk);
            rs = a;
            rt = b;
            signed_mode = s_mode;
            start_mul = 1;
            @(negedge clk);
            start_mul = 0;
            
            wait(busy == 1);
            wait(busy == 0);
            
            $display("MUL: %d * %d | Result: %d", $signed(a), $signed(b), $signed(result));
            #20;
        end
    endtask

    initial begin
        // Initialize Inputs
        rst = 1;
        rs = 0;
        rt = 0;
        signed_mode = 0;
        start_mul = 0;
        start_div = 0;

        // Reset Sequence
        #25 rst = 0;
        #20;

        $display("--- Starting MDU Tests ---");

        // Test Case 1: Simple Division (8 / 2)
        test_div(32'd8, 32'd2, 0);

        // Test Case 2: Signed Division (-10 / 3)
        // Expected: Quot = -3, Rem = -1
        test_div(32'hFFFFFFF6, 32'd3, 1);

        // Test Case 3: Larger Numbers (1000 / 7)
        test_div(32'd1000, 32'd7, 0);

        // Test Case 4: Multiplication (15 * 4)
        test_mul(32'd15, 32'd4, 1);

        // Test Case 5: Divide by Zero Check
        test_div(32'd50, 32'd0, 0);

        $display("--- Tests Completed ---");
        $finish;
    end
      
endmodule