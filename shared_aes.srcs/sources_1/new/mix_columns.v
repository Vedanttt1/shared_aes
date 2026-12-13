module mix_columns (
    input  [127:0] in,
    output [127:0] out
);

    function [7:0] m2;
        input [7:0] x;
        begin
            if (x[7] == 1'b1)
                m2 = (x << 1) ^ 8'h1b;
            else
                m2 = x << 1;
        end
    endfunction

    function [7:0] m3;
        input [7:0] x;
        begin
            m3 = m2(x) ^ x;
        end
    endfunction

    genvar i;

    generate
        for (i = 0; i < 4; i = i + 1) begin : m_col

            // First byte of column
            assign out[127 - i*32 -: 8] =
                m2(in[127 - i*32 -: 8]) ^
                m3(in[119 - i*32 -: 8]) ^
                   in[111 - i*32 -: 8] ^
                   in[103 - i*32 -: 8];

            // Second byte of column
            assign out[119 - i*32 -: 8] =
                   in[127 - i*32 -: 8] ^
                m2(in[119 - i*32 -: 8]) ^
                m3(in[111 - i*32 -: 8]) ^
                   in[103 - i*32 -: 8];

            // Third byte of column
            assign out[111 - i*32 -: 8] =
                   in[127 - i*32 -: 8] ^
                   in[119 - i*32 -: 8] ^
                m2(in[111 - i*32 -: 8]) ^
                m3(in[103 - i*32 -: 8]);

            // Fourth byte of column
            assign out[103 - i*32 -: 8] =
                m3(in[127 - i*32 -: 8]) ^
                   in[119 - i*32 -: 8] ^
                   in[111 - i*32 -: 8] ^
                m2(in[103 - i*32 -: 8]);

        end
    endgenerate

endmodule