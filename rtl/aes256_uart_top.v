module aes256_uart_top #(
    parameter CLKS_PER_BIT = 10417
)(
    input  wire clk,
    input  wire rst,
    input  wire rx,
    output wire tx,
    output wire rx_error,
    output wire tx_busy,
    output reg  encryption_done
);
    wire [7:0] rx_data;
    wire rx_valid;
    wire rx_busy;

    uart_rx #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) RX_UNIT (
        .clk(clk),
        .rst(rst),
        .rx(rx),
        .data_out(rx_data),
        .data_valid(rx_valid),
        .framing_error(rx_error),
        .busy(rx_busy)
    );
    reg [127:0] plaintext_reg;
    reg [255:0] key_reg;

    reg [4:0] plaintext_count;
    reg [5:0] key_count;
    reg aes_start;

    wire aes_busy;
    wire aes_done;
    wire [127:0] ciphertext;

    aes256_top AES_UNIT (
        .clk(clk),
        .rst_n(~rst),
        .start(aes_start),
        .plaintext(plaintext_reg),
        .cipher_key(key_reg),
        .ciphertext(ciphertext),
        .busy(aes_busy),
        .done(aes_done)
    );
    reg tx_start;
    reg [127:0] tx_data;
    reg tx_chunk;

    uart_tx TX_UNIT (
        .clk(clk),
        .wr_enb(tx_start),
        .enb(1'b1),
        .rst(rst),
        .data(tx_data),
        .tx(tx),
        .busy(tx_busy)
    );
    function [7:0] hex_encode;
        input [3:0] nibble;
        begin
            case (nibble)
                4'h0: hex_encode = "0";
                4'h1: hex_encode = "1";
                4'h2: hex_encode = "2";
                4'h3: hex_encode = "3";
                4'h4: hex_encode = "4";
                4'h5: hex_encode = "5";
                4'h6: hex_encode = "6";
                4'h7: hex_encode = "7";
                4'h8: hex_encode = "8";
      

          4'h9: hex_encode = "9";
                4'hA: hex_encode = "A";
                4'hB: hex_encode = "B";
                4'hC: hex_encode = "C";
                4'hD: hex_encode = "D";
                4'hE: hex_encode = "E";
                4'hF: hex_encode = "F";
            endcase
        end
    endfunction
    integer j;
    integer nibble_index;

    always @(*) begin
        tx_data = 128'b0;
        nibble_index = 0;

        for (j = 0; j < 16; j = j + 1) begin
            nibble_index = j + (tx_chunk ? 16 : 0);

            tx_data[127-j*8 -: 8] =
                hex_encode(ciphertext[127-nibble_index*4 -: 4]);
        end
    end
    localparam WAIT_P     = 3'd0;
    localparam P_COLON    = 3'd1;
    localparam P_DATA     = 3'd2;
    localparam WAIT_K     = 3'd3;
    localparam K_COLON    = 3'd4;
    localparam K_DATA     = 3'd5;
    localparam AES_START  = 3'd6;
    localparam AES_WAIT   = 3'd7;
    reg [2:0] state;
    reg [1:0] tx_state;

    localparam TX_IDLE      = 2'd0;
    localparam TX_LAUNCH    = 2'd1;
    localparam TX_WAIT_HIGH = 2'd2;
    localparam TX_WAIT_LOW  = 2'd3;
    always @(posedge clk or posedge rst) begin

        if (rst) begin

            state <= WAIT_P;
            tx_state <= TX_IDLE;

            plaintext_reg <= 128'b0;
            key_reg <= 256'b0;

            plaintext_count <= 0;
            key_count <= 0;

            aes_start <= 0;
            tx_start <= 0;
            tx_chunk <= 0;

            encryption_done <= 0;

        end else begin

            aes_start <= 0;
            tx_start <= 0;
            encryption_done <= 0;

            //========================================
            // INPUT PARSER
            //========================================

            if (state <= K_DATA && rx_valid) begin

                case (state)

                    // Wait for P
                    WAIT_P: begin
                        if (rx_data == "P")
                            state <= P_COLON;
                    end

                    // Expect colon after P
                    P_COLON: begin
                        if (rx_data == ":")
                            state <= P_DATA;
                        else
                            state <= WAIT_P;
                    end

                    // Collect plaintext ASCII bytes
                    P_DATA: begin

                        if (rx_data == 8'h0D ||
                            rx_data == 8'h0A) begin

                            if (plaintext_count != 0)
                                state <= WAIT_K;

                        end else if (plaintext_count < 16) begin

                            plaintext_reg[
                                127-plaintext_count*8 -: 8
                            ] <= rx_data;

                            plaintext_count <= plaintext_count + 1'b1;

                        end
                    end

                    // Wait for K
                    WAIT_K: begin
                        if (rx_data == "K")
                            state <= K_COLON;
                    end

                    // Expect colon after K
                    K_COLON: begin
                        if (rx_data == ":")
                            state <= K_DATA;
                        else
                            state <= WAIT_K;
                    end

                    // Collect exactly 32 ASCII key bytes
                    K_DATA: begin

                        if (key_count < 32) begin

                            key_reg[
                                255-key_count*8 -: 8
                            ] <= rx_data;

                            key_count <= key_count + 1'b1;

                        end else if (rx_data == 8'h0D ||
                                     rx_data == 8'h0A) begin

                            state <= AES_START;

                        end
                    end

                    default: state <= WAIT_P;

                endcase
            end

            //========================================
            // AES CONTROL
            //========================================

            case (state)

                AES_START: begin
                    aes_start <= 1'b1;
                    state <= AES_WAIT;
                end

                AES_WAIT: begin
                    if (aes_done) begin
                        tx_chunk <= 0;
                        tx_state <= TX_LAUNCH;
                    end
                end

                default: begin
                end

            endcase

            //========================================
            // UART TX CONTROL
            //========================================

            case (tx_state)

                TX_IDLE: begin
                end

                TX_LAUNCH: begin
                    tx_start <= 1'b1;
                    tx_state <= TX_WAIT_HIGH;
                end

                TX_WAIT_HIGH: begin
                    if (tx_busy)
                        tx_state <= TX_WAIT_LOW;
                end

                TX_WAIT_LOW: begin

                    if (!tx_busy) begin

                        if (tx_chunk == 0) begin
                            tx_chunk <= 1;
                            tx_state <= TX_LAUNCH;
                        end else begin
                            tx_state <= TX_IDLE;
                            state <= WAIT_P;

                            plaintext_reg <= 0;
                            key_reg <= 0;

                            plaintext_count <= 0;
                            key_count <= 0;

                            tx_chunk <= 0;
                            encryption_done <= 1'b1;
                        end
                    end
                end

                default: tx_state <= TX_IDLE;

            endcase

        end
    end

endmodule
