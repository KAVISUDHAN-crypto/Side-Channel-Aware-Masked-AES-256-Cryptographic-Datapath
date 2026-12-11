`timescale 1ns/1ps

module uart_top_tb;

    // Simulation baud timing
    localparam CLKS_PER_BIT = 16;

    reg clk;
    reg rst;

    reg [127:0] tx_data;
    reg tx_start;

    wire tx;
    wire rx;

    wire tx_busy;
    wire [7:0] rx_data;
    wire rx_valid;
    wire rx_error;
    wire rx_busy;

    integer received_count;
    integer errors;

    reg [7:0] expected_data [0:15];

    // Loopback connection
    assign rx = tx;

    // DUT
    uart_top #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) DUT (
        .clk(clk),
        .rst(rst),

        .rx(rx),
        .tx(tx),

        .tx_data(tx_data),
        .tx_start(tx_start),
        .tx_busy(tx_busy),

        .rx_data(rx_data),
        .rx_valid(rx_valid),
        .rx_error(rx_error),
        .rx_busy(rx_busy)
    );

    // 100 MHz clock
    always #5 clk = ~clk;

    // Monitor received bytes
    always @(posedge clk) begin
        if (rx_valid) begin

            $display(
                "Received byte %0d = %h",
                received_count,
                rx_data
            );

            if (rx_data !== expected_data[received_count]) begin

                $display(
                    "[FAIL] Expected %h, Received %h",
                    expected_data[received_count],
                    rx_data
                );

                errors = errors + 1;

            end
            else begin

                $display("[PASS] Byte matched");

            end

            received_count = received_count + 1;

        end

        if (rx_error) begin
            $display("[ERROR] UART framing error");
            errors = errors + 1;
        end
    end

    initial begin

        $dumpfile("uart_loopback.vcd");
        $dumpvars(0, uart_top_tb);

        clk = 0;
        rst = 1;

        tx_start = 0;
        tx_data = 0;

        received_count = 0;
        errors = 0;

        // Expected ASCII bytes: HelloWorld + six zeros
        expected_data[0]  = 8'h48;
        expected_data[1]  = 8'h65;
        expected_data[2]  = 8'h6c;
        expected_data[3]  = 8'h6c;
        expected_data[4]  = 8'h6f;
        expected_data[5]  = 8'h57;
        expected_data[6]  = 8'h6f;
        expected_data[7]  = 8'h72;
        expected_data[8]  = 8'h6c;
        expected_data[9]  = 8'h64;
        expected_data[10] = 8'h00;
        expected_data[11] = 8'h00;
        expected_data[12] = 8'h00;
        expected_data[13] = 8'h00;
        expected_data[14] = 8'h00;
        expected_data[15] = 8'h00;

        // Reset
        repeat(5) @(posedge clk);
        @(negedge clk);
        rst = 0;

        // Input data
        tx_data = 128'h48656c6c6f576f726c64000000000000;

        // Start transmission
        @(negedge clk);
        tx_start = 1;

        @(negedge clk);
        tx_start = 0;

        // Wait until all bytes are received
        wait(received_count == 16);

        wait(tx_busy == 0);

        repeat(5) @(posedge clk);

        $display("\n================================");
        $display("UART LOOPBACK TEST COMPLETED");
        $display("Total bytes received = %0d", received_count);
        $display("Total errors         = %0d", errors);
        $display("================================");

        if ((errors == 0) && (received_count == 16))
            $display("[PASS] UART TX AND RX WORKING!");
        else
            $display("[FAIL] UART LOOPBACK TEST FAILED!");

        $finish;

    end

    // Simulation timeout
    initial begin
        #1000000;
        $display("[ERROR] Simulation timeout");
        $finish;
    end

endmodule

