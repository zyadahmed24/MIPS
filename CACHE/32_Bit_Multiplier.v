`timescale 1ns/1ps
module FullAdder(
    input wire a,b,cin,
    output reg sum,cout
);

always @(*) begin
    sum = a ^ b ^ cin;
end

always @(*) begin
    cout = ((a^b)&cin) | (a&b);
end
endmodule

module multiplier #(parameter WIDTH = 32)(
    input wire [WIDTH-1:0]A,
    input wire B,
    
    output reg [WIDTH-1:0] C
);

always@(*) begin
    C = A & {WIDTH{B}};
end
endmodule 

module CSA #(parameter WIDTH = 64)(
    input wire [WIDTH-1:0] X, 
    input wire [WIDTH-1:0] Y,
    input wire [WIDTH-1:0] Z,
    
    output wire [WIDTH-1:0] S,
    output wire [WIDTH-1:0] C
);
wire [WIDTH-1:0] c_reg;
genvar i;
generate
    for(i=0; i<WIDTH; i=i+1) begin
        FullAdder FA0 (X[i], Y[i], Z[i], S[i], c_reg[i]);
    end
endgenerate
assign C = {c_reg[WIDTH-2:0], 1'b0};
endmodule







module WallaceTree #(parameter WIDTH=32, SORUS=0) (
    input wire [WIDTH-1:0] A,
    input wire [WIDTH-1:0] B,

    output reg [(2*WIDTH)-1:0] R    
);

wire [WIDTH-1:0] temp [WIDTH-1:0];
wire [(2*WIDTH)-1:0] extend_temp [WIDTH-1:0];
wire [(2*WIDTH)-1:0] AB [WIDTH-1:0];
wire [(2*WIDTH)-1:0] S [WIDTH-1:0];
wire [(2*WIDTH)-1:0] C [WIDTH-1:0];

genvar i;
generate
    for(i=0; i<WIDTH; i=i+1) begin
        multiplier #(.WIDTH(WIDTH)) MUL0 (A , B[i], temp[i]);
        if(SORUS==0) begin
            assign extend_temp[i] = {{WIDTH{1'b0}}, temp[i]};
        end
        else begin
            assign extend_temp[i] = {{WIDTH{temp[i][WIDTH-1]}}, temp[i]};
        end
        assign AB[i] = extend_temp[i]<<i;
    end
endgenerate

CSA #(.WIDTH(2*WIDTH)) STG1__0(AB[ 0],  AB[ 1], AB[ 2], S[ 0], C[ 0]);
CSA #(.WIDTH(2*WIDTH)) STG1__1(AB[ 3],  AB[ 4], AB[ 5], S[ 1], C[ 1]);
CSA #(.WIDTH(2*WIDTH)) STG1__2(AB[ 6],  AB[ 7], AB[ 8], S[ 2], C[ 2]);
CSA #(.WIDTH(2*WIDTH)) STG1__3(AB[ 9],  AB[10], AB[11], S[ 3], C[ 3]);
CSA #(.WIDTH(2*WIDTH)) STG1__4(AB[12],  AB[13], AB[14], S[ 4], C[ 4]);
CSA #(.WIDTH(2*WIDTH)) STG1__5(AB[15],  AB[16], AB[17], S[ 5], C[ 5]);
CSA #(.WIDTH(2*WIDTH)) STG1__6(AB[18],  AB[19], AB[20], S[ 6], C[ 6]);
CSA #(.WIDTH(2*WIDTH)) STG1__7(AB[21],  AB[22], AB[23], S[ 7], C[ 7]);
CSA #(.WIDTH(2*WIDTH)) STG1__8(AB[24],  AB[25], AB[26], S[ 8], C[ 8]);
CSA #(.WIDTH(2*WIDTH)) STG1__9(AB[27],  AB[28], AB[29], S[ 9], C[ 9]);
if(SORUS==0) begin
    CSA #(.WIDTH(2*WIDTH)) STG1_10(AB[30],  AB[31],  64'b0, S[10], C[10]);
end
else begin
    CSA #(.WIDTH(2*WIDTH)) STG1_10(AB[30],  ~AB[31],  64'h1, S[10], C[10]);
end



CSA #(.WIDTH(2*WIDTH)) STG2_0(S[ 0], C[ 0],  S[ 1], S[11], C[11]);
CSA #(.WIDTH(2*WIDTH)) STG2_1(C[ 1], S[ 2],  C[ 2], S[12], C[12]);
CSA #(.WIDTH(2*WIDTH)) STG2_2(S[ 3], C[ 3],  S[ 4], S[13], C[13]);
CSA #(.WIDTH(2*WIDTH)) STG2_3(C[ 4], S[ 5],  C[ 5], S[14], C[14]);
CSA #(.WIDTH(2*WIDTH)) STG2_4(S[ 6], C[ 6],  S[ 7], S[15], C[15]);
CSA #(.WIDTH(2*WIDTH)) STG2_5(C[ 7], S[ 8],  C[ 8], S[16], C[16]);
CSA #(.WIDTH(2*WIDTH)) STG2_6(S[ 9], C[ 9],  S[10], S[17], C[17]);


CSA #(.WIDTH(2*WIDTH)) STG3_0(C[10], S[11], C[11], S[18], C[18]);
CSA #(.WIDTH(2*WIDTH)) STG3_1(S[12], C[12], S[13], S[19], C[19]);
CSA #(.WIDTH(2*WIDTH)) STG3_2(C[13], S[14], C[14], S[20], C[20]);
CSA #(.WIDTH(2*WIDTH)) STG3_3(S[15], C[15], S[16], S[21], C[21]);
CSA #(.WIDTH(2*WIDTH)) STG3_4(C[16], S[17], C[17], S[22], C[22]);


CSA #(.WIDTH(2*WIDTH)) STG4_0(S[18], C[18], S[19], S[23], C[23]);
CSA #(.WIDTH(2*WIDTH)) STG4_1(C[19], S[20], C[20], S[24], C[24]);
CSA #(.WIDTH(2*WIDTH)) STG4_2(S[21], C[21], S[22], S[25], C[25]);


CSA #(.WIDTH(2*WIDTH)) STG5_0(C[22], S[23], C[23], S[26], C[26]);
CSA #(.WIDTH(2*WIDTH)) STG5_1(S[24], C[24], S[25], S[27], C[27]);

CSA #(.WIDTH(2*WIDTH)) STG6_0(C[25], S[26], C[26], S[28], C[28]);

CSA #(.WIDTH(2*WIDTH)) STG7_0(S[27], C[27], S[28], S[29], C[29]);

CSA #(.WIDTH(2*WIDTH)) STG8_0(C[28], S[29], C[29], S[30], C[30]);

always @(*) begin
    R = S[30] + C[30];
end
endmodule


module BROKEN_WTM_1 #(parameter WIDTH=32, SORUS=0) (
    input wire [WIDTH-1:0] A,
    input wire [WIDTH-1:0] B,

    output wire [(2*WIDTH)-1:0] S0 , C0 ,
    output wire [(2*WIDTH)-1:0] S1 , C1 ,
    output wire [(2*WIDTH)-1:0] S2 , C2 ,
    output wire [(2*WIDTH)-1:0] S3 , C3 ,
    output wire [(2*WIDTH)-1:0] S4 , C4 ,
    output wire [(2*WIDTH)-1:0] S5 , C5 ,
    output wire [(2*WIDTH)-1:0] S6 , C6 ,
    output wire [(2*WIDTH)-1:0] S7 , C7 ,
    output wire [(2*WIDTH)-1:0] S8 , C8 ,
    output wire [(2*WIDTH)-1:0] S9 , C9 ,
    output wire [(2*WIDTH)-1:0] S10, C10
);


wire [WIDTH-1:0] temp [WIDTH-1:0];
wire [(2*WIDTH)-1:0] extend_temp [WIDTH-1:0];
wire [(2*WIDTH)-1:0] AB [WIDTH-1:0];

genvar i;
generate
    for(i=0; i<WIDTH; i=i+1) begin
        multiplier MUL0 (A , B[i], temp[i]);
        if(SORUS==0) begin
            assign extend_temp[i] = {{WIDTH{1'b0}}, temp[i]};
        end
        else begin
            assign extend_temp[i] = {{WIDTH{temp[i][WIDTH-1]}}, temp[i]};
        end
        assign AB[i] = extend_temp[i]<<i;
    end
endgenerate

CSA STG1__0(AB[ 0],  AB[ 1], AB[ 2], S0 , C0);
CSA STG1__1(AB[ 3],  AB[ 4], AB[ 5], S1 , C1);
CSA STG1__2(AB[ 6],  AB[ 7], AB[ 8], S2 , C2);
CSA STG1__3(AB[ 9],  AB[10], AB[11], S3 , C3);
CSA STG1__4(AB[12],  AB[13], AB[14], S4 , C4);
CSA STG1__5(AB[15],  AB[16], AB[17], S5 , C5);
CSA STG1__6(AB[18],  AB[19], AB[20], S6 , C6);
CSA STG1__7(AB[21],  AB[22], AB[23], S7 , C7);
CSA STG1__8(AB[24],  AB[25], AB[26], S8 , C8);
CSA STG1__9(AB[27],  AB[28], AB[29], S9 , C9);
if(SORUS==0) begin
    CSA STG1_10(AB[30],  AB[31],  64'b0, S10, C10);
end
else begin
    CSA STG1_10(AB[30],  ~AB[31],  64'h1, S10, C10);
end
endmodule

module BROKEN_WTM_2 #(parameter WIDTH=32) (
    input wire [(2*WIDTH)-1:0] S0 , C0 ,
    input wire [(2*WIDTH)-1:0] S1 , C1 ,
    input wire [(2*WIDTH)-1:0] S2 , C2 ,
    input wire [(2*WIDTH)-1:0] S3 , C3 ,
    input wire [(2*WIDTH)-1:0] S4 , C4 ,
    input wire [(2*WIDTH)-1:0] S5 , C5 ,
    input wire [(2*WIDTH)-1:0] S6 , C6 ,
    input wire [(2*WIDTH)-1:0] S7 , C7 ,
    input wire [(2*WIDTH)-1:0] S8 , C8 ,
    input wire [(2*WIDTH)-1:0] S9 , C9 ,
    input wire [(2*WIDTH)-1:0] S10, C10,

    output reg [(2*WIDTH)-1:0] R    
);

wire [(2*WIDTH)-1:0] S [WIDTH-1:0];
wire [(2*WIDTH)-1:0] C [WIDTH-1:0];

CSA STG2_0(S0, C0,  S1, S[11], C[11]);
CSA STG2_1(C1, S2,  C2, S[12], C[12]);
CSA STG2_2(S3, C3,  S4, S[13], C[13]);
CSA STG2_3(C4, S5,  C5, S[14], C[14]);
CSA STG2_4(S6, C6,  S7, S[15], C[15]);
CSA STG2_5(C7, S8,  C8, S[16], C[16]);
CSA STG2_6(S9, C9,  S10, S[17], C[17]);


CSA STG3_0(C10, S[11], C[11], S[18], C[18]);
CSA STG3_1(S[12], C[12], S[13], S[19], C[19]);
CSA STG3_2(C[13], S[14], C[14], S[20], C[20]);
CSA STG3_3(S[15], C[15], S[16], S[21], C[21]);
CSA STG3_4(C[16], S[17], C[17], S[22], C[22]);


CSA STG4_0(S[18], C[18], S[19], S[23], C[23]);
CSA STG4_1(C[19], S[20], C[20], S[24], C[24]);
CSA STG4_2(S[21], C[21], S[22], S[25], C[25]);


CSA STG5_0(C[22], S[23], C[23], S[26], C[26]);
CSA STG5_1(S[24], C[24], S[25], S[27], C[27]);

CSA STG6_0(C[25], S[26], C[26], S[28], C[28]);

CSA STG7_0(S[27], C[27], S[28], S[29], C[29]);

CSA STG8_0(C[28], S[29], C[29], S[30], C[30]);

always @(*) begin
    R = S[30] + C[30];
end
    
endmodule

module REG_WTM_TOP #(parameter WIDTH=32, SORUS=1) (
    input wire clk, rst,
    input wire [WIDTH-1:0] A,
    input wire [WIDTH-1:0] B,

    output reg [(2*WIDTH)-1:0] r_reg
);

reg [WIDTH-1:0] a_reg;
reg [WIDTH-1:0] b_reg;
wire [(2*WIDTH)-1:0] R;

always @(posedge clk or negedge rst) begin
    if(!rst) begin
        a_reg <= 32'b0;
        b_reg <= 32'b0;
        r_reg <= 64'b0;
    end
    else begin
        a_reg <= A;
        b_reg <= B;
        r_reg <= R;
    end
end

WallaceTree #(.WIDTH(WIDTH), .SORUS(SORUS)) WTM (a_reg, b_reg, R);
    
endmodule


module WTM_tb #(parameter WIDTH=32);

reg clk, rst;
reg [WIDTH-1:0] A;
reg [WIDTH-1:0] B;
wire [(2*WIDTH)-1:0] R;

REG_WTM_TOP #(.WIDTH(WIDTH)) DUT(clk, rst, A, B, R);

localparam period = 10;
always #(period/2) clk = ~clk;

initial begin
    clk = 1'b0;
    rst = 1'b1;
    A = 32'b0;
    B = 32'b0;
    #(period);
    rst = 1'b0;
    #(period);
    rst = 1'b1;
    A = 32'b0;
    B = 32'b0;
    #20;
    A = 32'hffff_ffff;
    B = 32'hffff_ffff;
    #50;
    $stop;
end
    
endmodule




module CSA_tb #(parameter WIDTH=4);

reg [WIDTH-1:0] X;
reg [WIDTH-1:0] Y;
reg [WIDTH-1:0] Z;

wire [WIDTH-1:0] S;
wire [WIDTH-1:0] C;

CSA #(.WIDTH(WIDTH)) DUT(X, Y, Z, S, C);

initial begin
    X = 4'b0000;
    Y = 4'b0000;
    Z = 4'b0000;
    #20;
    X = 4'b1111;
    Y = 4'b0000;
    Z = 4'b1111;
    #50;
end
    
endmodule
