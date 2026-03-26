module forwarding_unit (
    input cu_mem_reg_write,
    input cu_wb_reg_write,
    input [4:0] ex_mem_write_reg,
    input [4:0] mem_wb_write_reg,
    input [4:0] id_ex_rs,
    input [4:0] id_ex_rt,
    output reg [1:0] forward_a,
    output reg [1:0] forward_b
);

    always @(*) begin
        // Default forwarding is no forwarding
        forward_a = 2'b00;
        forward_b = 2'b00;

        if (cu_mem_reg_write && (ex_mem_write_reg != 0) && (ex_mem_write_reg == id_ex_rs)) begin
            forward_a = 2'b10; // Forward from EX/MEM
        end else if (cu_wb_reg_write && (mem_wb_write_reg != 0) && (mem_wb_write_reg == id_ex_rs)) begin
            forward_a = 2'b01; // Forward from MEM/WB
        end

        if (cu_mem_reg_write && (ex_mem_write_reg != 0) && (ex_mem_write_reg == id_ex_rt)) begin
            forward_b = 2'b10; // Forward from EX/MEM
        end else if (cu_wb_reg_write && (mem_wb_write_reg != 0) && (mem_wb_write_reg == id_ex_rt)) begin
            forward_b = 2'b01; // Forward from MEM/WB
        end

    end
    
endmodule