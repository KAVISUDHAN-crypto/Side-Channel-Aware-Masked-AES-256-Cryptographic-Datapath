`timescale 1ns / 1ps

module mix_columns_tb;

    reg  [127:0] state_in;
    wire [127:0] state_out;

    mix_columns uut (
        .state_in(state_in),
        .state_out(state_out)
    );

    initial begin

        $dumpfile("mix_columns.vcd");
        $dumpvars(0, mix_columns_tb);

        $display("AES MixColumns Verification");

        // FIPS-197 test vector
        state_in = 128'hd4bf5d30e0b452aeb84111f11e2798e5;

        #10;

        $display("Input  : %h", state_in);
        $display("Output : %h", state_out);

        if (state_out === 128'h046681e5e0cb199a48f8d37a2806264c)
            $display("[PASS] MixColumns verified");
        else
            $display("[FAIL] MixColumns mismatch");

        #10;
        $finish;

    end

endmodule
