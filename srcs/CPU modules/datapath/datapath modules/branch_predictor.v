module branch_predictor (
    input  wire        clk,
    input  wire        rst,

    // IF stage — predict
    input  wire [31:0] if_pc,
    output wire        predict_taken,
    output wire [31:0] predict_target,

    // MEM stage — update
    input  wire        ex_is_branch,      // beq in MEM stage
    input  wire        ex_actual_taken,   // did branch actually take?
    input  wire [31:0] ex_branch_pc,      // PC of the branch
    input  wire [31:0] ex_branch_target   // actual target address
);

    reg [1:0]  BHT       [0:63];  // 2-bit saturating counters
    reg [31:0] BTB       [0:63];  // target addresses
    reg        BTB_valid [0:63];  // is this entry valid?

    integer i;
    initial begin
        for (i = 0; i < 64; i = i + 1) begin
            BHT[i]       = 2'b01;  // weakly not taken
            BTB[i]       = 32'b0;
            BTB_valid[i] = 1'b0;
        end
    end

    // index into tables using PC bits
    wire [5:0] if_idx = if_pc[7:2];
    wire [5:0] ex_idx = ex_branch_pc[7:2];

    // IF — predict
    assign predict_taken  = (BHT[if_idx] >= 2'b10) && BTB_valid[if_idx];
    assign predict_target = BTB[if_idx];

    // MEM — update
    always @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < 64; i = i + 1) begin
                BHT[i]       <= 2'b01;
                BTB_valid[i] <= 1'b0;
            end
        end else if (ex_is_branch) begin
            // update target
            BTB[ex_idx]       <= ex_branch_target;
            BTB_valid[ex_idx] <= 1'b1;

            // update 2-bit saturating counter
            if (ex_actual_taken) begin
                if (BHT[ex_idx] != 2'b11)
                    BHT[ex_idx] <= BHT[ex_idx] + 1;
            end else begin
                if (BHT[ex_idx] != 2'b00)
                    BHT[ex_idx] <= BHT[ex_idx] - 1;
            end
        end
    end

endmodule