


module shared_aes(
    input         clk,
    input         reset,
    input         start,
    input         mode,          // 0 = encryption, 1 = decryption

    input  [127:0] data_in,
    input  [127:0] key,

    output reg [127:0] data_out,
    output reg         done
);

    //========================================================
    // MODE REGISTER
    //========================================================

    reg mode_reg;

    //========================================================
    // AES STATE REGISTER
    //========================================================

    reg [127:0] state_reg;

    //========================================================
    // ROUND COUNTER
    //========================================================

    reg [3:0] round;

    //========================================================
    // FSM STATES
    //========================================================

    localparam IDLE  = 3'd0;
    localparam INIT  = 3'd1;
    localparam ROUND = 3'd2;
    localparam FINAL = 3'd3;
    localparam DONE  = 3'd4;

    reg [2:0] current_state;

    //========================================================
    // ROUND KEYS
    //========================================================

    wire [1407:0] round_keys;

    key_expansion key_exp (
        .key(key),
        .round_keys(round_keys)
    );

    //========================================================
    // SELECTED ROUND KEY
    //========================================================

    reg [127:0] selected_key;

    always @(*) begin

        case(round)

            4'd0:
                selected_key = round_keys[1407:1280];

            4'd1:
                selected_key = round_keys[1279:1152];

            4'd2:
                selected_key = round_keys[1151:1024];

            4'd3:
                selected_key = round_keys[1023:896];

            4'd4:
                selected_key = round_keys[895:768];

            4'd5:
                selected_key = round_keys[767:640];

            4'd6:
                selected_key = round_keys[639:512];

            4'd7:
                selected_key = round_keys[511:384];

            4'd8:
                selected_key = round_keys[383:256];

            4'd9:
                selected_key = round_keys[255:128];

            4'd10:
                selected_key = round_keys[127:0];

            default:
                selected_key = 128'h0;

        endcase

    end

    //========================================================
    // ENCRYPTION DATAPATH
    //========================================================

    wire [127:0] enc_subbytes_out;
    wire [127:0] enc_shiftrows_out;
    wire [127:0] enc_mixcolumns_out;
    wire [127:0] enc_round_out;

    sub_bytes enc_subbytes (
        .state_in(state_reg),
        .state_out(enc_subbytes_out)
    );

    shift_rows enc_shiftrows (
        .state_in(enc_subbytes_out),
        .state_out(enc_shiftrows_out)
    );

    mix_columns enc_mixcolumns (
        .in(enc_shiftrows_out),
        .out(enc_mixcolumns_out)
    );

    //========================================================
    // DECRYPTION DATAPATH
    //========================================================

    wire [127:0] dec_inv_shiftrows_out;
    wire [127:0] dec_inv_subbytes_out;
    wire [127:0] dec_addkey_out;
    wire [127:0] dec_inv_mixcolumns_out;
    wire [127:0] dec_round_out;

    inv_shift_rows dec_inv_shiftrows (
        .state_in(state_reg),
        .state_out(dec_inv_shiftrows_out)
    );

    inv_sub_bytes dec_inv_subbytes (
        .data_in(dec_inv_shiftrows_out),
        .data_out(dec_inv_subbytes_out)
    );

    //========================================================
    // SHARED ADD ROUND KEY
    //========================================================

    add_round_key shared_add_round_key (
        .state_in(dec_inv_subbytes_out),
        .round_key(selected_key),
        .state_out(dec_addkey_out)
    );

    //========================================================
    // INVERSE MIX COLUMNS
    //========================================================

    inv_mix_columns dec_inv_mixcolumns (
        .in(dec_addkey_out),
        .out(dec_inv_mixcolumns_out)
    );

    assign dec_round_out = dec_inv_mixcolumns_out;

    //========================================================
    // ENCRYPTION ROUND RESULT
    //========================================================

    wire [127:0] enc_addkey_out;

    /*
       Encryption:
       SubBytes
          |
       ShiftRows
          |
       MixColumns
          |
       AddRoundKey
    */

    assign enc_round_out =
        enc_mixcolumns_out ^ selected_key;

    //========================================================
    // FINAL ENCRYPTION ROUND
    //========================================================

    wire [127:0] enc_final_subbytes;
    wire [127:0] enc_final_shiftrows;
    wire [127:0] enc_final_out;

    sub_bytes enc_final_subbytes_module (
        .state_in(state_reg),
        .state_out(enc_final_subbytes)
    );

    shift_rows enc_final_shiftrows_module (
        .state_in(enc_final_subbytes),
        .state_out(enc_final_shiftrows)
    );

    assign enc_final_out =
        enc_final_shiftrows ^ selected_key;

    //========================================================
    // FINAL DECRYPTION ROUND
    //========================================================

    wire [127:0] dec_final_inv_shiftrows;
    wire [127:0] dec_final_inv_subbytes;
    wire [127:0] dec_final_out;

    inv_shift_rows dec_final_inv_shiftrows_module (
        .state_in(state_reg),
        .state_out(dec_final_inv_shiftrows)
    );

    inv_sub_bytes dec_final_inv_subbytes_module (
        .data_in(dec_final_inv_shiftrows),
        .data_out(dec_final_inv_subbytes)
    );

    assign dec_final_out =
        dec_final_inv_subbytes ^ selected_key;

    //========================================================
    // FSM
    //========================================================

    always @(posedge clk or posedge reset) begin

        if(reset) begin

            current_state <= IDLE;
            state_reg     <= 128'h0;
            round         <= 4'd0;
            mode_reg      <= 1'b0;
            data_out      <= 128'h0;
            done          <= 1'b0;

        end

        else begin

            // Default
            done <= 1'b0;

            case(current_state)

                //================================================
                // IDLE
                //================================================

                IDLE: begin

                    if(start) begin

                        mode_reg <= mode;

                        state_reg <= data_in;

                        current_state <= INIT;

                    end

                end


                //================================================
                // INITIAL ADD ROUND KEY
                //================================================

                INIT: begin

                    if(mode_reg == 1'b0) begin

                        // Encryption:
                        // Initial AddRoundKey uses K0

                        state_reg <= state_reg ^
                                     round_keys[1407:1280];

                        round <= 4'd1;

                    end

                    else begin

                        // Decryption:
                        // Initial AddRoundKey uses K10

                        state_reg <= state_reg ^
                                     round_keys[127:0];

                        round <= 4'd9;

                    end

                    current_state <= ROUND;

                end


                //================================================
                // NORMAL ROUNDS
                //================================================

                ROUND: begin

                    if(mode_reg == 1'b0) begin

                        //========================================
                        // ENCRYPTION
                        //========================================

                        state_reg <= enc_round_out;

                        if(round == 4'd9) begin

                            round <= 4'd10;

                            current_state <= FINAL;

                        end

                        else begin

                            round <= round + 1'b1;

                        end

                    end

                    else begin

                        //========================================
                        // DECRYPTION
                        //========================================

                        state_reg <= dec_round_out;

                        if(round == 4'd1) begin

                            round <= 4'd0;

                            current_state <= FINAL;

                        end

                        else begin

                            round <= round - 1'b1;

                        end

                    end

                end


                //================================================
                // FINAL ROUND
                //================================================

                FINAL: begin

                    if(mode_reg == 1'b0) begin

                        // Encryption final round:
                        //
                        // SubBytes
                        // ShiftRows
                        // AddRoundKey K10

                        data_out <= enc_final_out;

                    end

                    else begin

                        // Decryption final round:
                        //
                        // InvShiftRows
                        // InvSubBytes
                        // AddRoundKey K0

                        data_out <= dec_final_out;

                    end

                    current_state <= DONE;

                end


                //================================================
                // DONE
                //================================================

                DONE: begin

                    done <= 1'b1;

                    current_state <= IDLE;

                end


                //================================================
                // DEFAULT
                //================================================

                default: begin

                    current_state <= IDLE;

                end

            endcase

        end

    end

endmodule