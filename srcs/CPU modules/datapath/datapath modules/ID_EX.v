module ID_EX (
    input wire clk,
    input wire rst,
    input wire id_ex_bubble,   // Only used for Load-Use Hazard stalls

    // Control Signals
    input wire [1:0] cu_id_ALU_src,
    input wire [3:0] ru_id_alu_ctrl,
    input wire       cu_id_mem_read,
    input wire       cu_id_mem_write,
    input wire       cu_id_reg_write,
    input wire [1:0] cu_id_mem_to_reg,

    // Datapath
    input wire [31:0] id_data1,
    input wire [31:0] id_data2,
    input wire [31:0] id_signed_imm,
    input wire [31:0] id_zero_imm,
    input wire [31:0] id_upper_imm,
    input wire [4:0]  id_shamt,
    input wire [31:0] id_pc_plus4,
    input wire [4:0]  id_rs, id_rt, id_rd,
    input wire [4:0]  id_write_reg,

    // Outputs to EX
    output reg [31:0] ex_data1, ex_data2, ex_signed_imm, ex_zero_imm, ex_upper_imm, ex_pc_plus4,
    output reg [4:0]  ex_shamt, ex_rs, ex_rt, ex_rd, ex_write_reg,
    output reg        cu_ex_mem_read, cu_ex_mem_write, cu_ex_reg_write,
    output reg [1:0]  cu_ex_ALU_src, cu_ex_mem_to_reg,
    output reg [3:0]  ru_ex_alu_ctrl
);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            // Injecting a NOP into the EX stage
            ex_data1         <= 32'd0;
            ex_data2         <= 32'd0;
            ex_signed_imm    <= 32'd0;
            ex_zero_imm      <= 32'd0;
            ex_upper_imm     <= 32'd0;
            ex_pc_plus4      <= 32'd0;
            ex_shamt         <= 5'd0;
            ex_rs            <= 5'd0;
            ex_rt            <= 5'd0;
            ex_rd            <= 5'd0;
            ex_write_reg     <= 5'd0;

            cu_ex_ALU_src    <= 2'b00;
            cu_ex_mem_read   <= 1'b0;
            cu_ex_mem_write  <= 1'b0;
            cu_ex_reg_write  <= 1'b0;
            cu_ex_mem_to_reg <= 2'b00;
            ru_ex_alu_ctrl   <= 4'b0000;

        end else if (id_ex_bubble) begin
            cu_ex_ALU_src    <= 2'b00;
            cu_ex_mem_read   <= 1'b0;
            cu_ex_mem_write  <= 1'b0;
            cu_ex_reg_write  <= 1'b0;
            cu_ex_mem_to_reg <= 2'b00;
            ru_ex_alu_ctrl   <= 4'b0000;

        end else begin
            ex_data1         <= id_data1;
            ex_data2         <= id_data2;
            ex_signed_imm    <= id_signed_imm;
            ex_zero_imm      <= id_zero_imm;
            ex_upper_imm     <= id_upper_imm;
            ex_pc_plus4      <= id_pc_plus4;
            ex_shamt         <= id_shamt;
            ex_rs            <= id_rs;
            ex_rt            <= id_rt;
            ex_rd            <= id_rd;
            ex_write_reg     <= id_write_reg;

            cu_ex_ALU_src    <= cu_id_ALU_src;
            cu_ex_mem_read   <= cu_id_mem_read;
            cu_ex_mem_write  <= cu_id_mem_write;
            cu_ex_reg_write  <= cu_id_reg_write;
            cu_ex_mem_to_reg <= cu_id_mem_to_reg;
            ru_ex_alu_ctrl   <= ru_id_alu_ctrl;
        end
    end
endmodule