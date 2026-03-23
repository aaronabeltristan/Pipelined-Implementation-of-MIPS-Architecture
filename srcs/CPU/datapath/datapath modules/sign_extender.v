module sign_extender (
    input wire [15:0] input_data,
    output wire [31:0] output_data
);
    assign output_data = {{16{input_data[15]}}, input_data}; // Sign-extend by replicating the sign bit
endmodule