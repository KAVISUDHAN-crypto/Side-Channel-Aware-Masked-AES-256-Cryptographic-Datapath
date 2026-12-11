`timescale 1ns/1ps

module aes_round_tb;

    reg  [127:0] state_in;
    reg  [127:0] round_key;
    reg          final_round;

    wire [127:0] state_out;

    aes_round dut (
        .state_in(state_in),
        .round_key(round_key),
        .final_round(final_round),
        .state_out(state_out)
    );

    initial begin

        $dumpfile("aes_round.vcd");
        $dumpvars(0, aes_round_tb);

        $display("=== AES Round Verification ===");

        // Test 1: Normal round
        state_in = 128'hd4bf5d30e0b452aeb84111f11e2798e5;
        round_key = 128'h00000000000000000000000000000000;
        final_round = 1'b0;

        #10;

        $display("Normal Round Output: %h", state_out);

        // Test 2: Final round (MixColumns bypass)
        state_in = 128'h00112233445566778899aabbccddeeff;
        round_key = 128'h00000000000000000000000000000000;
        final_round = 1'b1;

        #10;

        $display("Final Round Output : %h", state_out);

        $display("=== Verification Complete ===");

        $finish;

    end

endmodule

