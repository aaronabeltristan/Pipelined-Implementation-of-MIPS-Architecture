module radix4_restoring_division #(parameter WIDTH = 32) (
    input wire clk,
    input wire rst,
    input wire start,
    input wire [WIDTH-1:0] DVD,
    input wire [WIDTH-1:0] DVR,
    output wire [WIDTH-1:0] Quotient,
    output wire [WIDTH-1:0] Remainder,
    output wire busy,
    output reg done
);
    
    localparam IDLE = 1'b0;
    localparam CALC = 1'b1;

    reg [WIDTH-1:0] DVD_reg, DVR_reg, Q;
    reg [WIDTH-1:0] R; // Extra bits for overflow/shift
    reg state;
    reg [5:0] count;
    reg [5:0] s_offset; 

    assign Quotient = Q;
    assign Remainder = R; 
    
    assign busy = (state == CALC);
    
    // Gated LZC
    wire [WIDTH-1:0] dvd_gated = (start && (state == IDLE)) ? DVD : 0;
    wire [5:0] dvd_lzc;
    wire dvd_zero;
    msb_search msb_inst (dvd_gated, dvd_lzc, dvd_zero);

    // Subtraction Multiples
    wire [WIDTH+1:0] next_R = {R[WIDTH-1:0], DVD_reg[WIDTH-1:WIDTH-2]};
    wire [WIDTH+1:0] dvr_x2 = {1'b0, DVR_reg, 1'b0};
    wire [WIDTH+1:0] dvr_x3 = dvr_x2 + {2'b00, DVR_reg};

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE;
            {Q, R, DVD_reg, DVR_reg, count, s_offset, done} <= 0;
        end else begin
            case (state)
                IDLE: begin
                    done <= 0;
                    if (start) begin
                        if (DVR == {WIDTH{1'b0}}) begin
                            Q <= 0;
                            R <= 0;
                            s_offset <= 0;
                            done <= 1'b1;
                            state <= IDLE;
                        end else if (DVD < DVR) begin
                            Q <= 0;
                            R <= {2'b0, DVD};
                            s_offset <= 0; // No shift needed
                            done <= 1'b1;
                            state <= IDLE;
                        end else begin
                            // Force even shift to keep Radix-4 pairs aligned
                            s_offset <= dvd_lzc & 6'h3E;
                            DVD_reg  <= DVD << (dvd_lzc & 6'h3E);
                            DVR_reg  <= DVR;
                            R        <= 0;
                            Q        <= 0;
                            // How many iterations? (Total - skipped)/2
                            count    <= (WIDTH - (dvd_lzc & 6'h3E)) >> 1;
                            state    <= CALC;
                        end
                    end
                end

                CALC: begin
                    // Radix-4 Comparison Logic
                    if (next_R >= dvr_x3) begin
                        R <= next_R - dvr_x3;
                        Q <= {Q[WIDTH-3:0], 2'b11};
                    end else if (next_R >= dvr_x2) begin
                        R <= next_R - dvr_x2;
                        Q <= {Q[WIDTH-3:0], 2'b10};
                    end else if (next_R >= {2'b0, DVR_reg}) begin
                        R <= next_R - {2'b0, DVR_reg};
                        Q <= {Q[WIDTH-3:0], 2'b01};
                    end else begin
                        R <= next_R;
                        Q <= {Q[WIDTH-3:0], 2'b00};
                    end

                    DVD_reg <= DVD_reg << 2;
                    count   <= count - 1'b1;

                    if (count == 1) begin
                        done <= 1'b1;
                        state <= IDLE;
                    end
                end
            endcase
        end
    end
endmodule