module aes_controller (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       start,

    output reg  [3:0] round_num,
    output reg        initial_addkey,
    output reg        round_enable,
    output reg        final_round,
    output reg        busy,
    output reg        done
);

    // FSM states
    localparam IDLE  = 2'b00;
    localparam INIT  = 2'b01;
    localparam ROUND = 2'b10;
    localparam DONE  = 2'b11;

    reg [1:0] state;
    reg [1:0] next_state;

    // Round counter and FSM
    always @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin
            state     <= IDLE;
            round_num <= 4'd0;
        end

        else begin
            state <= next_state;

            case (state)

                IDLE: begin
                    round_num <= 4'd0;
                end

                INIT: begin
                    round_num <= 4'd1;
                end

                ROUND: begin
                    if (round_num < 4'd14)
                        round_num <= round_num + 1'b1;
                end

                DONE: begin
                    round_num <= 4'd0;
                end

                default: begin
                    round_num <= 4'd0;
                end

            endcase
        end
    end

    // Next-state logic
    always @(*) begin

        next_state = state;

        case (state)

            IDLE: begin
                if (start)
                    next_state = INIT;
            end

            INIT: begin
                next_state = ROUND;
            end

            ROUND: begin
                if (round_num == 4'd14)
                    next_state = DONE;
            end

            DONE: begin
                next_state = IDLE;
            end

            default: begin
                next_state = IDLE;
            end

        endcase
    end

    // Output logic
    always @(*) begin

        initial_addkey = 1'b0;
        round_enable   = 1'b0;
        final_round    = 1'b0;
        busy           = 1'b0;
        done           = 1'b0;

        case (state)

            IDLE: begin
                busy = 1'b0;
            end

            INIT: begin
                initial_addkey = 1'b1;
                busy = 1'b1;
            end

            ROUND: begin
                round_enable = 1'b1;
                busy = 1'b1;

                if (round_num == 4'd14)
                    final_round = 1'b1;
            end

            DONE: begin
                done = 1'b1;
            end

            default: begin
                busy = 1'b0;
            end

        endcase
    end

endmodule
