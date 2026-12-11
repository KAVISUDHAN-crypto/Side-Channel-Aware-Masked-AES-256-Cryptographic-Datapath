`timescale 1ns/1ps

module sub_word_tb;

    reg  [31:0] word_in;
    wire [31:0] word_out;

    sub_word dut (
        .word_in(word_in),
        .word_out(word_out)
    );

    initial begin

        $dumpfile("sub_word.vcd");
        $dumpvars(0, sub_word_tb);

        $display("=== AES SubWord Verification ===");

        // Test 1
        word_in = 32'h09cf4f3c;
        #10;

        $display("Input  : %h", word_in);
        $display("Output : %h", word_out);

        if (word_out == 32'h018a84eb)
            $display("[PASS] Test 1");
        else
            $display("[FAIL] Test 1");

        // Test 2
        word_in = 32'h00000000;
        #10;

        if (word_out == 32'h63636363)
            $display("[PASS] Test 2");
        else
            $display("[FAIL] Test 2");

        $display("=== Verification Complete ===");

        $finish;
    end

endmodule
