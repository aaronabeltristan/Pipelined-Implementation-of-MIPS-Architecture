module ID_EX (
    input wire clk,
    input wire rst,
    input wire id_ex_bubble,   // Clears EX — Load-Use / Branch hazards
    input wire id_ex_stall,    // Freezes EX — MDU multi-cycle stall

    // CU Control Signals
    input wire [1:0] cu_id_ALU_src,
    input wire       cu_id_mem_read,
    input wire       cu_id_mem_write,
    input wire       cu_id_reg_write,
    input wire [1:0] cu_id_mem_to_reg,

    // RU Control Signals
    input wire [3:0] ru_id_alu_ctrl,
    input wire       ru_id_mul,
    input wire       ru_id_div,
    input wire       ru_id_is_signed,
    input wire       ru_id_mflo,
    input wire       ru_id_mfhi,
    input wire       ru_id_mtlo,
    input wire       ru_id_mthi,
    input wire       ru_id_hi_write,
    input wire       ru_id_lo_write,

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
    input wire [31:0] id_hi_lo,

    // Outputs to EX
    output reg [31:0] ex_data1, ex_data2, ex_signed_imm, ex_zero_imm, ex_upper_imm, ex_pc_plus4, ex_hi_lo,
    output reg [4:0]  ex_shamt, ex_rs, ex_rt, ex_rd, ex_write_reg,
    output reg        cu_ex_mem_read, cu_ex_mem_write, cu_ex_reg_write,
    output reg [1:0]  cu_ex_ALU_src, cu_ex_mem_to_reg,

    // RU Control Signals
    output reg [3:0] ru_ex_alu_ctrl,
    output reg       ru_ex_mul,
    output reg       ru_ex_div,
    output reg       ru_ex_is_signed,
    output reg       ru_ex_mflo,
    output reg       ru_ex_mfhi,
    output reg       ru_ex_mtlo,
    output reg       ru_ex_mthi,
    output reg       ru_ex_hi_write,
    output reg       ru_ex_lo_write
);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            ex_data1         <= 32'd0;
            ex_data2         <= 32'd0;
            ex_signed_imm    <= 32'd0;
            ex_zero_imm      <= 32'd0;
            ex_upper_imm     <= 32'd0;
            ex_pc_plus4      <= 32'd0;
            ex_hi_lo         <= 32'd0;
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
            ru_ex_mul        <= 1'b0;
            ru_ex_div        <= 1'b0;
            ru_ex_is_signed  <= 1'b0;
            ru_ex_mflo       <= 1'b0;
            ru_ex_mfhi       <= 1'b0;
            ru_ex_mtlo       <= 1'b0;
            ru_ex_mthi       <= 1'b0;
            ru_ex_hi_write   <= 1'b0;
            ru_ex_lo_write   <= 1'b0;

        end else if (id_ex_bubble) begin
            // Clear only control signals — insert NOP into EX
            // Bubble takes priority over stall
            cu_ex_ALU_src    <= 2'b00;
            cu_ex_mem_read   <= 1'b0;
            cu_ex_mem_write  <= 1'b0;
            cu_ex_reg_write  <= 1'b0;
            cu_ex_mem_to_reg <= 2'b00;
            ru_ex_alu_ctrl   <= 4'b0000;
            ru_ex_mul        <= 1'b0;
            ru_ex_div        <= 1'b0;
            ru_ex_is_signed  <= 1'b0;
            ru_ex_mflo       <= 1'b0;
            ru_ex_mfhi       <= 1'b0;
            ru_ex_mtlo       <= 1'b0;
            ru_ex_mthi       <= 1'b0;
            ru_ex_hi_write   <= 1'b0;
            ru_ex_lo_write   <= 1'b0;

        end else if (id_ex_stall) begin
            
        end else begin
            // Normal advance
            ex_data1         <= id_data1;
            ex_data2         <= id_data2;
            ex_signed_imm    <= id_signed_imm;
            ex_zero_imm      <= id_zero_imm;
            ex_upper_imm     <= id_upper_imm;
            ex_pc_plus4      <= id_pc_plus4;
            ex_hi_lo         <= id_hi_lo;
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
            ru_ex_mul        <= ru_id_mul;
            ru_ex_div        <= ru_id_div;
            ru_ex_is_signed  <= ru_id_is_signed;
            ru_ex_mflo       <= ru_id_mflo;
            ru_ex_mfhi       <= ru_id_mfhi;
            ru_ex_mtlo       <= ru_id_mtlo;
            ru_ex_mthi       <= ru_id_mthi;
            ru_ex_hi_write   <= ru_id_hi_write;
            ru_ex_lo_write   <= ru_id_lo_write;
        end
    end
endmodule