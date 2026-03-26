module hazard_detection_unit (
    input wire [4:0] id_ex_rt,          // Destination reg of instruction in EX
    input wire id_ex_mem_read,          // Is the instruction in EX a 'lw'?
    input wire [4:0] if_id_rs,          // Source reg A of instruction in ID
    input wire [4:0] if_id_rt,          // Source reg B of instruction in ID
    output reg pc_write,                // Hold the PC
    output reg if_id_write,             // Hold the IF/ID register
    output reg control_mux_sel          // Flush the control signals to 0
);

    always @(*) begin
        // Default: No stall
        pc_write = 1'b1;
        if_id_write = 1'b1;
        control_mux_sel = 1'b0;

        // Load-Use Hazard Condition
        if (id_ex_mem_read && 
           ((id_ex_rt == if_id_rs) || (id_ex_rt == if_id_rt))) begin
            
            pc_write = 1'b0;          // Prevent PC from updating
            if_id_write = 1'b0;       // Freeze the current instruction in ID
            control_mux_sel = 1'b1;   // Inject a NOP into the EX stage
        end
    end
endmodule