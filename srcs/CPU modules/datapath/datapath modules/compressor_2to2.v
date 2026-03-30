module compressor_2to2(
    input [63:0] a,
    input [63:0] b,
    output [63:0] sum,
    output [63:0] carry
    );
    
    assign sum = a ^ b;
    assign carry = (a & b) << 1;
    
endmodule
