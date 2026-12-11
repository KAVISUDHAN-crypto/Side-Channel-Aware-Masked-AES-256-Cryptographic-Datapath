module rot_word (
    input  wire [31:0] word_in,
    output wire [31:0] word_out
);

    // Rotate left by 8 bits (one byte)
    assign word_out = {word_in[23:0], word_in[31:24]};

endmodule
