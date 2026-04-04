// hazard_detection_unit
// This module detects pipeline hazards and generates stall or bubble signals
// It ensures correct execution by preventing data hazards, control hazards,
// multi cycle execution conflicts, and cache related stalls

// Inputs from Decode Stage
// D_rs, D_rt - source register indices in decode stage

// Inputs from Execute Stage
// E_rt - target register for load instructions
// E_write_reg - destination register in execute stage
// E_mem_read - indicates a load instruction in execute stage
// E_reg_write - indicates register write in execute stage

// Inputs from Memory Stage
// M_write_reg - destination register in memory stage
// M_mem_read - indicates a load instruction in memory stage
// M_reg_write - indicates register write in memory stage

// Control Hazard Inputs
// branch_in_decode - branch instruction in decode stage
// jr_in_decode - jump register instruction in decode stage

// Multiply Divide Unit
// mdu_busy - indicates that multiply or divide unit is still computing

// Cache Stall Inputs
// icache_stall - instruction cache stall signal
// dcache_stall - data cache stall signal

// HI LO Hazard Signals
// D_mflo, D_mfhi - move from HI or LO in decode stage
// E_mflo, E_mfhi - move from HI or LO in execute stage
// E_hi_write, E_lo_write - HI or LO write in execute stage
// M_hi_write, M_lo_write - HI or LO write in memory stage
// W_hi_write, W_lo_write - HI or LO write in writeback stage

// Outputs to Control the Pipeline
// pc_write - enables or disables program counter update
// if_id_write - enables or disables IF ID pipeline register
// id_ex_bubble - inserts a bubble into execute stage
// id_ex_stall - freezes execute stage
// ex_mem_stall - freezes memory stage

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
    output reg id_ex_bubble,    // Clears EX  - Load-Use / Branch / HI-LO hazards
    output reg id_ex_stall,      // Freezes EX - MDU multi-cycle stall
    output reg ex_mem_stall

);

    always @(*) begin
        // Default behavior
        // No hazard so pipeline flows normally
        pc_write     = 1'b1;
        if_id_write  = 1'b1;
        id_ex_bubble = 1'b0;
        id_ex_stall  = 1'b0;
        ex_mem_stall = 1'b0;

        // 0 Cache Stall Highest Priority
        // Data cache stall freezes entire pipeline including memory stage
        if (dcache_stall) begin
            pc_write     = 1'b0; // Freeze PC
            if_id_write  = 1'b0; // Freeze IF/ID
            id_ex_stall  = 1'b1; 
            ex_mem_stall = 1'b1;
        end

        // Instruction cache stall freezes fetch and decode
        else if (icache_stall) begin
            pc_write     = 1'b0;
            if_id_write  = 1'b0;
            id_ex_bubble = 1'b1;
        end

        // 1 Load Use Hazard
        // Occurs when a load instruction is followed by an instruction
        // that uses the loaded value immediately
        else if (E_mem_read && ((E_rt == D_rs) || (E_rt == D_rt))) begin
            pc_write     = 1'b0;
            if_id_write  = 1'b0;
            id_ex_bubble = 1'b1;    // clear EX
        end

        // 2 Branch ALU Hazard
        // Branch or JR depends on result still in execute stage
        else if ((branch_in_decode || jr_in_decode) && E_reg_write &&
                ((E_write_reg == D_rs) || (E_write_reg == D_rt))) begin
            pc_write     = 1'b0;
            if_id_write  = 1'b0;
            id_ex_bubble = 1'b1;    // clear EX
        end

        // 3 Branch Load Hazard
        // Branch depends on a value still being loaded from memory
        else if (branch_in_decode && M_mem_read &&
                ((M_write_reg == D_rs) || (M_write_reg == D_rt))) begin
            pc_write     = 1'b0;
            if_id_write  = 1'b0;
            id_ex_bubble = 1'b1;    // clear EX
        end

        // 4 MDU Multi Cycle Stall
        // Multiply or divide is still running so freeze execute stage
        // Do not insert bubble to avoid restarting the operation
        else if (mdu_busy) begin
            pc_write     = 1'b0;
            if_id_write  = 1'b0;
            id_ex_stall  = 1'b1;    // freeze EX - keep E_mul/E_div alive
        end

        // else if ((D_mflo || D_mfhi) &&
        //         (E_hi_write || E_lo_write || M_hi_write || M_lo_write)) begin
        //     pc_write     = 1'b0;
        //     if_id_write  = 1'b0;
        //     id_ex_bubble = 1'b1;
        // end

    end
endmodule