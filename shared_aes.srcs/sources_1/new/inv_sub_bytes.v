module inv_sub_bytes (
    input  [127:0] data_in,
    output [127:0] data_out
);

wire [7:0] b0,  b1,  b2,  b3;
wire [7:0] b4,  b5,  b6,  b7;
wire [7:0] b8,  b9,  b10, b11;
wire [7:0] b12, b13, b14, b15;

assign b0  = data_in[127:120];
assign b1  = data_in[119:112];
assign b2  = data_in[111:104];
assign b3  = data_in[103:96];

assign b4  = data_in[95:88];
assign b5  = data_in[87:80];
assign b6  = data_in[79:72];
assign b7  = data_in[71:64];

assign b8  = data_in[63:56];
assign b9  = data_in[55:48];
assign b10 = data_in[47:40];
assign b11 = data_in[39:32];

assign b12 = data_in[31:24];
assign b13 = data_in[23:16];
assign b14 = data_in[15:8];
assign b15 = data_in[7:0];

wire [7:0] o0,  o1,  o2,  o3;
wire [7:0] o4,  o5,  o6,  o7;
wire [7:0] o8,  o9,  o10, o11;
wire [7:0] o12, o13, o14, o15;

inv_s_box s0  (.a(b0),  .c(o0));
inv_s_box s1  (.a(b1),  .c(o1));
inv_s_box s2  (.a(b2),  .c(o2));
inv_s_box s3  (.a(b3),  .c(o3));

inv_s_box s4  (.a(b4),  .c(o4));
inv_s_box s5  (.a(b5),  .c(o5));
inv_s_box s6  (.a(b6),  .c(o6));
inv_s_box s7  (.a(b7),  .c(o7));

inv_s_box s8  (.a(b8),  .c(o8));
inv_s_box s9  (.a(b9),  .c(o9));
inv_s_box s10 (.a(b10), .c(o10));
inv_s_box s11 (.a(b11), .c(o11));

inv_s_box s12 (.a(b12), .c(o12));
inv_s_box s13 (.a(b13), .c(o13));
inv_s_box s14 (.a(b14), .c(o14));
inv_s_box s15 (.a(b15), .c(o15));

assign data_out = {
    o0,  o1,  o2,  o3,
    o4,  o5,  o6,  o7,
    o8,  o9,  o10, o11,
    o12, o13, o14, o15
};

endmodule