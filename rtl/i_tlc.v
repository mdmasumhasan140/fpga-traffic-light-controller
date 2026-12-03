// Portfolio reference implementation reconstructed from the course state diagram.
module i_tlc (
    input wire clk, rst,
    input wire C, TS, TL,
    output reg MG, MY, MR, SG, SY, SR,
    output reg ST
);
    localparam [1:0] S0 = 2'd0, S1 = 2'd1, S2 = 2'd2, S3 = 2'd3;
    reg [1:0] state, next_state;

    always @* begin
        next_state = state;
        case (state)
            S0: if (C && TL) next_state = S1;
            S1: if (TS) next_state = S2;
            S2: if (!C || TL) next_state = S3;
            S3: if (TS) next_state = S0;
            default: next_state = S0;
        endcase
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= S0;
            ST <= 1'b0;
        end else begin
            state <= next_state;
            ST <= (state != next_state);
        end
    end

    // One active lamp per road. Lamp outputs depend only on the current state.
    always @* begin
        case (state)
            S0: {MG, MY, MR, SG, SY, SR} = 6'b100001;
            S1: {MG, MY, MR, SG, SY, SR} = 6'b010001;
            S2: {MG, MY, MR, SG, SY, SR} = 6'b001100;
            S3: {MG, MY, MR, SG, SY, SR} = 6'b001010;
            default: {MG, MY, MR, SG, SY, SR} = 6'b001001;
        endcase
    end
endmodule
