module aes_round (
    input  wire [127:0] state_in,
    input  wire [127:0] round_key,
    input  wire         final_round,
    output wire [127:0] state_out
);

    wire [127:0] sub_bytes_out;
    wire [127:0] shift_rows_out;
    wire [127:0] mix_columns_out;
    wire [127:0] round_state;

    // Stage 1: SubBytes
    sub_bytes u_sub_bytes (
        .state_in(state_in),
        .state_out(sub_bytes_out)
    );

    // Stage 2: ShiftRows
    shift_rows u_shift_rows (
        .state_in(sub_bytes_out),
        .state_out(shift_rows_out)
    );

    // Stage 3: MixColumns
    mix_columns u_mix_columns (
        .state_in(shift_rows_out),
        .state_out(mix_columns_out)
    );

    // Final round bypasses MixColumns
    assign round_state = final_round
                       ? shift_rows_out
                       : mix_columns_out;

    // Stage 4: AddRoundKey
    add_round_key u_add_round_key (
        .state_in(round_state),
        .round_key(round_key),
        .state_out(state_out)
    );

endmodule
