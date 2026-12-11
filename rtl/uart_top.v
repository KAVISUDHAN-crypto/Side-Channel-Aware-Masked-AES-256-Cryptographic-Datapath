
module uart_top #(
    parameter CLKS_PER_BIT = 10417
)(
    input wire clk,
    input wire rst,

    // UART physical interface
    input wire rx,
    output wire tx,

    // Transmitter interface
    input wire [127:0] tx_data,
    input wire tx_start,
    output wire tx_busy,

    // Receiver interface
    output wire [7:0] rx_data,
    output wire rx_valid,
    output wire rx_error,
    output wire rx_busy
);

    // UART Transmitter
    uart_tx #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) TX_UNIT (
        .clk(clk),
        .rst(rst),
        .wr_enb(tx_start),
        .enb(1'b1),
        .data(tx_data),
        .tx(tx),
        .busy(tx_busy)
    );

    // UART Receiver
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

endmodule
