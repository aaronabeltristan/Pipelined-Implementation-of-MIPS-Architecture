module jump_addr_calc (
    input wire [25:0] addr26,
    input wire [3:0] upper4,
    output wire [31:0] jump_address
);
    assign jump_address = {upper4, addr26, 2'b00};
    
endmodule