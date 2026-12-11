
module uart_tx (
    input wire clk,
    input wire wr_enb,
    input wire enb,
    input wire rst,

    input wire [127:0] data,

    output reg tx,
    output reg busy
);

    // UART FSM states
    parameter IDLE  = 2'b00;
    parameter START = 2'b01;
    parameter DATA  = 2'b10;
    parameter STOP  = 2'b11;

    // 100 MHz clock / 9600 baud
    parameter CLKS_PER_BIT = 10417;

    reg [1:0] state;

    reg [127:0] data_reg;

    reg [7:0] tx_byte;

    reg [3:0] bit_count;
    reg [3:0] byte_count;

    reg [13:0] baud_count;

    always @(posedge clk or posedge rst) begin

        if (rst) begin

            state      <= IDLE;
            tx         <= 1'b1;
            busy       <= 1'b0;

            data_reg   <= 128'b0;
            tx_byte    <= 8'b0;

            bit_count  <= 4'b0;
            byte_count <= 4'b0;
            baud_count <= 14'b0;

        end

        else begin

            case (state)

                // -------------------------
                // IDLE STATE
                // -------------------------

                IDLE: begin

                    tx   <= 1'b1;
                    busy <= 1'b0;

                    baud_count <= 0;

                    if (wr_enb && enb) begin

                        data_reg   <= data;
                        byte_count <= 0;
                        bit_count  <= 0;

                        busy <= 1'b1;

                        tx_byte <= data[127:120];

                        state <= START;

                    end

                end

                // -------------------------
                // START BIT
                // -------------------------

                START: begin

                    tx <= 1'b0;

                    if (baud_count == CLKS_PER_BIT - 1) begin

                        baud_count <= 0;
                        state <= DATA;

                    end

                    else begin
                        baud_count <= baud_count + 1;
                    end

                end

                // -------------------------
                // DATA BITS
                // -------------------------

                DATA: begin

                    tx <= tx_byte[0];

                    if (baud_count == CLKS_PER_BIT - 1) begin

                        baud_count <= 0;

                        tx_byte <= {1'b0, tx_byte[7:1]};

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

                // -------------------------
                // STOP BIT
                // -------------------------

                STOP: begin

                    tx <= 1'b1;

                    if (baud_count == CLKS_PER_BIT - 1) begin

                        baud_count <= 0;

                        if (byte_count == 15) begin

                            state <= IDLE;
                            busy <= 1'b0;

                        end

                        else begin

                            byte_count <= byte_count + 1;

                            tx_byte <= data_reg[
                                127 - ((byte_count + 1) * 8) -: 8
                            ];

                            state <= START;

                        end

                    end

                    else begin
                        baud_count <= baud_count + 1;
                    end

                end

            endcase

        end

    end

endmodule

