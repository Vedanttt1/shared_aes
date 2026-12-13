module inv_mix_columns (
    input  [127:0] in,
    output [127:0] out
);
    function [7:0] m2; 
        input [7:0] x;
        begin
            if (x[7] == 1)
                m2 = (x << 1) ^ 8'h1b;
            else
                m2 = x << 1;
        end
    endfunction
 
    function [7:0] m9;
        input [7:0] x;
        begin
            m9 = m2(m2(m2(x))) ^ x;
        end
    endfunction
 
    function [7:0] m11;
        input [7:0] x;
        begin
            m11 = m2(m2(m2(x))) ^ m2(x) ^ x;
        end
    endfunction
 
    function [7:0] m13;
        input [7:0] x;
        begin
            m13 = m2(m2(m2(x))) ^ m2(m2(x)) ^ x;
        end
    endfunction
 
    function [7:0] m14;
        input [7:0] x;
        begin
            m14 = m2(m2(m2(x))) ^ m2(m2(x)) ^ m2(x);
        end
    endfunction
 
    genvar i;
    generate
        for (i = 0; i < 4; i = i + 1) begin : im_col
            assign out[(i*32+24) +: 8] = m14(in[(i*32+24) +: 8]) ^ m11(in[(i*32+16) +: 8]) ^ m13(in[(i*32+8) +: 8]) ^ m9(in[(i*32+0) +: 8]);
            assign out[(i*32+16) +: 8] = m9(in[(i*32+24) +: 8])  ^ m14(in[(i*32+16) +: 8]) ^ m11(in[(i*32+8) +: 8]) ^ m13(in[(i*32+0) +: 8]);
            assign out[(i*32+8)  +: 8] = m13(in[(i*32+24) +: 8]) ^ m9(in[(i*32+16) +: 8])  ^ m14(in[(i*32+8) +: 8]) ^ m11(in[(i*32+0) +: 8]);
            assign out[(i*32+0)  +: 8] = m11(in[(i*32+24) +: 8]) ^ m13(in[(i*32+16) +: 8]) ^ m9(in[(i*32+8) +: 8])  ^ m14(in[(i*32+0) +: 8]);
        end
    endgenerate
endmodule