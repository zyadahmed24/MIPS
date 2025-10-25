`timescale 1us/1ns
module MIPS_CP0_TOP (
    input wire clk, rst,
    output reg [3:0] s16
);

wire [31:0] PC_NEXT, PC;
wire [31:0] INSTRUCTION;
wire RegWrite;
wire [31:0] RD1;
wire [31:0] RD2;
wire [4:0]  WriteReg;
wire [31:0] Result;
wire [31:0] SignImm;
wire [31:0] SrcB;
wire [4:0]  ALUControl;
wire Zero;
wire [31:0] ALUResult;
wire MemWrite;
wire [31:0] ReadData; 
wire [1:0] MemtoReg;
wire Branch;
//wire PCSrc;
wire [31:0] PCPlus4;
wire [31:0] PCBranch;
wire [31:0] PCJump;
wire [31:0] PC_JR;
wire [31:0] PC_first;
wire Jump;
wire [63:0] div_mult_result;
wire [31:0] hi;
wire [31:0] lo;
wire [1:0] hilomove;
wire [31:0] HLAResult;
wire [1:0] tohi;
wire [1:0] tolo;
wire [31:0] H_INPUT;
wire [31:0] L_INPUT;
wire jumpRegister;
wire r_link;
wire NegV;
wire PosV;
wire Branch_nz;
wire EZ_NegV;
wire PosV_2;
wire bywu;
wire byws;
wire hwwu;
wire hwws;
wire bystore;
wire hwstore;
wire branch_ltz_gez;
wire branch_ltez;
wire branch_gtz;
wire EPCWrite;
wire SyscallE;
wire BPE;
wire UDIE;
wire EPCJump;
wire CauseWrite;
wire ovf;
wire divz;
wire [31:0] PC_NEXT_d;

reg [31:0] EPC;
reg [31:0] Cause;
reg [31:0] Cause_reg;
reg [31:0] Co;

always @(*)begin
	s16 = RF.register_file[16][3:0];
end

PC_REG PCU(clk, rst, PC_NEXT, PC);
PC_INC PCI(PC, PCPlus4);
MUX #(.WIDTH(32)) BMUX(PCPlus4, PCBranch, (((PosV_2) & branch_gtz) | ((EZ_NegV) & branch_ltez) | ((NegV|PosV) & branch_ltz_gez) | ((Zero) & Branch) | ((~Zero) & Branch_nz)), PC_first);

SHIFT SH(PCPlus4[31:28], INSTRUCTION[25:0], PCJump);
MUX #(.WIDTH(32)) JMUX(PC_first, PCJump, Jump, PC_JR);
MUX #(.WIDTH(32)) JRMUX(PC_JR, RD1, jumpRegister, PC_NEXT_d);
MUX #(.WIDTH(32)) EXMUX(PC_NEXT_d, 32'h0000_00A0, EPCJump, PC_NEXT);

REGISTER_FILE RF(clk, rst, RegWrite, INSTRUCTION[25:21], INSTRUCTION[20:16], WriteReg, Result, r_link, PCPlus4, RD1, RD2);
MUX #(.WIDTH(5)) RTRDMUX(INSTRUCTION[20:16], INSTRUCTION[15:11], RegDst, WriteReg);

sign_extend SE(INSTRUCTION[15:0], SignImm);
MUX #(.WIDTH(32)) ALUMUX(RD2, SignImm, ALUsrc, SrcB);
SHIFTADD SA(SignImm, PCPlus4, PCBranch);

MUX4 #(.WIDTH(32)) HMUX(hi, div_mult_result[63:32], RD1, 0, tohi, H_INPUT);
MUX4 #(.WIDTH(32)) LMUX(lo, div_mult_result[31:0],  RD1, 0, tolo, L_INPUT);
HI_LO_REGS HLR(clk, rst, H_INPUT, L_INPUT, hi, lo);
ALU ALUINT(
    RD1, SrcB, ALUControl, INSTRUCTION[10:6], INSTRUCTION[16], Zero, ALUResult, div_mult_result, NegV, PosV, EZ_NegV, PosV_2,
    ovf, divz);

RAM_MEMORY DMEM(clk, MemWrite, PC[15:0], ALUResult[15:0], RD2, bywu, byws, hwwu, hwws, bystore, hwstore, INSTRUCTION, ReadData);
MUX4 #(.WIDTH(32)) HLALMUX(ALUResult, lo, hi, 0, hilomove, HLAResult);
MUX4 #(.WIDTH(32)) MALMUX(HLAResult, ReadData, Co, 0, MemtoReg, Result);

ctrl_unit CTRL(
    INSTRUCTION[5:0], INSTRUCTION[31:26], ovf, divz, MemtoReg, MemWrite, Branch, branch_ltz_gez, Branch_nz, branch_ltez, branch_gtz,
    ALUControl, ALUsrc, RegDst, RegWrite, Jump, hilomove, tohi, tolo, jumpRegister, r_link, bywu, byws, hwwu, hwws, bystore,
    hwstore, EPCWrite, SyscallE, BPE, UDIE, EPCJump, CauseWrite);

always @(posedge clk or negedge rst) begin
    if(!rst)begin
        EPC <= 0;
        Cause <= 0;
    end
    else begin
        if(EPCWrite)begin
            EPC <= PC_NEXT_d;
        end
        if(CauseWrite)begin
            Cause <= Cause_reg;
        end
    end
end

always @(*) begin
    case(INSTRUCTION[15:11])
    5'b01101 : begin Co = Cause; end
    5'b01110 : begin Co = EPC;   end
    default  : begin Co = 0;     end
    endcase
end

always @(*) begin
    case({SyscallE, UDIE, BPE, ovf, divz})
    5'b10000 : begin Cause_reg = 32'h0000_0020; end 
    5'b01000 : begin Cause_reg = 32'h0000_0028; end
    5'b00100 : begin Cause_reg = 32'h0000_0024; end
    5'b00010 : begin Cause_reg = 32'h0000_0030; end
    5'b00001 : begin Cause_reg = 32'h0000_0024; end
    default  : begin Cause_reg = 32'h0000_0028; end
    endcase
end

endmodule


module MIPS_CP0_TOP_tb;

reg clk, rst;
wire [3:0] s16;

localparam period = 10;
always #(period/2) clk = ~clk;

MIPS_CP0_TOP DUT(clk, rst, s16);

reg signed [31:0] x1;
reg signed [31:0] y;
reg [31:0] z;

integer x;
integer j;
initial begin
    x1 = 32'hffff_fff4;
    y = 32'hffff_fff0;
    z = x1+y;

    $readmemh("ExceptionsTest.txt", DUT.DMEM.mem);
    for(x=16'h8000; x<=16'hFFFF; x=x+1)begin
        DUT.DMEM.mem[x] = 8'hEE;
    end
    clk = 1'b0;
    rst = 1'b1;
    #(period);
    rst = 1'b0;
    #(period);
    rst = 1'b1;
    #(period);
    //DUT.RF.register_file[16] = 32'h7fff_ffff;
    //DUT.RF.register_file[17] = 32'h0000_0000;
    //DUT.RF.register_file[16] = 32'h7fff_ffff;
    //DUT.RF.register_file[17] = 32'h7fff_ffff;
    #(50*period);
    $stop;
end

    
endmodule