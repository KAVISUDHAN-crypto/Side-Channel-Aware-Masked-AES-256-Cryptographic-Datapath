`timescale 1ns/1ps

module aes_controller_tb;

    reg clk;
    reg rst_n;
    reg start;

    wire [3:0] round_num;
    wire initial_addkey;
    wire round_enable;
    wire final_round;
    wire busy;
    wire done;

    aes_controller dut (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
        .round_num(round_num),
        .initial_addkey(initial_addkey),
        .round_enable(round_enable),
        .final_round(final_round),
        .busy(busy),
        .done(done)
    );

    // Clock generation
    always #5 clk = ~clk;

    initial begin

        $dumpfile("aes_controller.vcd");
        $dumpvars(0, aes_controller_tb);

        clk = 0;
        rst_n = 0;
        start = 0;

        #12;
        rst_n = 1;

        #10;
        start = 1;

        #10;
        start = 0;

        // Monitor controller operation
        repeat (20) begin
            @(posedge clk);
            #1;

            $display(
                "Round=%0d | INIT=%b | ENABLE=%b | FINAL=%b | BUSY=%b | DONE=%b",
                round_num,
                initial_addkey,
                round_enable,
                final_round,
                busy,
                done
            );
        end

        $finish;

    end

endmodule

