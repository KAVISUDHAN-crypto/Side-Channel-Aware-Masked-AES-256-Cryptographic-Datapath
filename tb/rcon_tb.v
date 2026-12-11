`timescale 1ns/1ps

module rcon_tb;

    reg  [3:0] round;
    wire [31:0] rcon_out;

    rcon dut (
        .round(round),
        .rcon_out(rcon_out)
    );

    initial begin

        $dumpfile("rcon.vcd");
        $dumpvars(0, rcon_tb);

        $display("=== AES Rcon Verification ===");

        round = 4'd1;
        #10;
        if (rcon_out == 32'h01000000)
            $display("[PASS] Rcon 1");
        else
            $display("[FAIL] Rcon 1");

        round = 4'd9;
        #10;
        if (rcon_out == 32'h1b000000)
            $display("[PASS] Rcon 9");
        else
            $display("[FAIL] Rcon 9");

        round = 4'd10;
        #10;
        if (rcon_out == 32'h36000000)
            $display("[PASS] Rcon 10");
        else
            $display("[FAIL] Rcon 10");

        $display("=== Verification Complete ===");
        $finish;
    end

endmodule
