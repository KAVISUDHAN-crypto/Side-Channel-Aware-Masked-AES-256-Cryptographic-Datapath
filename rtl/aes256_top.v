module aes256_top (
    input  wire         clk,
    input  wire         rst_n,
    input  wire         start,

    input  wire [127:0] plaintext,
    input  wire [255:0] cipher_key,

    output reg  [127:0] ciphertext,
    output wire         busy,
    output wire         done
);

    wire [3:0] round_num;
    wire initial_addkey;
    wire round_enable;
    wire final_round;

    // Key expansion output: 15 x 128 bits
    wire [1919:0] round_keys;

    // Datapath signals
    reg  [127:0] state_reg;
    wire [127:0] current_round_key;
    wire [127:0] round_out;

    // --------------------------------
    // 1. AES Controller
    // --------------------------------

    aes_controller u_controller (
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

    // --------------------------------
    // 2. AES-256 Key Expansion
    // --------------------------------

    key_expansion u_key_expansion (
        .cipher_key(cipher_key),
        .round_keys(round_keys)
    );

    // --------------------------------
    // 3. Select Current Round Key
    // --------------------------------

    assign current_round_key =
        round_keys[1919 - (round_num * 128) -: 128];

    // --------------------------------
    // 4. AES Round Datapath
    // --------------------------------

    aes_round u_aes_round (
        .state_in(state_reg),
        .round_key(current_round_key),
        .final_round(final_round),
        .state_out(round_out)
    );

    // --------------------------------
    // 5. State Register
    // --------------------------------

    always @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin
            state_reg  <= 128'b0;
            ciphertext <= 128'b0;
        end

        else begin

            // Initial AddRoundKey
            if (initial_addkey) begin
                state_reg <= plaintext ^ current_round_key;
            end

            // Execute AES rounds 1 to 14
            else if (round_enable) begin

                state_reg <= round_out;

                // Capture ciphertext after final round
                if (final_round) begin
                    ciphertext <= round_out;
                end

            end

        end

    end

endmodule
