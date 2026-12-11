
module uart_rx #(
    parameter CLKS_PER_BIT = 10417
)(
    input  wire       clk,
    input  wire       rst,
    input  wire       rx,

    output reg  [7:0] data_out,
    output reg        data_valid,
    output reg        framing_error,
    output wire       busy
);

    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;

    reg [1:0] state;

    reg rx_sync1;
    reg rx_sync2;

    reg [13:0] baud_count;
    reg [3:0] bit_count;

    assign busy = (state != IDLE);

    // Synchronize asynchronous UART input
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            rx_sync1 <= 1'b1;
            rx_sync2 <= 1'b1;
        end
        else begin
            rx_sync1 <= rx;
            rx_sync2 <= rx_sync1;
        end
    end

    // UART receiver FSM
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state         <= IDLE;
            baud_count    <= 0;
            bit_count     <= 0;
            data_out      <= 0;
            data_valid    <= 0;
            framing_error <= 0;
        end
        else begin

            // Default: one-cycle status pulses
            data_valid    <= 0;
            framing_error <= 0;

            case (state)

                IDLE: begin
                    baud_count <= 0;
                    bit_count  <= 0;

                    if (rx_sync2 == 1'b0) begin
                        state <= START;
                    end
                end

                START: begin
                    if (baud_count == (CLKS_PER_BIT/2)-1) begin
                        baud_count <= 0;

                        if (rx_sync2 == 1'b0) begin
                            state <= DATA;
                            bit_count <= 0;
                        end
                        else begin
                            state <= IDLE;
                        end
                    end
                    else begin
                        baud_count <= baud_count + 1;
                    end
                end

                DATA: begin
                    if (baud_count == CLKS_PER_BIT-1) begin
                        baud_count <= 0;

                        data_out[bit_count] <= rx_sync2;

                        if (bit_count == 7) begin
                            bit_count <= 0;
                            state <= STOP;
                        end
                        else begin
                            bit_count <= bit_count + 1;
                        end
                    end
                    else begin
                        baud_count <= baud_count + 1;
                    end
                end

                STOP: begin
                    if (baud_count == CLKS_PER_BIT-1) begin
                        baud_count <= 0;
                        state <= IDLE;

                        if (rx_sync2 == 1'b1) begin
                            data_valid <= 1'b1;
                        end
                        else begin
                            framing_error <= 1'b1;
                        end
                    end
                    else begin
                        baud_count <= baud_count + 1;
                    end
                end

                default: begin
                    state <= IDLE;
                    baud_count <= 0;
                end

            endcase
        end
    end

endmodule
