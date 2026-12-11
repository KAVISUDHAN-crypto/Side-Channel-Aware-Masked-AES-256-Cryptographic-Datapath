module sub_word (
    input  wire [31:0] word_in,
    output wire [31:0] word_out
);

    aes_sbox_lut sbox0 (
        .in_byte(word_in[31:24]),
        .out_byte(word_out[31:24])
    );

    aes_sbox_lut sbox1 (
        .in_byte(word_in[23:16]),
        .out_byte(word_out[23:16])
    );

    aes_sbox_lut sbox2 (
        .in_byte(word_in[15:8]),
        .out_byte(word_out[15:8])
    );

    aes_sbox_lut sbox3 (
        .in_byte(word_in[7:0]),
        .out_byte(word_out[7:0])
    );

endmodule
