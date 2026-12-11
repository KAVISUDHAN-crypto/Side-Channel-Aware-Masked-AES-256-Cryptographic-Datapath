 `timescale 1ns / 1ps

module sub_bytes_tb;

reg  [127:0] state_in;
wire [127:0] state_out;

integer errors;

// Instantiate SubBytes module
sub_bytes uut (
    .state_in(state_in),
    .state_out(state_out)
);

initial begin

    $dumpfile("sub_bytes.vcd");
    $dumpvars(0, sub_bytes_tb);

    errors = 0;

    state_in = 128'h00112233445566778899aabbccddeeff;

    #10;

    $display("Input  : %h", state_in);
    $display("Output : %h", state_out);

    if (state_out === 128'h63cab7040953d051cd60e0e7ba70e18c)
        $display("[PASS] SubBytes test vector verified");
    else begin
        $display("[FAIL] SubBytes output mismatch");
        errors = errors + 1;
    end

    // Test 2: All zero input
    state_in = 128'h00000000000000000000000000000000;

    #10;

    $display("\nInput  : %h", state_in);
    $display("Output : %h", state_out);

    if (state_out === 128'h63636363636363636363636363636363)
        $display("[PASS] All-zero input verified");
    else begin
        $display("[FAIL] All-zero input mismatch");
        errors = errors + 1;
    end

    // Final result
    $display("\n====================================");

    if (errors == 0)
        $display("ALL SUBBYTES TESTS PASSED");
    else
        $display("TESTS FAILED: %0d", errors);

    $display("====================================");

    $finish;

end


endmodule
