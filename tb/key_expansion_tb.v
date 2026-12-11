`timescale 1ns/1ps

module key_expansion_tb;

    reg [255:0] cipher_key;
    wire [1919:0] round_keys;

    key_expansion dut (
        .cipher_key(cipher_key),
        .round_keys(round_keys)
    );

    initial begin

        $dumpfile("key_expansion.vcd");
        $dumpvars(0, key_expansion_tb);

        $display("=== AES-256 Key Expansion Verification ===");

        // NIST AES-256 test key
        cipher_key = 256'h000102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f;

        #10;

        // Round Key 0
        $display("Round Key 0: %h", round_keys[1919:1792]);

        if (round_keys[1919:1792] ==
            128'h000102030405060708090a0b0c0d0e0f)
            $display("[PASS] Round Key 0");
        else
            $display("[FAIL] Round Key 0");

        // Round Key 1
        $display("Round Key 1: %h", round_keys[1791:1664]);

        if (round_keys[1791:1664] ==
            128'h101112131415161718191a1b1c1d1e1f)
            $display("[PASS] Round Key 1");
        else
            $display("[FAIL] Round Key 1");

        // Round Key 2
        $display("Round Key 2: %h", round_keys[1663:1536]);

        if (round_keys[1663:1536] ==
            128'ha573c29fa176c498a97fce93a572c09c)
            $display("[PASS] Round Key 2");
        else
            $display("[FAIL] Round Key 2");

        // Round Key 3
        $display("Round Key 3: %h", round_keys[1535:1408]);

        if (round_keys[1535:1408] ==
            128'h1651a8cd0244beda1a5da4c10640bade)
            $display("[PASS] Round Key 3");
        else
            $display("[FAIL] Round Key 3");

        $display("=== Verification Complete ===");

        $finish;

    end

endmodule
