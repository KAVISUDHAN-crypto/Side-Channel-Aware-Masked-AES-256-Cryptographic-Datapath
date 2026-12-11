module key_expansion (
    input  wire [255:0] cipher_key,
    output wire [1919:0] round_keys
);

    // 60 words, each 32 bits
    wire [31:0] w [0:59];

    // Initial 8 words from the 256-bit key
    genvar i;

    generate
        for (i = 0; i < 8; i = i + 1) begin : INITIAL_WORDS
            assign w[i] = cipher_key[255 - 32*i -: 32];
        end
    endgenerate

    // AES-256 key expansion
    generate
        for (i = 8; i < 60; i = i + 1) begin : KEY_WORDS

            if (i % 8 == 0) begin : ROT_SUB_RCON

                wire [31:0] rotated_word;
                wire [31:0] substituted_word;

                // RotWord
                assign rotated_word = {
                    w[i-1][23:0],
                    w[i-1][31:24]
                };

                // SubWord
                sub_word u_sub_word (
                    .word_in(rotated_word),
                    .word_out(substituted_word)
                );

                // XOR with Rcon
                assign w[i] = w[i-8] ^
                              substituted_word ^
                              get_rcon(i/8);

            end

            else if (i % 8 == 4) begin : SUB_WORD_ONLY

                wire [31:0] substituted_word;

                sub_word u_sub_word (
                    .word_in(w[i-1]),
                    .word_out(substituted_word)
                );

                assign w[i] = w[i-8] ^ substituted_word;

            end

            else begin : NORMAL_WORD

                assign w[i] = w[i-8] ^ w[i-1];

            end

        end
    endgenerate

    // Rcon lookup
    function [31:0] get_rcon;
        input integer round;
        begin
            case (round)
                1: get_rcon = 32'h01000000;
                2: get_rcon = 32'h02000000;
                3: get_rcon = 32'h04000000;
                4: get_rcon = 32'h08000000;
                5: get_rcon = 32'h10000000;
                6: get_rcon = 32'h20000000;
                7: get_rcon = 32'h40000000;
                default: get_rcon = 32'h00000000;
            endcase
        end
    endfunction

    // Combine four 32-bit words into each 128-bit round key
    genvar j;

    generate
        for (j = 0; j < 15; j = j + 1) begin : ROUND_KEY_OUTPUT

            assign round_keys[1919 - 128*j -: 128] = {
                w[4*j],
                w[4*j+1],
                w[4*j+2],
                w[4*j+3]
            };

        end
    endgenerate

endmodule
