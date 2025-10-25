module ALU (
    //input
    input wire signed [31:0] src_a,
    input wire signed [31:0] src_b,
    input wire [4:0] alu_control,
    input wire [4:0] shamt,
    //output
    output reg signed [31:0] alu_result,
    output reg [63:0] div_mult_result,
    output wire ovf,
    output wire divz
);

reg [31:0] usrc_a;
reg [31:0] usrc_b;


wire [63:0] signed_mult_result;
wire [63:0] unsigned_mult_result;
wire [63:0] half_mult;

reg [63:0] signed_div_result;
reg [63:0] unsigned_div_result;

wire [31:0] signed_q;
wire [31:0] signed_r;
wire [31:0] unsigned_q;
wire [31:0] unsigned_r;

always @(*) begin
    signed_div_result = {signed_r, signed_q};
    unsigned_div_result = {unsigned_r, unsigned_q};
end

always @(*) begin
    usrc_a = src_a;
    usrc_b = src_b;
end


assign ovf = ((alu_control==5'b00010) && ((src_a[31]&src_b[31]&~alu_result[31]) || (~src_a[31]&~src_b[31]&alu_result[31]))) ? 1'b1 : 1'b0;
assign divz = (((alu_control==5'b01111) && src_b==0) || ((alu_control==5'b10101) && usrc_b==0)) ? 1'b1 : 1'b0;

always @(*) begin
case(alu_control)
5'b00000 : begin alu_result = src_a & src_b;                      div_mult_result = 64'h000000000;             end
5'b00001 : begin alu_result = src_a | src_b;                      div_mult_result = 64'h000000000;             end
5'b00010 : begin alu_result = src_a + src_b;                      div_mult_result = 64'h000000000;             end
5'b00110 : begin alu_result = src_a - src_b;                      div_mult_result = 64'h000000000;             end
5'b00111 : begin alu_result = (src_a < src_b);                    div_mult_result = 64'h000000000;             end 
5'b00011 : begin alu_result = src_b << shamt;                     div_mult_result = 64'h000000000;             end
5'b00100 : begin alu_result = src_b >> shamt;                     div_mult_result = 64'h000000000;             end
5'b00101 : begin alu_result = src_b >>> shamt;                    div_mult_result = 64'h000000000;             end
5'b01000 : begin alu_result = src_b << src_a[4:0];                div_mult_result = 64'h000000000;             end
5'b01001 : begin alu_result = src_b >> src_a[4:0];                div_mult_result = 64'h000000000;             end
5'b01010 : begin alu_result = src_b >>> src_a[4:0];               div_mult_result = 64'h000000000;             end
5'b01011 : begin alu_result = src_a ^ src_b;                      div_mult_result = 64'h000000000;             end
5'b01100 : begin alu_result = ~(src_b | src_a);                   div_mult_result = 64'h000000000;             end
5'b01101 : begin alu_result = (src_a < src_b);                    div_mult_result = 64'h000000000;             end 
5'b01110 : begin alu_result = 32'h00000000;                       div_mult_result = signed_mult_result;        end
5'b01111 : begin alu_result = 32'h00000000;                       div_mult_result = signed_div_result;        end
5'b10100 : begin alu_result = 32'h00000000;                       div_mult_result = unsigned_mult_result;      end
5'b10101 : begin alu_result = 32'h00000000;                       div_mult_result = unsigned_div_result;      end
5'b10110 : begin alu_result = usrc_a + usrc_b;                    div_mult_result = 64'h000000000;             end
5'b10111 : begin alu_result = usrc_a - usrc_b;                    div_mult_result = 64'h000000000;             end
5'b11000 : begin alu_result = (usrc_a < usrc_b);                  div_mult_result = 64'h000000000;             end
5'b11001 : begin alu_result = {src_b[15:0], 16'h0000};            div_mult_result = 64'h000000000;             end
5'b11010 : begin alu_result = half_mult[31:0];                    div_mult_result = 64'h000000000;             end
5'b11011 : begin alu_result = src_a | {{16{1'b0}}, src_b[15:0]};  div_mult_result = 64'h000000000;             end
5'b11100 : begin alu_result = src_a & {{16{1'b0}}, src_b[15:0]};  div_mult_result = 64'h000000000;             end
5'b11101 : begin alu_result = src_a ^ {{16{1'b0}}, src_b[15:0]};  div_mult_result = 64'h000000000;             end
default  : begin alu_result = 32'h0000DEAD;                       div_mult_result = 64'h000000000;             end
endcase
end


WallaceTree #(.WIDTH(32), .SORUS(1)) WTM__S (src_a,   src_b,   signed_mult_result);
WallaceTree #(.WIDTH(32), .SORUS(0)) WTM_US (usrc_a, usrc_b, unsigned_mult_result);
WallaceTree #(.WIDTH(32), .SORUS(0)) WTM_HS (src_a, src_b,   half_mult);

DIVIDER #(.WIDTH(32)) RES_DIV_US (usrc_a, usrc_b, unsigned_q, unsigned_r);
SIGNED_DIVIDER #(.WIDTH(32)) RES_DIV_S (src_a, src_b, signed_q, signed_r);

endmodule