`timescale 1ns/1ps

module aes256_top_tb;

    reg clk;
    reg rst_n;
    reg start;

    reg [127:0] plaintext;
    reg [255:0] cipher_key;

    wire [127:0] ciphertext;
    wire busy;
    wire done;

    // DUT
    aes256_top dut (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
        .plaintext(plaintext),
        .cipher_key(cipher_key),
        .ciphertext(ciphertext),
        .busy(busy),
        .done(done)
    );

    // Clock generation: 10 ns period
    always #5 clk = ~clk;

    initial begin

        $dumpfile("aes256_top.vcd");
        $dumpvars(0, aes256_top_tb);

        $display("==================================");
        $display("     AES-256 ENCRYPTION TEST");
        $display("==================================");

        // Initialize
        clk = 0;
        rst_n = 0;
        start = 0;

        plaintext = 128'h00112233445566778899aabbccddeeff;

        cipher_key = 256'h000102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f;

        // Reset
        #20;
        rst_n = 1;

        // Start encryption
        @(negedge clk);
        start = 1;

        @(negedge clk);
        start = 0;

        // Wait for encryption completion
        wait(done == 1'b1);

        #1;

        $display("Plaintext  : %h", plaintext);
        $display("Cipher Key : %h", cipher_key);
        $display("Ciphertext : %h", ciphertext);

        // NIST expected ciphertext
        if (ciphertext == 128'h8ea2b7ca516745bfeafc49904b496089) begin

            $display("----------------------------------");
            $display("[PASS] AES-256 ENCRYPTION SUCCESS");
            $display("----------------------------------");

        end

        else begin

            $display("----------------------------------");
            $display("[FAIL] AES-256 ENCRYPTION FAILED");
            $display("Expected: 8ea2b7ca516745bfeafc49904b496089");
            $display("----------------------------------");

        end

        $finish;

    end

    // Timeout protection
    initial begin
        #1000;
        $display("[ERROR] Simulation timeout!");
        $finish;
    end

endmodule
