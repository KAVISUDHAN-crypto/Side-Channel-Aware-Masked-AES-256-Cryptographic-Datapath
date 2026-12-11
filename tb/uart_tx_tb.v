
`timescale 1ns/1ps

module uart_tx_tb;

    reg clk;
    reg wr_enb;
    reg enb;
    reg rst;

    reg [127:0] data;

    wire tx;
    wire busy;

    integer i;
    integer errors;

    reg [7:0] received_byte;

    // 100 MHz clock / 9600 baud
    localparam CLKS_PER_BIT = 10417;

    // DUT
    uart_tx #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) uut (
        .clk(clk),
        .wr_enb(wr_enb),
        .enb(enb),
        .rst(rst),
        .data(data),
        .tx(tx),
        .busy(busy)
    );

    // Clock generation
    always #5 clk = ~clk;

    // UART receiver task for checking transmitted bytes
    task receive_byte;
        begin

            // Wait for start bit
            @(negedge tx);

            // Sample in the middle of the start bit
            repeat(CLKS_PER_BIT/2) @(posedge clk);

            if (tx !== 1'b0) begin
                $display("[FAIL] Invalid start bit");
                errors = errors + 1;
            end

            // Sample 8 data bits, LSB first
            for (i = 0; i < 8; i = i + 1) begin

                repeat(CLKS_PER_BIT) @(posedge clk);

                received_byte[i] = tx;

            end

            // Check stop bit
            repeat(CLKS_PER_BIT) @(posedge clk);

            if (tx !== 1'b1) begin
                $display("[FAIL] Invalid stop bit");
                errors = errors + 1;
            end

            $display("Received byte: %h", received_byte);

        end
    endtask
     
    initial begin

        $dumpfile("uart_tx.vcd");
        $dumpvars(0, uart_tx_tb);

        clk = 0;
        rst = 1;
        wr_enb = 0;
        enb = 1;

        errors = 0;

        data = 128'h48656c6c6f576f726c64000000000000;
         $display("Input string: %0s", data);
        // Reset
        repeat(5) @(posedge clk);
        rst = 0;

        // Start transmission
        @(negedge clk);
        wr_enb = 1;

        @(negedge clk);
        wr_enb = 0;

        // Receive all 16 bytes
        for (integer j = 0; j < 16; j = j + 1) begin
            receive_byte();
        end

        // Wait for transmitter to become idle
        wait(busy == 0);

        #100;

        if (errors == 0)
            $display("\n[PASS] UART TRANSMISSION COMPLETED");
        else
            $display("\n[FAIL] UART ERRORS = %0d", errors);

        $finish;

    end
    initial begin
    $monitor("Time=%0t | TX=%b | BUSY=%b",
             $time, tx, busy);
    end
    initial begin
        #200000000;
        $display("[ERROR] Simulation timeout");
        $finish;
    end

endmodule
