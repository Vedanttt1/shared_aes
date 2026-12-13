module key_expansion(
    input  [127:0] key,
    output [1407:0] round_keys   
);
    wire [31:0] w [0:43];
 
    assign w[0] = key[127:96];
    assign w[1] = key[95:64];
    assign w[2] = key[63:32];
    assign w[3] = key[31:0];
 
    wire [7:0] rcon [1:10];
    assign rcon[1]  = 8'h01;
    assign rcon[2]  = 8'h02;
    assign rcon[3]  = 8'h04;
    assign rcon[4]  = 8'h08;
    assign rcon[5]  = 8'h10;
    assign rcon[6]  = 8'h20;
    assign rcon[7]  = 8'h40;
    assign rcon[8]  = 8'h80;
    assign rcon[9]  = 8'h1b;
    assign rcon[10] = 8'h36;
 
    genvar i;
    generate
        for (i = 4; i < 44; i = i + 1) begin : key_sched
            if (i % 4 == 0) begin : rot_sub
                wire [31:0] rotated = {w[i-1][23:0], w[i-1][31:24]};
                wire [31:0] subbed;
                s_box s0(.a(rotated[31:24]), .c(subbed[31:24]));
                s_box s1(.a(rotated[23:16]), .c(subbed[23:16]));
                s_box s2(.a(rotated[15:8]),  .c(subbed[15:8]));
                s_box s3(.a(rotated[7:0]),   .c(subbed[7:0]));
                assign w[i] = w[i-4] ^ subbed ^ {rcon[i/4], 24'h0};
            end else begin : normal
                assign w[i] = w[i-4] ^ w[i-1];
            end
        end
    endgenerate
 
    genvar j;
    generate
        for (j = 0; j < 11; j = j + 1) begin : rk
            assign round_keys[1407-j*128 -: 128] = {w[j*4], w[j*4+1], w[j*4+2], w[j*4+3]};
        end
    endgenerate
endmodule