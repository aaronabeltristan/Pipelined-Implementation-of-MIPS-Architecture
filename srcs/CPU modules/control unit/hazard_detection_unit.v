module hazard_detection_unit (
    input wire [4:0] D_rs, D_rt,
    input wire [4:0] E_rt,
    input wire [4:0] E_write_reg,
    input wire E_mem_read,
    input wire E_reg_write,
    input wire [4:0] M_write_reg,
    input wire M_mem_read,
    input wire M_reg_write,
    input wire branch_in_decode,
    input wire jr_in_decode,

    // MDU
    input wire mdu_busy,

    // Cache
    input wire icache_stall, dcache_stall,

    // HI/LO hazard signals
    input wire D_mflo, D_mfhi,
    input wire E_mflo, E_mfhi,
    input wire E_hi_write, E_lo_write,
    input wire M_hi_write, M_lo_write,
    input wire W_hi_write, W_lo_write,

    output reg pc_write,
    output reg if_id_write,
    output reg id_ex_bubble,    // Clears EX  — Load-Use / Branch / HI-LO hazards
    output reg id_ex_stall,      // Freezes EX — MDU multi-cycle stall
    output reg ex_mem_stall

);

    always @(*) begin
        // Default: No stall
        pc_write     = 1'b1;
        if_id_write  = 1'b1;
        id_ex_bubble = 1'b0;
        id_ex_stall  = 1'b0;
        ex_mem_stall = 1'b0;

        // 0. Cache Stall (Highest Priority)
        if (dcache_stall) begin
            pc_write     = 1'b0; // Freeze PC
            if_id_write  = 1'b0; // Freeze IF/ID
            id_ex_stall  = 1'b1; 
            ex_mem_stall = 1'b1;
        end

        else if (icache_stall) begin
            pc_write     = 1'b0;
            if_id_write  = 1'b0;
            id_ex_bubble = 1'b1;
        end

        // 1. Load-Use Hazard
        else if (E_mem_read && ((E_rt == D_rs) || (E_rt == D_rt))) begin
            pc_write     = 1'b0;
            if_id_write  = 1'b0;
            id_ex_bubble = 1'b1;    // clear EX
        end

        // 2. Branch-ALU Hazard
        else if ((branch_in_decode || jr_in_decode) && E_reg_write &&
                ((E_write_reg == D_rs) || (E_write_reg == D_rt))) begin
            pc_write     = 1'b0;
            if_id_write  = 1'b0;
            id_ex_bubble = 1'b1;    // clear EX
        end

        // 3. Branch-Load Hazard
        else if (branch_in_decode && M_mem_read &&
                ((M_write_reg == D_rs) || (M_write_reg == D_rt))) begin
            pc_write     = 1'b0;
            if_id_write  = 1'b0;
            id_ex_bubble = 1'b1;    // clear EX
        end

        // 4. MDU Multi-Cycle Stall
        // FREEZE EX — do NOT bubble, or E_mul/E_div get cleared
        // and the MDU restarts forever
        else if (mdu_busy) begin
            pc_write     = 1'b0;
            if_id_write  = 1'b0;
            id_ex_stall  = 1'b1;    // freeze EX — keep E_mul/E_div alive
        end

    end
endmodule