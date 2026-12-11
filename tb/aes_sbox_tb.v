`timescale 1ns / 1ps

module aes_sbox_tb;
   
    reg  [7:0] in_byte;
    wire [7:0] out_byte;
    
    integer i;
    integer errors = 0;
    reg [7:0] expected_val;

    // Instantiate Lookup Table S-Box (DUT)
    aes_sbox_lut u_dut (
        .in_byte  (in_byte),
        .out_byte (out_byte)
    );

    // Function: Multiplication in GF(2^8) modulo 0x11B
    function [7:0] gf256_mul;
        input [7:0] a;
        input [7:0] b;
        integer bit_idx;
        reg [7:0] p;
        reg [7:0] aa;
        reg [7:0] bb;
        begin
            p = 8'h00;
            aa = a;
            bb = b;
            for (bit_idx = 0; bit_idx < 8; bit_idx = bit_idx + 1) begin
                if (bb[0])
                    p = p ^ aa;
                if (aa[7])
                    aa = (aa << 1) ^ 8'h1b; // Reduce modulo x^8 + x^4 + x^3 + x + 1
                else
                    aa = aa << 1;
                bb = bb >> 1;
            end
            gf256_mul = p;
        end
    endfunction

    // Function: Compute AES S-Box mathematically (Inverse + Affine)
    function [7:0] calc_aes_sbox;
        input [7:0] x;
        integer k;
        reg [7:0] inv;
        begin
            // 1. Multiplicative inverse via Fermat's Little Theorem: x^(254) in GF(2^8)
            if (x == 8'h00) begin
                inv = 8'h00;
            end else begin
                inv = 8'h01;
                for (k = 0; k < 254; k = k + 1)
                    inv = gf256_mul(inv, x);
            end

            // 2. Affine transformation + XOR 0x63
            calc_aes_sbox[0] = inv[0] ^ inv[4] ^ inv[5] ^ inv[6] ^ inv[7] ^ 1'b1;
            calc_aes_sbox[1] = inv[1] ^ inv[5] ^ inv[6] ^ inv[7] ^ inv[0] ^ 1'b1;
            calc_aes_sbox[2] = inv[2] ^ inv[6] ^ inv[7] ^ inv[0] ^ inv[1] ^ 1'b0;
            calc_aes_sbox[3] = inv[3] ^ inv[7] ^ inv[0] ^ inv[1] ^ inv[2] ^ 1'b0;
            calc_aes_sbox[4] = inv[4] ^ inv[0] ^ inv[1] ^ inv[2] ^ inv[3] ^ 1'b0;
            calc_aes_sbox[5] = inv[5] ^ inv[1] ^ inv[2] ^ inv[3] ^ inv[4] ^ 1'b1;
            calc_aes_sbox[6] = inv[6] ^ inv[2] ^ inv[3] ^ inv[4] ^ inv[5] ^ 1'b1;
            calc_aes_sbox[7] = inv[7] ^ inv[3] ^ inv[4] ^ inv[5] ^ inv[6] ^ 1'b0;
        end
    endfunction
    initial begin
    $dumpfile("sbox.vcd");
    $dumpvars(0, aes_sbox_tb);
    end 
    initial begin
        $display("=== Starting Standalone AES LUT S-Box Verification ===");

        for (i = 0; i < 256; i = i + 1) begin
            in_byte = i[7:0];
            expected_val = calc_aes_sbox(in_byte);
            #10;

            if (out_byte !== expected_val) begin
                $display("[FAIL] Input: 0x%02h | LUT Output: 0x%02h | Expected: 0x%02h",
                         in_byte, out_byte, expected_val);
                errors = errors + 1;
            end
        end

        if (errors == 0) begin
            $display("[PASS] All 256 LUT entries verified against GF(2^8) math!");
        end else begin
            $display("[SUMMARY] Verification failed with %0d errors.", errors);
        end

        $finish;
    end

endmodule
