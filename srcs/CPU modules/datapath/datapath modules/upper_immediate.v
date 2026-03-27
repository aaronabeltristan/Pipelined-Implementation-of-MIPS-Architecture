module upper_immediate (
    input wire [15:0] input_data,
    output wire [31:0] output_data
);
    assign output_data = {input_data, {16{1'b0}}};
    
endmodule