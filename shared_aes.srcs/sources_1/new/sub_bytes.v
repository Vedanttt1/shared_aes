module sub_bytes(
    input  [127:0] state_in,
    output [127:0] state_out
);

    s_box s0 (.a(state_in[127:120]), .c(state_out[127:120]));
    s_box s1 (.a(state_in[119:112]), .c(state_out[119:112]));
    s_box s2 (.a(state_in[111:104]), .c(state_out[111:104]));
    s_box s3 (.a(state_in[103:96]),  .c(state_out[103:96]));

    s_box s4 (.a(state_in[95:88]),   .c(state_out[95:88]));
    s_box s5 (.a(state_in[87:80]),   .c(state_out[87:80]));
    s_box s6 (.a(state_in[79:72]),   .c(state_out[79:72]));
    s_box s7 (.a(state_in[71:64]),   .c(state_out[71:64]));

    s_box s8 (.a(state_in[63:56]),   .c(state_out[63:56]));
    s_box s9 (.a(state_in[55:48]),   .c(state_out[55:48]));
    s_box s10(.a(state_in[47:40]),   .c(state_out[47:40]));
    s_box s11(.a(state_in[39:32]),   .c(state_out[39:32]));

    s_box s12(.a(state_in[31:24]),   .c(state_out[31:24]));
    s_box s13(.a(state_in[23:16]),   .c(state_out[23:16]));
    s_box s14(.a(state_in[15:8]),    .c(state_out[15:8]));
    s_box s15(.a(state_in[7:0]),     .c(state_out[7:0]));

endmodule