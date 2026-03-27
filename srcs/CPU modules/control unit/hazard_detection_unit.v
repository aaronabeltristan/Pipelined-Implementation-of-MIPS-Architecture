module hazard_detection_unit (
    input [4:0] D_rs, D_rt,       // Source registers in Decode
    input [4:0] E_rt,             // Destination register in Execute (for Load)
    input [4:0] E_write_reg,      // Destination register in Execute (for R-type)
    input E_mem_read,             // Is Execute stage a Load?
    input E_reg_write,            // Is Execute stage writing to a reg?
    input [4:0] M_write_reg,      // Destination register in Memory
    input M_mem_read,             // Is Memory stage a Load?
    input branch_taken_D,         // Is there a branch/jump in Decode?

    output reg pc_write,          // To Program Counter
    output reg if_id_write,       // To IF/ID Register
    output reg id_ex_bubble       // To ID/EX Register (to insert a NOP)
);

    always @(*) begin
        // Default: No stall (Run at full speed)
        pc_write = 1'b1;
        if_id_write = 1'b1;
        id_ex_bubble = 1'b0;

        // 1. Load-Use Hazard (Standard)
        // If the instruction in EX is a Load and its destination is used by the instruction in ID
        if (E_mem_read && ((E_rt == D_rs) || (E_rt == D_rt))) begin
            pc_write = 1'b0;      // Freeze PC
            if_id_write = 1'b0;   // Freeze IF/ID
            id_ex_bubble = 1'b1;  // Insert NOP into EX
        end

        // 2. Branch-ALU Hazard (Specific to Early Branch Resolution)
        // If an R-type is in EX and the Branch in ID needs that register
        else if (branch_taken_D && E_reg_write && 
                ((E_write_reg == D_rs) || (E_write_reg == D_rt))) begin
            pc_write = 1'b0;
            if_id_write = 1'b0;
            id_ex_bubble = 1'b1;
        end

        // 3. Branch-Load Hazard (Specific to Early Branch Resolution)
        // If a Load is in MEM and the Branch in ID needs that register
        else if (branch_taken_D && M_mem_read && 
                ((M_write_reg == D_rs) || (M_write_reg == D_rt))) begin
            pc_write = 1'b0;
            if_id_write = 1'b0;
            id_ex_bubble = 1'b1;
        end
    end
endmodule