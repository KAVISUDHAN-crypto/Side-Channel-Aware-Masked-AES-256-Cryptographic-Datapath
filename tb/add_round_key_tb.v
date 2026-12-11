`timescale 1ns/1ps

module add_round_key_tb;

    reg  [127:0] state_in;
    reg  [127:0] round_key;
    wire [127:0] state_out;

    add_round_key dut (
        .state_in(state_in),
        .round_key(round_key),
        .state_out(state_out)
    );

    initial begin

        $dumpfile("add_round_key.vcd");
        $dumpvars(0, add_round_key_tb);

        $display("=== AES AddRoundKey Verification ===");

        // Test 1
        state_in = 128'h00112233445566778899aabbccddeeff;
        round_key = 128'h000102030405060708090a0b0c0d0e0f;

        #10;

        $display("State     : %h", state_in);
        $display("Round Key : %h", round_key);
        $display("Output    : %h", state_out);

        if (state_out == 128'h00102030405060708090a0b0c0d0e0f0)
            $display("[PASS] Test 1");
        else
            $display("[FAIL] Test 1");

        // Test 2: XOR with zero
        state_in = 128'h1234567890abcdef1234567890abcdef;
        round_key = 128'h00000000000000000000000000000000;

        #10;

        if (state_out == state_in)
            $display("[PASS] Test 2 - XOR with zero");
        else
            $display("[FAIL] Test 2");

        $display("=== Verification Complete ===");

        $finish;
    end

endmodule

