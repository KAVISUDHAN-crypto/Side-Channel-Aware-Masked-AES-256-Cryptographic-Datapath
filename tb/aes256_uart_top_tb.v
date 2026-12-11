`timescale 1ns/1ps

module aes256_uart_top_tb;

    parameter CLKS_PER_BIT = 10417;

    reg clk;
    reg rst;
    reg rx;

    wire tx;
    wire rx_error;
    wire tx_busy;
    wire encryption_done;

    integer errors;
    integer i;
    integer rx_index;

    reg [7:0] received_byte;
    reg [7:0] expected_byte;

    // Store all 32 received ASCII characters
    reg [255:0] received_bytes;

    // Receiver synchronization
    reg receive_enable;
    reg receive_complete;

    //============================================
    // DUT INSTANTIATION
    //============================================

    aes256_uart_top #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) DUT (
        .clk(clk),
        .rst(rst),
        .rx(rx),
        .tx(tx),
        .rx_error(rx_error),
        .tx_busy(tx_busy),
        .encryption_done(encryption_done)
    );

    //============================================
    // 100 MHz CLOCK
    //============================================

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    //============================================
    // SEND ONE UART BYTE
    //============================================

    task send_uart_byte;
        input [7:0] data;
        integer b;

        begin
            @(negedge clk);
            rx = 0;

            // Start bit
            repeat(CLKS_PER_BIT)
                @(posedge clk);

            // Eight data bits, LSB first
            for (b = 0; b < 8; b = b + 1) begin

                @(negedge clk);
                rx = data[b];

                repeat(CLKS_PER_BIT)
                    @(posedge clk);

            end

            // Stop bit
            @(negedge clk);
            rx = 1;

            repeat(CLKS_PER_BIT)
                @(posedge clk);
        end
    endtask

    //============================================
    // RECEIVE ONE UART BYTE
    //============================================

    task receive_uart_byte;

        integer b;

        begin

            // Wait for UART start bit
            @(negedge tx);

            // Move to middle of first data bit
            repeat(CLKS_PER_BIT + CLKS_PER_BIT/2)
                @(posedge clk);

            received_byte = 0;

            // Receive eight data bits
            for (b = 0; b < 8; b = b + 1) begin

                received_byte[b] = tx;

                repeat(CLKS_PER_BIT)
                    @(posedge clk);

            end

        end

    endtask

    //============================================
    // HEX ASCII CONVERSION
    //============================================

    function [7:0] expected_hex;

        input [3:0] nibble;

        begin

            if (nibble < 10)
                expected_hex = "0" + nibble;
            else
                expected_hex = "A" + nibble - 10;

        end

    endfunction

    //============================================
    // UART RECEIVER PROCESS
    //============================================

    initial begin

        wait(receive_enable == 1'b1);

        $display("\nWaiting for AES ciphertext...");
        $display("Received ciphertext:");

        // Receive 32 ASCII hexadecimal characters
        for (rx_index = 0; rx_index < 32; rx_index = rx_index + 1) begin

            receive_uart_byte();

            received_bytes[rx_index*8 +: 8] = received_byte;

            $write("%c", received_byte);

        end

        $display("\n");

        receive_complete = 1'b1;

    end

    //============================================
    // MAIN TEST
    //============================================

    initial begin

        errors = 0;

        rst = 1;
        rx = 1;

        receive_enable = 0;
        receive_complete = 0;

        received_bytes = 0;

        // Reset
        repeat(10) @(posedge clk);

        rst = 0;

        repeat(10) @(posedge clk);

        $display("--------------------------------");
        $display(" AES-256 UART INTEGRATION TEST");
        $display("--------------------------------");

        //========================================
        // SEND PLAINTEXT
        //========================================

        $display("\nSending plaintext: Hello World");

        send_uart_byte("P");
        send_uart_byte(":");

        send_uart_byte("H");
        send_uart_byte("e");
        send_uart_byte("l");
        send_uart_byte("l");
        send_uart_byte("o");
        send_uart_byte(" ");
        send_uart_byte("W");
        send_uart_byte("o");
        send_uart_byte("r");
        send_uart_byte("l");
        send_uart_byte("d");

        send_uart_byte(8'h0D);
        send_uart_byte(8'h0A);

        $display("Plaintext transmission completed.");

        //========================================
        // SEND 256-BIT ASCII KEY
        //========================================

        $display("\nSending 256-bit ASCII key:");

        send_uart_byte("K");
        send_uart_byte(":");

        send_uart_byte("0");
        send_uart_byte("1");
        send_uart_byte("2");
        send_uart_byte("3");
        send_uart_byte("4");
        send_uart_byte("5");
        send_uart_byte("6");
        send_uart_byte("7");

        send_uart_byte("8");
        send_uart_byte("9");
        send_uart_byte("A");
        send_uart_byte("B");
        send_uart_byte("C");
        send_uart_byte("D");
        send_uart_byte("E");
        send_uart_byte("F");

        send_uart_byte("0");
        send_uart_byte("1");
        send_uart_byte("2");
        send_uart_byte("3");
        send_uart_byte("4");
        send_uart_byte("5");
        send_uart_byte("6");
        send_uart_byte("7");

        send_uart_byte("8");
        send_uart_byte("9");
        send_uart_byte("A");
        send_uart_byte("B");
        send_uart_byte("C");
        send_uart_byte("D");
        send_uart_byte("E");
        send_uart_byte("F");

        //========================================
        // ENABLE RECEIVER BEFORE KEY TERMINATION
        //========================================

        receive_enable = 1'b1;

        // End key input
        send_uart_byte(8'h0D);
        send_uart_byte(8'h0A);

        $display("Key transmission completed.");

        //========================================
        // WAIT FOR ALL 32 RECEIVED CHARACTERS
        //========================================

        wait(receive_complete == 1'b1);

        // Wait for encryption transaction completion
        wait(encryption_done == 1'b1);

        //========================================
        // VERIFY RECEIVED CIPHERTEXT
        //========================================

        $display("\nChecking ciphertext...");

        for (i = 0; i < 32; i = i + 1) begin

            expected_byte =
                expected_hex(DUT.ciphertext[127-i*4 -: 4]);

            if (received_bytes[i*8 +: 8] !== expected_byte) begin

                $display(
                    "[FAIL] Character %0d: expected %c, received %c",
                    i,
                    expected_byte,
                    received_bytes[i*8 +: 8]
                );

                errors = errors + 1;

            end

        end

        //========================================
        // FINAL RESULT
        //========================================

        if (errors == 0)
            $display("\n[PASS] AES-256 UART INTEGRATION TEST");
        else
            $display("\n[FAIL] %0d errors detected", errors);

        $display("--------------------------------");

        $finish;

    end

    //============================================
    // WAVEFORM
    //============================================

    initial begin

        $dumpfile("aes256_uart_top.vcd");
        $dumpvars(0, aes256_uart_top_tb);

    end

    //============================================
    // FRAMING ERROR MONITOR
    //============================================

    always @(posedge clk) begin

        if (!rst && rx_error) begin

            $display("[ERROR] UART framing error detected");

            errors = errors + 1;

        end

    end

    //============================================
    // AES AND UART DEBUG MONITORS
    //============================================

    always @(posedge DUT.aes_done) begin

        $display(
            "AES DONE: ciphertext = %032h",
            DUT.ciphertext
        );

    end

    always @(posedge DUT.tx_start) begin

        $display(
            "TX START: chunk=%0d tx_data=%032h",
            DUT.tx_chunk,
            DUT.tx_data
        );

    end

    always @(posedge tx_busy) begin

        $display("TX BUSY STARTED at %0t", $time);

    end

    always @(negedge tx_busy) begin

        $display("TX BUSY ENDED at %0t", $time);

    end

endmodule
