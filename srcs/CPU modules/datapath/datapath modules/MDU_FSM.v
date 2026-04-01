module MDU_FSM (
    input wire clk,
    input wire rst,
    input wire busy,
    input wire MUL,
    input wire DIV,
    output wire start_mul,
    output wire start_div
);

    reg op_running;
    
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            op_running <= 1'b0;
        end else if (busy) begin
            op_running <= 1'b1;
        end else begin
            op_running <= 1'b0;
        end
    end

    assign start_mul = MUL && !op_running;
    assign start_div = DIV && !op_running;

endmodule