module mix_columns (
    input  wire [127:0] state_in,
    output wire [127:0] state_out
);

    // Multiply by 2 in GF(2^8)
    function [7:0] xtime;
        input [7:0] x;
        begin
            xtime = (x << 1) ^ (x[7] ? 8'h1b : 8'h00);
        end
    endfunction

    // Multiply by 3 in GF(2^8)
    function [7:0] mul3;
        input [7:0] x;
        begin
            mul3 = xtime(x) ^ x;
        end
    endfunction

    // Column 0
    assign state_out[127:120] =
        xtime(state_in[127:120]) ^
        mul3(state_in[119:112]) ^
        state_in[111:104] ^
        state_in[103:96];

    assign state_out[119:112] =
        state_in[127:120] ^
        xtime(state_in[119:112]) ^
        mul3(state_in[111:104]) ^
        state_in[103:96];

    assign state_out[111:104] =
        state_in[127:120] ^
        state_in[119:112] ^
        xtime(state_in[111:104]) ^
        mul3(state_in[103:96]);

    assign state_out[103:96] =
        mul3(state_in[127:120]) ^
        state_in[119:112] ^
        state_in[111:104] ^
        xtime(state_in[103:96]);

    // Column 1
    assign state_out[95:88] =
        xtime(state_in[95:88]) ^
        mul3(state_in[87:80]) ^
        state_in[79:72] ^
        state_in[71:64];

    assign state_out[87:80] =
        state_in[95:88] ^
        xtime(state_in[87:80]) ^
        mul3(state_in[79:72]) ^
        state_in[71:64];

    assign state_out[79:72] =
        state_in[95:88] ^
        state_in[87:80] ^
        xtime(state_in[79:72]) ^
        mul3(state_in[71:64]);

    assign state_out[71:64] =
        mul3(state_in[95:88]) ^
        state_in[87:80] ^
        state_in[79:72] ^
        xtime(state_in[71:64]);

    // Column 2
    assign state_out[63:56] =
        xtime(state_in[63:56]) ^
        mul3(state_in[55:48]) ^
        state_in[47:40] ^
        state_in[39:32];

    assign state_out[55:48] =
        state_in[63:56] ^
        xtime(state_in[55:48]) ^
        mul3(state_in[47:40]) ^
        state_in[39:32];

    assign state_out[47:40] =
        state_in[63:56] ^
        state_in[55:48] ^
        xtime(state_in[47:40]) ^
        mul3(state_in[39:32]);

    assign state_out[39:32] =
        mul3(state_in[63:56]) ^
        state_in[55:48] ^
        state_in[47:40] ^
        xtime(state_in[39:32]);

    // Column 3
    assign state_out[31:24] =
        xtime(state_in[31:24]) ^
        mul3(state_in[23:16]) ^
        state_in[15:8] ^
        state_in[7:0];

    assign state_out[23:16] =
        state_in[31:24] ^
        xtime(state_in[23:16]) ^
        mul3(state_in[15:8]) ^
        state_in[7:0];

    assign state_out[15:8] =
        state_in[31:24] ^
        state_in[23:16] ^
        xtime(state_in[15:8]) ^
        mul3(state_in[7:0]);

    assign state_out[7:0] =
        mul3(state_in[31:24]) ^
        state_in[23:16] ^
        state_in[15:8] ^
        xtime(state_in[7:0]);

endmodule
