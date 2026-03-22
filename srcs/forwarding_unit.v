module forwarding_unit (
    input [4:0] id_ex_rs,
    input [4:0] id_ex_rt,
    input [4:0] ex_mem_rd,
    input ex_mem_reg_write,
    input [4:0] mem_wb_rd,
    input mem_wb_reg_write,
    output reg [1:0] forward_a,
    output reg [1:0] forward_b
);
    always @(*) begin
        // Default forwarding is no forwarding (00)
        forward_a = 2'b00;
        forward_b = 2'b00;

        // Check for EX/MEM hazard for source A
        if (ex_mem_reg_write && (ex_mem_rd != 0) && (ex_mem_rd == id_ex_rs)) begin
            forward_a = 2'b10; // Forward from EX/MEM
        end
        // Check for MEM/WB hazard for source A
        else if (mem_wb_reg_write && (mem_wb_rd != 0) && (mem_wb_rd == id_ex_rs)) begin
            forward_a = 2'b01; // Forward from MEM/WB
        end

        // Check for EX/MEM hazard for source B
        if (ex_mem_reg_write && (ex_mem_rd != 0) && (ex_mem_rd == id_ex_rt)) begin
            forward_b = 2'b10; // Forward from EX/MEM
        end
        // Check for MEM/WB hazard for source B
        else if (mem_wb_reg_write && (mem_wb_rd != 0) && (mem_wb_rd == id_ex_rt)) begin
            forward_b = 2'b01; // Forward from MEM/WB
        end
    end
    
endmodule