`timescale 1ns/1ps

module rot_word_tb;

    reg  [31:0] word_in;
    wire [31:0] word_out;

    rot_word dut (
        .word_in(word_in),
        .word_out(word_out)
    );

    initial begin

        $dumpfile("rot_word.vcd");
        $dumpvars(0, rot_word_tb);

        $display("=== AES RotWord Verification ===");

        // Test 1
        word_in = 32'h09cf4f3c;
        #10;

        $display("Input  : %h", word_in);
        $display("Output : %h", word_out);

        if (word_out == 32'hcf4f3c09)
            $display("[PASS] Test 1");
        else
            $display("[FAIL] Test 1");

        // Test 2
        word_in = 32'h12345678;
        #10;

        if (word_out == 32'h34567812)
            $display("[PASS] Test 2");
        else
            $display("[FAIL] Test 2");

        $display("=== Verification Complete ===");

        $finish;
    end

endmodule
