`timescale 1ns / 1ps

module shift_rows_tb;

    reg  [127:0] state_in;
    wire [127:0] state_out;

    shift_rows uut (
        .state_in(state_in),
        .state_out(state_out)
    );

    initial begin

        $dumpfile("shift_rows.vcd");
        $dumpvars(0, shift_rows_tb);

        $display("AES ShiftRows Verification");

        state_in = 128'h000102030405060708090a0b0c0d0e0f;

        #10;

        $display("Input  : %h", state_in);
        $display("Output : %h", state_out);

        if (state_out === 128'h00050a0f04090e03080d02070c01060b)
            $display("[PASS] ShiftRows verified");
        else
            $display("[FAIL] ShiftRows mismatch");

        #10;
        $finish;

    end

endmodule
