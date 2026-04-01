module forwarding_unit (
    // ID Stage Inputs (for Branch Hazards)
    input [4:0] id_rs,
    input [4:0] id_rt,
    
    // EX Stage Inputs (for ALU Hazards)
    input [4:0] ex_rs,
    input [4:0] ex_rt,
    input wire ru_ex_lo_write,
    input wire ru_ex_hi_write,

    // MEM Stage Inputs
    input [4:0] M_write_reg,
    input M_reg_write,
    input wire ru_mem_lo_write,
    input wire ru_mem_hi_write,

    // WB Stage Inputs
    input [4:0] W_write_reg,
    input W_reg_write,
    input wire ru_wb_lo_write,
    input wire ru_wb_hi_write,

    // Outputs
    output reg [1:0] E_forward_a,   
    output reg [1:0] E_forward_b,    
    output reg [1:0] D_forward_a, 
    output reg [1:0] D_forward_b,
    output reg [1:0] D_forward_hi,
    output reg [1:0] D_forward_lo  
);

    always @(*) begin
        // --- EX Stage: Forward A (ALU Input A) ---
        /*
        If memory-stage reg_write is high, memory-stage write register is not $zero,
        and memory-stage write register is equal to the source register in execute stage.
        The result currently in the MEM stage is forwarded to the ALU input.
        */
        if (M_reg_write && (M_write_reg != 5'd0) && (M_write_reg == ex_rs))
            E_forward_a = 2'b10;
        /*
        If writeback-stage reg_write is high, writeback-stage write register is not $zero,
        and writeback-stage write register is equal to the source register in execute stage.
        The result currently being written back is forwarded to the ALU input.
        */
        else if (W_reg_write && (W_write_reg != 5'd0) && (W_write_reg == ex_rs))
            E_forward_a = 2'b01;
        else 
            E_forward_a = 2'b00;

        // --- EX Stage: Forward B (ALU Input B) ---
        /*
        Same logic as Forward A, but checking the second source register (rt) 
        used by the ALU in the execute stage.
        */
        if (M_reg_write && (M_write_reg != 5'd0) && (M_write_reg == ex_rt))
            E_forward_b = 2'b10;
        else if (W_reg_write && (W_write_reg != 5'd0) && (W_write_reg == ex_rt))
            E_forward_b = 2'b01;
        else 
            E_forward_b = 2'b00;

        // --- ID Stage: Forward A (Branch Comparator / JR) ---
        /*
        If an instruction in the MEM stage is writing to a register needed 
        by a branch or jump-register instruction in the Decode stage, 
        we forward the value to resolve the control flow early.
        */
        if (M_reg_write && (M_write_reg != 5'd0) && (M_write_reg == id_rs))
            D_forward_a = 2'b10;
        else if (W_reg_write && (W_write_reg != 5'd0) && (W_write_reg == id_rs))
            D_forward_a = 2'b01;
        else 
            D_forward_a = 2'b00;

        // --- ID Stage: Forward B (Branch Comparator) ---
        /*
        Same logic as ID Forward A, checking if the second register in a 
        branch comparison (rt) needs to be forwarded from MEM or WB stages.
        */
        if (M_reg_write && (M_write_reg != 5'd0) && (M_write_reg == id_rt))
            D_forward_b = 2'b10;
        else if (W_reg_write && (W_write_reg != 5'd0) && (W_write_reg == id_rt))
            D_forward_b = 2'b01;
        else 
            D_forward_b = 2'b00;

        // --- ID Stage: Forward Hi (Forwarding for mflo and mfhi)
        /*
            The logic is when mfhi or mflo is still in the execute, memory, or writeback stage, 
            forward the result to the hi or lo mux for move from hi or lo to GPR.
        */
        if (ru_ex_hi_write)
            D_forward_hi = 2'b11; // Forward from EX stage result
        else if (ru_mem_hi_write)
            D_forward_hi = 2'b10; // Forward from MEM stage result
        else if (ru_wb_hi_write)
            D_forward_hi = 2'b01; // Forward from WB stage result
        else
            D_forward_hi = 2'b00; // Use value from the HI register file

        if (ru_ex_lo_write)
            D_forward_lo = 2'b11; // Forward from EX stage result
        else if (ru_mem_lo_write)
            D_forward_lo = 2'b10; // Forward from MEM stage result
        else if (ru_wb_lo_write)
            D_forward_lo = 2'b01; // Forward from WB stage result
        else
            D_forward_lo = 2'b00; // Use value from the LO register file
    end
endmodule