module register_file (
    input wire clk,
    input wire rst,
    input wire reg_write,
    input wire [4:0] read_reg1,
    input wire [4:0] read_reg2,
    input wire [4:0] write_reg,
    input wire [31:0] write_data,
    output wire [31:0] read_data1,
    output wire [31:0] read_data2
);
    reg [31:0] registers [0:31];
    integer i;
    
    // Read ports (combinational)
    // Forwarding logic for read_data1  
    assign read_data1 = (reg_write && write_reg != 0 && write_reg == read_reg1) 
                    ? write_data 
                    : registers[read_reg1];

    // Forwarding logic for read_data2
    assign read_data2 = (reg_write && write_reg != 0 && write_reg == read_reg2) 
                    ? write_data 
                    : registers[read_reg2];

    // Write port (synchronous)
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            // Reset all registers to 0
            for (i = 0; i < 32; i = i + 1) begin
                registers[i] <= 32'b0;
            end
        end else if (reg_write && write_reg != 5'b00000) begin
            // Write data to register file (except register 0)
            registers[write_reg] <= write_data;
        end
    end
endmodule