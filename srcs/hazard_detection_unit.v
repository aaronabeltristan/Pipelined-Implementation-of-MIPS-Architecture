module hazard_detection_unit (
    input [4:0] id_ex_rt, // RT field of the instruction in the ID/EX stage
    input id_ex_mem_read, // Whether the instruction in ID/EX stage is a memory
    input [4:0] if_id_rs, // RS field of the instruction in the IF/ID stage
    input [4:0] if_id_rt, // RT field of the instruction in the
    output reg stall, // Signal to stall the pipeline
    output reg flush // Signal to flush the pipeline
);
    always @(*) begin
        // Default values for stall and flush
        stall = 0;
        flush = 0;

        // Check for load-use hazard
        if (id_ex_mem_read && ((id_ex_rt == if_id_rs) || (id_ex_rt == if_id_rt))) begin
            stall = 1; // Stall the pipeline to resolve the hazard
            flush = 1; // Flush the instruction in IF/ID stage
        end
    end
    
endmodule