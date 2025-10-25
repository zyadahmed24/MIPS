module div_full_adder (
    input wire a,
    input wire b,
    input wire cin,

    output reg s,
    output reg cout
);

always @(*) begin
    s = a ^ b ^ cin;
    cout = ((a & b) | ((a^b) & cin));
end
endmodule

module POSIVER #(parameter WIDTH=32)(
    input wire [WIDTH-1:0] A,

    output wire [WIDTH-1:0] R
);

wire [WIDTH:0] C;
assign C[0] = 1'b1;
genvar i;
generate
    for(i=0; i<WIDTH; i=i+1) begin
        div_full_adder DFF (1'b0, ~A[i], C[i], R[i], C[i+1]);
    end
endgenerate

endmodule

module div_building_block #(parameter WIDTH=32) (
    input wire [WIDTH-1:0] A,
    input wire [WIDTH-1:0] B,

    output reg [WIDTH-1:0] R,
    output reg Cout
);

wire [WIDTH:0] C;
wire [WIDTH-1:0] SUB;
assign C[0] = 1'b1;
genvar i;
generate
    for(i=0; i<WIDTH; i=i+1) begin
        div_full_adder DIVF0 (A[i], ~B[i], C[i], SUB[i], C[i+1]);
    end
endgenerate

always @(*) begin
    Cout = C[WIDTH];
end

always @(*) begin
    if(C[WIDTH]==1'b0) begin
        R = A;
    end
    else begin
        R = SUB;
    end
end
endmodule


module DIVIDER #(parameter WIDTH = 32) (
    input wire [WIDTH-1:0] A,
    input wire [WIDTH-1:0] B,

    output wire [WIDTH-1:0] Q,
    output reg [WIDTH-1:0] R
);

wire [WIDTH-1:0] temp [WIDTH-1:0];
div_building_block #(.WIDTH(WIDTH)) SUB00 ({31'h0,A[WIDTH-1]}, B, temp[0], Q[31]);
div_building_block #(.WIDTH(WIDTH)) SUB01 ({temp[00][WIDTH-2:0],A[WIDTH-1-01]}, B, temp[01], Q[30]);
div_building_block #(.WIDTH(WIDTH)) SUB02 ({temp[01][WIDTH-2:0],A[WIDTH-1-02]}, B, temp[02], Q[29]);
div_building_block #(.WIDTH(WIDTH)) SUB03 ({temp[02][WIDTH-2:0],A[WIDTH-1-03]}, B, temp[03], Q[28]);
div_building_block #(.WIDTH(WIDTH)) SUB04 ({temp[03][WIDTH-2:0],A[WIDTH-1-04]}, B, temp[04], Q[27]);
div_building_block #(.WIDTH(WIDTH)) SUB05 ({temp[04][WIDTH-2:0],A[WIDTH-1-05]}, B, temp[05], Q[26]);
div_building_block #(.WIDTH(WIDTH)) SUB06 ({temp[05][WIDTH-2:0],A[WIDTH-1-06]}, B, temp[06], Q[25]);
div_building_block #(.WIDTH(WIDTH)) SUB07 ({temp[06][WIDTH-2:0],A[WIDTH-1-07]}, B, temp[07], Q[24]);

div_building_block #(.WIDTH(WIDTH)) SUB08 ({temp[07][WIDTH-2:0],A[WIDTH-1-08]}, B, temp[08], Q[23]);
div_building_block #(.WIDTH(WIDTH)) SUB09 ({temp[08][WIDTH-2:0],A[WIDTH-1-09]}, B, temp[09], Q[22]);
div_building_block #(.WIDTH(WIDTH)) SUB10 ({temp[09][WIDTH-2:0],A[WIDTH-1-10]}, B, temp[10], Q[21]);
div_building_block #(.WIDTH(WIDTH)) SUB11 ({temp[10][WIDTH-2:0],A[WIDTH-1-11]}, B, temp[11], Q[20]);
div_building_block #(.WIDTH(WIDTH)) SUB12 ({temp[11][WIDTH-2:0],A[WIDTH-1-12]}, B, temp[12], Q[19]);
div_building_block #(.WIDTH(WIDTH)) SUB13 ({temp[12][WIDTH-2:0],A[WIDTH-1-13]}, B, temp[13], Q[18]);
div_building_block #(.WIDTH(WIDTH)) SUB14 ({temp[13][WIDTH-2:0],A[WIDTH-1-14]}, B, temp[14], Q[17]);
div_building_block #(.WIDTH(WIDTH)) SUB15 ({temp[14][WIDTH-2:0],A[WIDTH-1-15]}, B, temp[15], Q[16]);

div_building_block #(.WIDTH(WIDTH)) SUB16 ({temp[15][WIDTH-2:0],A[WIDTH-1-16]}, B, temp[16], Q[15]);
div_building_block #(.WIDTH(WIDTH)) SUB17 ({temp[16][WIDTH-2:0],A[WIDTH-1-17]}, B, temp[17], Q[14]);
div_building_block #(.WIDTH(WIDTH)) SUB18 ({temp[17][WIDTH-2:0],A[WIDTH-1-18]}, B, temp[18], Q[13]);
div_building_block #(.WIDTH(WIDTH)) SUB19 ({temp[18][WIDTH-2:0],A[WIDTH-1-19]}, B, temp[19], Q[12]);
div_building_block #(.WIDTH(WIDTH)) SUB20 ({temp[19][WIDTH-2:0],A[WIDTH-1-20]}, B, temp[20], Q[11]);
div_building_block #(.WIDTH(WIDTH)) SUB21 ({temp[20][WIDTH-2:0],A[WIDTH-1-21]}, B, temp[21], Q[10]);
div_building_block #(.WIDTH(WIDTH)) SUB22 ({temp[21][WIDTH-2:0],A[WIDTH-1-22]}, B, temp[22], Q[09]);
div_building_block #(.WIDTH(WIDTH)) SUB23 ({temp[22][WIDTH-2:0],A[WIDTH-1-23]}, B, temp[23], Q[08]);

div_building_block #(.WIDTH(WIDTH)) SUB24 ({temp[23][WIDTH-2:0],A[WIDTH-1-24]}, B, temp[24], Q[07]);
div_building_block #(.WIDTH(WIDTH)) SUB25 ({temp[24][WIDTH-2:0],A[WIDTH-1-25]}, B, temp[25], Q[06]);
div_building_block #(.WIDTH(WIDTH)) SUB26 ({temp[25][WIDTH-2:0],A[WIDTH-1-26]}, B, temp[26], Q[05]);
div_building_block #(.WIDTH(WIDTH)) SUB27 ({temp[26][WIDTH-2:0],A[WIDTH-1-27]}, B, temp[27], Q[04]);
div_building_block #(.WIDTH(WIDTH)) SUB28 ({temp[27][WIDTH-2:0],A[WIDTH-1-28]}, B, temp[28], Q[03]);
div_building_block #(.WIDTH(WIDTH)) SUB29 ({temp[28][WIDTH-2:0],A[WIDTH-1-29]}, B, temp[29], Q[02]);
div_building_block #(.WIDTH(WIDTH)) SUB30 ({temp[29][WIDTH-2:0],A[WIDTH-1-30]}, B, temp[30], Q[01]);
div_building_block #(.WIDTH(WIDTH)) SUB31 ({temp[30][WIDTH-2:0],A[WIDTH-1-31]}, B, temp[31], Q[00]);

always @(*) begin
    R = temp[31];
end

endmodule


module SIGNED_DIVIDER #(parameter WIDTH = 32) (
    input wire [WIDTH-1:0] A,
    input wire [WIDTH-1:0] B,

    output reg [WIDTH-1:0] Q_out,
    output reg [WIDTH-1:0] R
);

wire [WIDTH-1:0] Q;

reg result_sign;
always @(*) begin
    result_sign = A[WIDTH-1] ^ B[WIDTH-1];
end

wire [WIDTH-1:0] A_POS;
wire [WIDTH-1:0] B_POS;
POSIVER #(.WIDTH(32)) POSA (A, A_POS);
POSIVER #(.WIDTH(32)) POSB (B, B_POS);


wire [WIDTH-1:0] A_OPER;
wire [WIDTH-1:0] B_OPER;
assign A_OPER = (A[WIDTH-1]) ? A_POS : A;
assign B_OPER = (B[WIDTH-1]) ? B_POS : B;


wire [WIDTH-1:0] temp [WIDTH-1:0];
div_building_block #(.WIDTH(WIDTH)) SUB00 ({31'b0, A_OPER[WIDTH-1]}, B_OPER, temp[0], Q[31]);
div_building_block #(.WIDTH(WIDTH)) SUB01 ({temp[00][WIDTH-2:0],A_OPER[WIDTH-1-01]}, B_OPER, temp[01], Q[30]);
div_building_block #(.WIDTH(WIDTH)) SUB02 ({temp[01][WIDTH-2:0],A_OPER[WIDTH-1-02]}, B_OPER, temp[02], Q[29]);
div_building_block #(.WIDTH(WIDTH)) SUB03 ({temp[02][WIDTH-2:0],A_OPER[WIDTH-1-03]}, B_OPER, temp[03], Q[28]);
div_building_block #(.WIDTH(WIDTH)) SUB04 ({temp[03][WIDTH-2:0],A_OPER[WIDTH-1-04]}, B_OPER, temp[04], Q[27]);
div_building_block #(.WIDTH(WIDTH)) SUB05 ({temp[04][WIDTH-2:0],A_OPER[WIDTH-1-05]}, B_OPER, temp[05], Q[26]);
div_building_block #(.WIDTH(WIDTH)) SUB06 ({temp[05][WIDTH-2:0],A_OPER[WIDTH-1-06]}, B_OPER, temp[06], Q[25]);
div_building_block #(.WIDTH(WIDTH)) SUB07 ({temp[06][WIDTH-2:0],A_OPER[WIDTH-1-07]}, B_OPER, temp[07], Q[24]);

div_building_block #(.WIDTH(WIDTH)) SUB08 ({temp[07][WIDTH-2:0],A_OPER[WIDTH-1-08]}, B_OPER, temp[08], Q[23]);
div_building_block #(.WIDTH(WIDTH)) SUB09 ({temp[08][WIDTH-2:0],A_OPER[WIDTH-1-09]}, B_OPER, temp[09], Q[22]);
div_building_block #(.WIDTH(WIDTH)) SUB10 ({temp[09][WIDTH-2:0],A_OPER[WIDTH-1-10]}, B_OPER, temp[10], Q[21]);
div_building_block #(.WIDTH(WIDTH)) SUB11 ({temp[10][WIDTH-2:0],A_OPER[WIDTH-1-11]}, B_OPER, temp[11], Q[20]);
div_building_block #(.WIDTH(WIDTH)) SUB12 ({temp[11][WIDTH-2:0],A_OPER[WIDTH-1-12]}, B_OPER, temp[12], Q[19]);
div_building_block #(.WIDTH(WIDTH)) SUB13 ({temp[12][WIDTH-2:0],A_OPER[WIDTH-1-13]}, B_OPER, temp[13], Q[18]);
div_building_block #(.WIDTH(WIDTH)) SUB14 ({temp[13][WIDTH-2:0],A_OPER[WIDTH-1-14]}, B_OPER, temp[14], Q[17]);
div_building_block #(.WIDTH(WIDTH)) SUB15 ({temp[14][WIDTH-2:0],A_OPER[WIDTH-1-15]}, B_OPER, temp[15], Q[16]);

div_building_block #(.WIDTH(WIDTH)) SUB16 ({temp[15][WIDTH-2:0],A_OPER[WIDTH-1-16]}, B_OPER, temp[16], Q[15]);
div_building_block #(.WIDTH(WIDTH)) SUB17 ({temp[16][WIDTH-2:0],A_OPER[WIDTH-1-17]}, B_OPER, temp[17], Q[14]);
div_building_block #(.WIDTH(WIDTH)) SUB18 ({temp[17][WIDTH-2:0],A_OPER[WIDTH-1-18]}, B_OPER, temp[18], Q[13]);
div_building_block #(.WIDTH(WIDTH)) SUB19 ({temp[18][WIDTH-2:0],A_OPER[WIDTH-1-19]}, B_OPER, temp[19], Q[12]);
div_building_block #(.WIDTH(WIDTH)) SUB20 ({temp[19][WIDTH-2:0],A_OPER[WIDTH-1-20]}, B_OPER, temp[20], Q[11]);
div_building_block #(.WIDTH(WIDTH)) SUB21 ({temp[20][WIDTH-2:0],A_OPER[WIDTH-1-21]}, B_OPER, temp[21], Q[10]);
div_building_block #(.WIDTH(WIDTH)) SUB22 ({temp[21][WIDTH-2:0],A_OPER[WIDTH-1-22]}, B_OPER, temp[22], Q[09]);
div_building_block #(.WIDTH(WIDTH)) SUB23 ({temp[22][WIDTH-2:0],A_OPER[WIDTH-1-23]}, B_OPER, temp[23], Q[08]);

div_building_block #(.WIDTH(WIDTH)) SUB24 ({temp[23][WIDTH-2:0],A_OPER[WIDTH-1-24]}, B_OPER, temp[24], Q[07]);
div_building_block #(.WIDTH(WIDTH)) SUB25 ({temp[24][WIDTH-2:0],A_OPER[WIDTH-1-25]}, B_OPER, temp[25], Q[06]);
div_building_block #(.WIDTH(WIDTH)) SUB26 ({temp[25][WIDTH-2:0],A_OPER[WIDTH-1-26]}, B_OPER, temp[26], Q[05]);
div_building_block #(.WIDTH(WIDTH)) SUB27 ({temp[26][WIDTH-2:0],A_OPER[WIDTH-1-27]}, B_OPER, temp[27], Q[04]);
div_building_block #(.WIDTH(WIDTH)) SUB28 ({temp[27][WIDTH-2:0],A_OPER[WIDTH-1-28]}, B_OPER, temp[28], Q[03]);
div_building_block #(.WIDTH(WIDTH)) SUB29 ({temp[28][WIDTH-2:0],A_OPER[WIDTH-1-29]}, B_OPER, temp[29], Q[02]);
div_building_block #(.WIDTH(WIDTH)) SUB30 ({temp[29][WIDTH-2:0],A_OPER[WIDTH-1-30]}, B_OPER, temp[30], Q[01]);
div_building_block #(.WIDTH(WIDTH)) SUB31 ({temp[30][WIDTH-2:0],A_OPER[WIDTH-1-31]}, B_OPER, temp[31], Q[00]);

wire [WIDTH-1:0] temp_NEG;
wire [WIDTH-1:0] Q_NEG;
POSIVER #(.WIDTH(32)) POSR (temp[31], temp_NEG);
POSIVER #(.WIDTH(32)) POSQ (Q, Q_NEG);
always @(*) begin
    if(result_sign) begin
        R = temp_NEG;
        Q_out = Q_NEG;
    end
    else begin
        R = temp[31];
        Q_out = Q;
    end
end

endmodule

// module DIV_tb #(parameter WIDTH=32);


// reg [WIDTH-1:0] A;
// reg [WIDTH-1:0] B;
// wire [WIDTH-1:0] Q;
// wire [WIDTH-1:0] R;
// wire cout;

// SIGNED_DIVIDER #(.WIDTH(WIDTH)) DUT(A, B, Q, R);

// initial begin
//     A = 32'b0;
//     B = 32'b0;
//     #(20);
//     A = 32'b0;
//     B = 32'b0;
//     #20;
//     A = 32'hffff_fffB;
//     B = 32'hffff_ffff;
//     #50;
//     $stop;
// end
    
// endmodule

// module SLICED_UNSIGNED_DIV_1 #(parameter WIDTH = 32) (
//     input wire [WIDTH-1:0] A,
//     input wire [WIDTH-1:0] B,

//     output wire [7:0] Q,
//     output reg [WIDTH-1:0] R
// );

// wire [WIDTH-1:0] temp [WIDTH-1:0];
// div_building_block #(.WIDTH(WIDTH)) SUB00 ({31'h0,A[WIDTH-1]}, B, temp[0], Q[7]);
// div_building_block #(.WIDTH(WIDTH)) SUB01 ({temp[00][WIDTH-2:0],A[WIDTH-1-01]}, B, temp[01], Q[6]);
// div_building_block #(.WIDTH(WIDTH)) SUB02 ({temp[01][WIDTH-2:0],A[WIDTH-1-02]}, B, temp[02], Q[5]);
// div_building_block #(.WIDTH(WIDTH)) SUB03 ({temp[02][WIDTH-2:0],A[WIDTH-1-03]}, B, temp[03], Q[4]);
// div_building_block #(.WIDTH(WIDTH)) SUB04 ({temp[03][WIDTH-2:0],A[WIDTH-1-04]}, B, temp[04], Q[3]);
// div_building_block #(.WIDTH(WIDTH)) SUB05 ({temp[04][WIDTH-2:0],A[WIDTH-1-05]}, B, temp[05], Q[2]);
// div_building_block #(.WIDTH(WIDTH)) SUB06 ({temp[05][WIDTH-2:0],A[WIDTH-1-06]}, B, temp[06], Q[1]);
// div_building_block #(.WIDTH(WIDTH)) SUB07 ({temp[06][WIDTH-2:0],A[WIDTH-1-07]}, B, temp[07], Q[0]);

// always @(*) begin
//     R = temp[07];
// end
// endmodule

// module SLICED_UNSIGNED_DIV_2 #(parameter WIDTH = 32) (
//     input wire [WIDTH-1:0] A,
//     input wire [WIDTH-1:0] B,
//     input wire [WIDTH-1:0] income_temp,
//     input wire [7:0] Q_new,

//     output wire [15:0] Q,
//     output reg [WIDTH-1:0] R
// );

// wire [7:0] Q_in;
// wire [WIDTH-1:0] temp [WIDTH-1:0];
// assign temp[07] = income_temp;
// div_building_block #(.WIDTH(WIDTH)) SUB08 ({temp[07][WIDTH-2:0],A[WIDTH-1-08]}, B, temp[08], Q_in[7]);
// div_building_block #(.WIDTH(WIDTH)) SUB09 ({temp[08][WIDTH-2:0],A[WIDTH-1-09]}, B, temp[09], Q_in[6]);
// div_building_block #(.WIDTH(WIDTH)) SUB10 ({temp[09][WIDTH-2:0],A[WIDTH-1-10]}, B, temp[10], Q_in[5]);
// div_building_block #(.WIDTH(WIDTH)) SUB11 ({temp[10][WIDTH-2:0],A[WIDTH-1-11]}, B, temp[11], Q_in[4]);
// div_building_block #(.WIDTH(WIDTH)) SUB12 ({temp[11][WIDTH-2:0],A[WIDTH-1-12]}, B, temp[12], Q_in[3]);
// div_building_block #(.WIDTH(WIDTH)) SUB13 ({temp[12][WIDTH-2:0],A[WIDTH-1-13]}, B, temp[13], Q_in[2]);
// div_building_block #(.WIDTH(WIDTH)) SUB14 ({temp[13][WIDTH-2:0],A[WIDTH-1-14]}, B, temp[14], Q_in[1]);
// div_building_block #(.WIDTH(WIDTH)) SUB15 ({temp[14][WIDTH-2:0],A[WIDTH-1-15]}, B, temp[15], Q_in[0]);

// assign Q = {Q_new, Q_in};
// always @(*) begin
//     R = temp[15];
// end

// endmodule


// module SLICED_UNSIGNED_DIV_3 #(parameter WIDTH = 32) (
//     input wire [WIDTH-1:0] A,
//     input wire [WIDTH-1:0] B,
//     input wire [WIDTH-1:0] income_temp,
//     input wire [15:0] Q_new,

//     output wire [23:0] Q,
//     output reg [WIDTH-1:0] R
// );

// wire [7:0] Q_in;
// wire [WIDTH-1:0] temp [WIDTH-1:0];
// assign temp[15] = income_temp;
// div_building_block #(.WIDTH(WIDTH)) SUB16 ({temp[15][WIDTH-2:0],A[WIDTH-1-16]}, B, temp[16], Q_in[7]);
// div_building_block #(.WIDTH(WIDTH)) SUB17 ({temp[16][WIDTH-2:0],A[WIDTH-1-17]}, B, temp[17], Q_in[6]);
// div_building_block #(.WIDTH(WIDTH)) SUB18 ({temp[17][WIDTH-2:0],A[WIDTH-1-18]}, B, temp[18], Q_in[5]);
// div_building_block #(.WIDTH(WIDTH)) SUB19 ({temp[18][WIDTH-2:0],A[WIDTH-1-19]}, B, temp[19], Q_in[4]);
// div_building_block #(.WIDTH(WIDTH)) SUB20 ({temp[19][WIDTH-2:0],A[WIDTH-1-20]}, B, temp[20], Q_in[3]);
// div_building_block #(.WIDTH(WIDTH)) SUB21 ({temp[20][WIDTH-2:0],A[WIDTH-1-21]}, B, temp[21], Q_in[2]);
// div_building_block #(.WIDTH(WIDTH)) SUB22 ({temp[21][WIDTH-2:0],A[WIDTH-1-22]}, B, temp[22], Q_in[1]);
// div_building_block #(.WIDTH(WIDTH)) SUB23 ({temp[22][WIDTH-2:0],A[WIDTH-1-23]}, B, temp[23], Q_in[0]);

// assign Q = {Q_new, Q_in};
// always @(*) begin
//     R = temp[23];
// end

// endmodule


// module SLICED_UNSIGNED_DIV_4 #(parameter WIDTH = 32) (
//     input wire [WIDTH-1:0] A,
//     input wire [WIDTH-1:0] B,
//     input wire [WIDTH-1:0] income_temp,
//     input wire [23:0] Q_new,

//     output wire [31:0] Q,
//     output wire [7:0] Q,
//     output reg [WIDTH-1:0] R
// );

// wire [7:0] Q_in;
// wire [WIDTH-1:0] temp [WIDTH-1:0];
// assign temp[23] = income_temp;
// div_building_block #(.WIDTH(WIDTH)) SUB24 ({temp[23][WIDTH-2:0],A[WIDTH-1-24]}, B, temp[24], Q[07]);
// div_building_block #(.WIDTH(WIDTH)) SUB25 ({temp[24][WIDTH-2:0],A[WIDTH-1-25]}, B, temp[25], Q[06]);
// div_building_block #(.WIDTH(WIDTH)) SUB26 ({temp[25][WIDTH-2:0],A[WIDTH-1-26]}, B, temp[26], Q[05]);
// div_building_block #(.WIDTH(WIDTH)) SUB27 ({temp[26][WIDTH-2:0],A[WIDTH-1-27]}, B, temp[27], Q[04]);
// div_building_block #(.WIDTH(WIDTH)) SUB28 ({temp[27][WIDTH-2:0],A[WIDTH-1-28]}, B, temp[28], Q[03]);
// div_building_block #(.WIDTH(WIDTH)) SUB29 ({temp[28][WIDTH-2:0],A[WIDTH-1-29]}, B, temp[29], Q[02]);
// div_building_block #(.WIDTH(WIDTH)) SUB30 ({temp[29][WIDTH-2:0],A[WIDTH-1-30]}, B, temp[30], Q[01]);
// div_building_block #(.WIDTH(WIDTH)) SUB31 ({temp[30][WIDTH-2:0],A[WIDTH-1-31]}, B, temp[31], Q[00]);

// assign Q = {Q_new, Q_in};
// always @(*) begin
//     R = temp[31];
// end
// endmodule


// module UNSIGNED_DIV_WRAPER #(parameter WIDTH = 32) (
//     input wire clk, rst,
//     input wire [WIDTH-1:0] A,
//     input wire [WIDTH-1:0] B,

//     output wire [WIDTH-1:0] Q,
//     output wire [WIDTH-1:0] R
// );

// wire [7:0] Q_1;
// wire [7:0] Q_1_reg;
// wire [WIDTH-1:0] R_1;
// SLICED_UNSIGNED_DIV_1 UD1(A, B, Q_1, R_1);
// PIPE_REG#(.WIDTH(8)) DIV_REG_Q1 (clk, rst, 1'b0, 1'b1, Q_1, Q_1_reg);
// PIPE_REG#(.WIDTH(32)) DIV_REG_R1 (clk, rst, 1'b0, 1'b1, R_1, R_1_reg);

// wire [15:0] Q_2;
// wire [15:0] Q_2_reg;
// wire [WIDTH-1:0] R_2;
// SLICED_UNSIGNED_DIV_2 UD2(A, B, Q_1_reg, R_1_reg,  Q_2, R_2);
// PIPE_REG#(.WIDTH(16)) DIV_REG_Q2 (clk, rst, 1'b0, 1'b1, Q_2, Q_2_reg);
// PIPE_REG#(.WIDTH(32)) DIV_REG_R2 (clk, rst, 1'b0, 1'b1, R_2, R_2_reg);

// wire [23:0] Q_3;
// wire [23:0] Q_3_reg;
// wire [WIDTH-1:0] R_3;
// SLICED_UNSIGNED_DIV_3 UD3(A, B, Q_2_reg, R_2_reg,  Q_3, R_3);
// PIPE_REG#(.WIDTH(24)) DIV_REG_Q3 (clk, rst, 1'b0, 1'b1, Q_3, Q_3_reg);
// PIPE_REG#(.WIDTH(32)) DIV_REG_R3 (clk, rst, 1'b0, 1'b1, R_3, R_3_reg);

// SLICED_UNSIGNED_DIV_3 UD3(A, B, Q_3, R_3,  Q, R);
    
// endmodule




// ///////////////////////////////////////////////////////////
// ///////////////////////////////////////////////////////////
// ///////////////////////////////////////////////////////////
// ///////////////////////////////////////////////////////////
// ///////////////////////////////////////////////////////////

// module SLICED_SIGNED_DIV_1 #(parameter WIDTH = 32) (
//     input wire [WIDTH-1:0] A,
//     input wire [WIDTH-1:0] B,

//     output wire [7:0] Q,
//     output reg  [WIDTH-1:0] R,
//     output wire [WIDTH-1:0] A_OPER,
//     output wire [WIDTH-1:0] B_OPER
// );

// wire [WIDTH-1:0] Q;

// reg result_sign;
// always @(*) begin
//     result_sign = A[WIDTH-1] ^ B[WIDTH-1];
// end

// wire [WIDTH-1:0] A_POS;
// wire [WIDTH-1:0] B_POS;
// POSIVER #(.WIDTH(32)) POSA (A, A_POS);
// POSIVER #(.WIDTH(32)) POSB (B, B_POS);


// wire [WIDTH-1:0] A_OPER;
// wire [WIDTH-1:0] B_OPER;
// assign A_OPER = (A[WIDTH-1]) ? A_POS : A;
// assign B_OPER = (B[WIDTH-1]) ? B_POS : B;

// wire [WIDTH-1:0] temp [WIDTH-1:0];
// div_building_block #(.WIDTH(WIDTH)) SUB00 ({31'b0, A_OPER[WIDTH-1]}, B_OPER, temp[0], Q[7]);
// div_building_block #(.WIDTH(WIDTH)) SUB01 ({temp[00][WIDTH-2:0],A_OPER[WIDTH-1-01]}, B_OPER, temp[01], Q[6]);
// div_building_block #(.WIDTH(WIDTH)) SUB02 ({temp[01][WIDTH-2:0],A_OPER[WIDTH-1-02]}, B_OPER, temp[02], Q[5]);
// div_building_block #(.WIDTH(WIDTH)) SUB03 ({temp[02][WIDTH-2:0],A_OPER[WIDTH-1-03]}, B_OPER, temp[03], Q[4]);
// div_building_block #(.WIDTH(WIDTH)) SUB04 ({temp[03][WIDTH-2:0],A_OPER[WIDTH-1-04]}, B_OPER, temp[04], Q[3]);
// div_building_block #(.WIDTH(WIDTH)) SUB05 ({temp[04][WIDTH-2:0],A_OPER[WIDTH-1-05]}, B_OPER, temp[05], Q[2]);
// div_building_block #(.WIDTH(WIDTH)) SUB06 ({temp[05][WIDTH-2:0],A_OPER[WIDTH-1-06]}, B_OPER, temp[06], Q[1]);
// div_building_block #(.WIDTH(WIDTH)) SUB07 ({temp[06][WIDTH-2:0],A_OPER[WIDTH-1-07]}, B_OPER, temp[07], Q[0]);

// always @(*) begin
//     R = temp[07];
// end
// endmodule

// module SLICED_SIGNED_DIV_2 #(parameter WIDTH = 32) (
//     input wire [WIDTH-1:0] A_OPER,
//     input wire [WIDTH-1:0] B_OPER,
//     input wire [WIDTH-1:0] income_temp,
//     input wire [7:0] Q_new,

//     output wire [15:0] Q,
//     output reg [WIDTH-1:0] R
// );

// wire [7:0] Q_in;
// wire [WIDTH-1:0] temp [WIDTH-1:0];
// assign temp[07] = income_temp;
// div_building_block #(.WIDTH(WIDTH)) SUB08 ({temp[07][WIDTH-2:0],A_OPER[WIDTH-1-08]}, B_OPER, temp[08], Q_in[7]);
// div_building_block #(.WIDTH(WIDTH)) SUB09 ({temp[08][WIDTH-2:0],A_OPER[WIDTH-1-09]}, B_OPER, temp[09], Q_in[6]);
// div_building_block #(.WIDTH(WIDTH)) SUB10 ({temp[09][WIDTH-2:0],A_OPER[WIDTH-1-10]}, B_OPER, temp[10], Q_in[5]);
// div_building_block #(.WIDTH(WIDTH)) SUB11 ({temp[10][WIDTH-2:0],A_OPER[WIDTH-1-11]}, B_OPER, temp[11], Q_in[4]);
// div_building_block #(.WIDTH(WIDTH)) SUB12 ({temp[11][WIDTH-2:0],A_OPER[WIDTH-1-12]}, B_OPER, temp[12], Q_in[3]);
// div_building_block #(.WIDTH(WIDTH)) SUB13 ({temp[12][WIDTH-2:0],A_OPER[WIDTH-1-13]}, B_OPER, temp[13], Q_in[2]);
// div_building_block #(.WIDTH(WIDTH)) SUB14 ({temp[13][WIDTH-2:0],A_OPER[WIDTH-1-14]}, B_OPER, temp[14], Q_in[1]);
// div_building_block #(.WIDTH(WIDTH)) SUB15 ({temp[14][WIDTH-2:0],A_OPER[WIDTH-1-15]}, B_OPER, temp[15], Q_in[0]);

// assign Q = {Q_new, Q_in};
// always @(*) begin
//     R = temp[15];
// end

// endmodule


// module SLICED_SIGNED_DIV_3 #(parameter WIDTH = 32) (
//     input wire [WIDTH-1:0] A_OPER,
//     input wire [WIDTH-1:0] B_OPER,
//     input wire [WIDTH-1:0] income_temp,
//     input wire [15:0] Q_new,

//     output wire [23:0] Q,
//     output reg [WIDTH-1:0] R
// );

// wire [7:0] Q_in;
// wire [WIDTH-1:0] temp [WIDTH-1:0];
// assign temp[15] = income_temp;
// div_building_block #(.WIDTH(WIDTH)) SUB16 ({temp[15][WIDTH-2:0],A[WIDTH-1-16]}, B, temp[16], Q_in[7]);
// div_building_block #(.WIDTH(WIDTH)) SUB17 ({temp[16][WIDTH-2:0],A[WIDTH-1-17]}, B, temp[17], Q_in[6]);
// div_building_block #(.WIDTH(WIDTH)) SUB18 ({temp[17][WIDTH-2:0],A[WIDTH-1-18]}, B, temp[18], Q_in[5]);
// div_building_block #(.WIDTH(WIDTH)) SUB19 ({temp[18][WIDTH-2:0],A[WIDTH-1-19]}, B, temp[19], Q_in[4]);
// div_building_block #(.WIDTH(WIDTH)) SUB20 ({temp[19][WIDTH-2:0],A[WIDTH-1-20]}, B, temp[20], Q_in[3]);
// div_building_block #(.WIDTH(WIDTH)) SUB21 ({temp[20][WIDTH-2:0],A[WIDTH-1-21]}, B, temp[21], Q_in[2]);
// div_building_block #(.WIDTH(WIDTH)) SUB22 ({temp[21][WIDTH-2:0],A[WIDTH-1-22]}, B, temp[22], Q_in[1]);
// div_building_block #(.WIDTH(WIDTH)) SUB23 ({temp[22][WIDTH-2:0],A[WIDTH-1-23]}, B, temp[23], Q_in[0]);

// assign Q = {Q_new, Q_in};
// always @(*) begin
//     R = temp[23];
// end

// endmodule


// module SLICED_SIGNED_DIV_4 #(parameter WIDTH = 32) (
//     input wire [WIDTH-1:0] A_OPER,
//     input wire [WIDTH-1:0] B_OPER,
//     input wire [WIDTH-1:0] income_temp,
//     input wire [23:0] Q_new,

//     output wire [31:0] Q_out,
//     output reg [WIDTH-1:0] R
// );

// wire [7:0] Q_in;
// wire [WIDTH-1:0] temp [WIDTH-1:0];
// assign temp[23] = income_temp;
// div_building_block #(.WIDTH(WIDTH)) SUB24 ({temp[23][WIDTH-2:0],A[WIDTH-1-24]}, B, temp[24], Q_in[07]);
// div_building_block #(.WIDTH(WIDTH)) SUB25 ({temp[24][WIDTH-2:0],A[WIDTH-1-25]}, B, temp[25], Q_in[06]);
// div_building_block #(.WIDTH(WIDTH)) SUB26 ({temp[25][WIDTH-2:0],A[WIDTH-1-26]}, B, temp[26], Q_in[05]);
// div_building_block #(.WIDTH(WIDTH)) SUB27 ({temp[26][WIDTH-2:0],A[WIDTH-1-27]}, B, temp[27], Q_in[04]);
// div_building_block #(.WIDTH(WIDTH)) SUB28 ({temp[27][WIDTH-2:0],A[WIDTH-1-28]}, B, temp[28], Q_in[03]);
// div_building_block #(.WIDTH(WIDTH)) SUB29 ({temp[28][WIDTH-2:0],A[WIDTH-1-29]}, B, temp[29], Q_in[02]);
// div_building_block #(.WIDTH(WIDTH)) SUB30 ({temp[29][WIDTH-2:0],A[WIDTH-1-30]}, B, temp[30], Q_in[01]);
// div_building_block #(.WIDTH(WIDTH)) SUB31 ({temp[30][WIDTH-2:0],A[WIDTH-1-31]}, B, temp[31], Q_in[00]);

// wire Q_final;
// assign Q_final = {Q_new, Q_in};

// wire [WIDTH-1:0] temp_NEG;
// wire [WIDTH-1:0] Q_NEG;
// POSIVER #(.WIDTH(32)) POSR (temp[31], temp_NEG);
// POSIVER #(.WIDTH(32)) POSQ (Q_final, Q_NEG);
// always @(*) begin
//     if(result_sign) begin
//         R = temp_NEG;
//         Q_out = Q_NEG;
//     end
//     else begin
//         R = temp[31];
//         Q_out = Q_final;
//     end
// end

// endmodule


// module SIGNED_DIV_WRAPER #(parameter WIDTH = 32) (
//     input wire clk, rst,
//     input wire [WIDTH-1:0] A,
//     input wire [WIDTH-1:0] B,

//     output wire [WIDTH-1:0] Q,
//     output wire [WIDTH-1:0] R
// );

// wire [7:0] Q_1;
// wire [7:0] Q_1_reg;
// wire [WIDTH-1:0] R_1;
// SLICED_SIGNED_DIV_1 UD1(A, B, Q_1, R_1);
// PIPE_REG#(.WIDTH(8)) DIV_REG_Q1 (clk, rst, 1'b0, 1'b1, Q_1, Q_1_reg);
// PIPE_REG#(.WIDTH(32)) DIV_REG_R1 (clk, rst, 1'b0, 1'b1, R_1, R_1_reg);

// wire [15:0] Q_2;
// wire [15:0] Q_2_reg;
// wire [WIDTH-1:0] R_2;
// SLICED_SIGNED_DIV_2 UD2(A, B, Q_1_reg, R_1_reg,  Q_2, R_2);
// PIPE_REG#(.WIDTH(16)) DIV_REG_Q2 (clk, rst, 1'b0, 1'b1, Q_2, Q_2_reg);
// PIPE_REG#(.WIDTH(32)) DIV_REG_R2 (clk, rst, 1'b0, 1'b1, R_2, R_2_reg);

// wire [23:0] Q_3;
// wire [23:0] Q_3_reg;
// wire [WIDTH-1:0] R_3;
// SLICED_SIGNED_DIV_3 UD3(A, B, Q_2_reg, R_2_reg,  Q_3, R_3);
// PIPE_REG#(.WIDTH(24)) DIV_REG_Q3 (clk, rst, 1'b0, 1'b1, Q_3, Q_3_reg);
// PIPE_REG#(.WIDTH(32)) DIV_REG_R3 (clk, rst, 1'b0, 1'b1, R_3, R_3_reg);

// SLICED_SIGNED_DIV_3 UD3(A, B, Q_3, R_3,  Q, R);
    
// endmodule
