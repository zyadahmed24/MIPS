`timescale 1us/1ns
module PIPE_MIPS_CP0_TOP #(parameter PORTWIDTH=16'b1000, ALTFUNC=4)(
    input wire HCLK, HRSTn,
    input wire wren,
    input wire [3:0] wr_data,
    input wire irq,

    //GPIO
    input  wire [PORTWIDTH-1:0] GPIO_PORTIN,     // GPIO Interface input
    output wire [PORTWIDTH-1:0]  GPIO_PORTOUT,    // GPIO output
    output wire [PORTWIDTH-1:0]  GPIO_PORTEN,     // GPIO output enable
    output wire [PORTWIDTH-1:0]  GPIO_PORTFUNC,   // Alternate function control
    output wire [PORTWIDTH*$clog2(ALTFUNC)-1:0] GPIO_ALT_FUNC,   // Alternate function selector
    output wire [PORTWIDTH-1:0]  GPIO_GPIOINT,    // Interrupt output for each pin
    output wire         GPIO_COMBINT,   // Combined interrupt

    //TIMER
    input wire  TIMER_EXTIN,
    output wire TIMER_TIMERINT,

    output wire [3:0] s16
);

wire [31:0] PC_NEXT, PC;
wire [31:0] INSTRUCTION;
wire RegWriteD;
wire [31:0] RD1;
wire [31:0] RD2;
wire [4:0]  WriteRegE;
wire [31:0] SignImmD;
wire [4:0]  ALUControlD;
reg zero;
wire [31:0] ALUOutE;
wire MemWriteD;
wire [31:0] ReadDataM; 
wire [1:0] MemtoRegD;
wire Branch;
wire ALUSrcD;
//wire PCSrc;
wire [31:0] PCPlus4;
wire [31:0] PCBranch;
wire [31:0] PCBranchPNTT;
wire [31:0] PCJump;
wire [31:0] PC_JR;
wire [31:0] PC_first;
wire [31:0] PC_second;
wire [31:0] PC_third;
wire Jump;
wire [63:0] div_mult_result;
wire [31:0] hi;
wire [31:0] lo;
wire [1:0] hilomoveD;
wire [31:0] HLAResult;
wire [1:0] tohiD;
wire [1:0] toloD;
wire [31:0] H_INPUT;
wire [31:0] L_INPUT;
wire jumpRegister;
wire r_link;
reg negv;
reg poez;
wire Branch_nz;
reg neez;
reg posv;
wire bywuD;
wire bywsD;
wire hwwuD;
wire hwwsD;
wire bystoreD;
wire hwstoreD;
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
wire [31:0] PC_NEXT_1;

//BP
wire bpOut;
wire bpOutD;

//CP0
reg [31:0] EPC;
reg [31:0] Cause;
reg [31:0] Cause_reg;
reg [31:0] CoDr;
wire [31:0] CoD;

//Pipeline D
wire [31:0] InstrD;
wire [31:0] BrAD;
wire [31:0] BrBD;
wire [31:0] PCPlus4D;
reg PCSrcD;
reg newDivz;


//Pipline E
wire RegWriteE;
wire [1:0] MemtoRegE;
wire MemWriteE;
wire [4:0] ALUControlE;
wire ALUSrcE;
wire RegDstE;
wire [1:0] tohiE;
wire [1:0] toloE;
wire bywuE;
wire bywsE;
wire hwwuE;
wire hwwsE;
wire bystoreE;
wire hwstoreE;
wire [31:0] SignImmE;
wire [4:0] RsE;
wire [4:0] RtE;
wire [4:0] RdE;
wire [31:0] RD1E;
wire [31:0] RD2E;
wire [4:0] shamtE;
wire [31:0] SrcAE;
wire [31:0] SrcBE;
wire [31:0] WriteDataE;
wire [1:0] hilomoveE;
wire [31:0] CoE;

//Pipline M
wire [31:0] ALUOutM;
wire [31:0] WriteDataM;
wire RegWriteM;
wire MemWriteM;
wire [1:0] MemtoRegM;
wire bywuM;
wire bywsM;
wire hwwuM;
wire hwwsM;
wire bystoreM;
wire hwstoreM;
wire [4:0] WriteRegM;
wire [31:0] hiM;
wire [31:0] loM;
wire [1:0] hilomoveM;
wire [31:0] CoM;
wire [4:0] RtM;
wire [4:0] RdM;

//Pipline W
wire [31:0] ResultW;
wire RegWriteW;
wire MemWriteW;
wire [31:0] ReadDataW;
wire [31:0] ALUOutW;
wire [4:0] WriteRegW;
wire [31:0] hiW;
wire [31:0] loW;
wire [1:0] hilomoveW;
wire [1:0] MemtoRegW;
wire [31:0] CoW;

//Hazards signals
wire [1:0] ForwardBE;
wire [1:0] ForwardAE;
wire ForwardBD;
wire ForwardAD;
wire ForwardCoF;
wire FlushE;
wire StallD;
wire StallF;
wire StallDj;
wire DJflush;

//Branch prediction
BRANCH_PREDICTION BP(HCLK, HRSTn, INSTRUCTION[31:26], PC[3:0], PCSrcD, bpOut, bpOutD);

//Branch logic
SHIFTADD SA2({{16{INSTRUCTION[15]}}, INSTRUCTION[15:0]}, PCPlus4, PCBranch);

//Pc next logic (+4) or (Branch) or (Jump)
PC_INC PCI(PC, PCPlus4);
MUX #(.WIDTH(32)) PTNTMUX(PCPlus4, PCPlus4D, (PCSrcD==1'b0 && bpOutD==1'b1), PC_second);
MUX #(.WIDTH(32)) PNTTMUX(PC_second, PCBranchPNTT, (PCSrcD==1'b1 && bpOutD==1'b0), PC_third);
MUX #(.WIDTH(32)) BMUX(PC_third, PCBranch, bpOut, PC_first);
MUX #(.WIDTH(32)) JMUX(PC_first, PCJump, Jump, PC_JR);
MUX #(.WIDTH(32)) JRMUX(PC_JR, BrAD, jumpRegister, PC_NEXT_d);
MUX #(.WIDTH(32)) EXMUX(PC_NEXT_d, 32'h0000_00A0, EPCJump, PC_NEXT_1);
MUX #(.WIDTH(32)) COMUX(PC_NEXT_1, CoM, ForwardCoF, PC_NEXT);

//Pc register
PC_REG PCU(HCLK, HRSTn, ~StallF, PC_NEXT, PC);

//Instruction Memory
INST_MEMORY IMEM(HCLK, HRSTn, ((PCSrcD & ~StallD) | Jump | EPCJump | DJflush | (jumpRegister & ~StallDj)), (~StallD), wren, wr_data, PC[11:0], InstrD);

// (0,0) (^,^) (x, x) PIPELINE REG (0,0) (^,^) (x, x) \\
//PIPE_REG #(.WIDTH(32)) PREG1_1(HCLK, HRSTn, (((PCSrcD^bpOutD) & ~StallD) | Jump | EPCJump | DJflush | (jumpRegister & ~StallDj)), (~StallD), INSTRUCTION, InstrD);
PIPE_REG #(.WIDTH(32)) PREG1_2(HCLK, HRSTn, (((PCSrcD^bpOutD) & ~StallD) | Jump | EPCJump | DJflush | (jumpRegister & ~StallDj)), (~StallD), PCPlus4, PCPlus4D);

//Control unit
ctrl_unit CTRL(
    InstrD[5:0], InstrD[31:26], ovf, newDivz, 
    RegWriteD, MemtoRegD, MemWriteD, ALUControlD, ALUSrcD, RegDstD, 
    Branch, branch_ltz_gez, Branch_nz, branch_ltez, branch_gtz, 
    Jump, jumpRegister, r_link, 
    hilomoveD, tohiD, toloD,
    bywuD, bywsD, hwwuD, hwwsD, bystoreD, hwstoreD, 
    EPCWrite, SyscallE, BPE, UDIE, EPCJump, CauseWrite);


//Register file
REGISTER_FILE RF(HCLK, HRSTn, RegWriteW, InstrD[25:21], InstrD[20:16], WriteRegW, ResultW, r_link, PCPlus4D, RD1, RD2, s16);

always @(*) begin
    newDivz = ((InstrD[31:26] == 6'b000000) && (|(RD2 ~^ 0)) && (InstrD[5:0] == 6'b011010));
end

MUX #(.WIDTH(32)) DMUX1(RD1, ALUOutM, ForwardAD, BrAD);
MUX #(.WIDTH(32)) DMUX2(RD2, ALUOutM, ForwardBD, BrBD);

always @(*) begin
    zero = &(BrAD ~^ BrBD);
    negv = BrAD[31] & ~InstrD[16];
    poez = ~BrAD[31] & InstrD[16];
    neez = (~|BrAD) | negv;
    posv = ~BrAD[31] & |BrAD;
end

always @(*) begin
    PCSrcD = (((posv) & branch_gtz) | ((neez) & branch_ltez) | ((negv|poez) & branch_ltz_gez) | ((zero) & Branch) | ((~zero) & Branch_nz));
end

//Sign extension
sign_extend SE(InstrD[15:0], SignImmD);

//Branch logic
SHIFTADD SA(SignImmD, PCPlus4D, PCBranchPNTT);

//Jump logic
SHIFT SH(PCPlus4D[31:28], InstrD[25:0], PCJump);

//Coprocessor 0\\
//EPC and Cause registers
always @(posedge HCLK or negedge HRSTn) begin
    if(!HRSTn)begin
        EPC <= 0;
        Cause <= 0;
    end
    else begin
        if(EPCWrite)begin
            EPC <= PCPlus4D;
        end
        if(CauseWrite)begin
            Cause <= Cause_reg;
        end
    end
end

//Cause mux
always @(*) begin
    case({SyscallE, UDIE, BPE, ovf, newDivz})
    5'b10000 : begin Cause_reg = 32'h0000_0020; end 
    5'b01000 : begin Cause_reg = 32'h0000_0028; end
    5'b00100 : begin Cause_reg = 32'h0000_0024; end
    5'b00010 : begin Cause_reg = 32'h0000_0030; end
    5'b00001 : begin Cause_reg = 32'h0000_0024; end
    default  : begin Cause_reg = 32'h0000_0028; end
    endcase
end

//CP0 mux
always @(*) begin
    case(InstrD[15:11])
    5'b01101 : begin CoDr = Cause; end
    5'b01110 : begin CoDr = EPC;   end
    default  : begin CoDr = 0;     end
    endcase
end

assign CoD = CoDr;

// (0,0) (^,^) (x, x) PIPELINE REG  (0,0) (^,^) (x, x) \\
PIPE_REG #(.WIDTH( 1)) PREG2__1(HCLK, HRSTn, FlushE, 1'b1, RegWriteD, RegWriteE);
PIPE_REG #(.WIDTH( 2)) PREG2__2(HCLK, HRSTn, FlushE, 1'b1, MemtoRegD, MemtoRegE);
PIPE_REG #(.WIDTH( 1)) PREG2__3(HCLK, HRSTn, FlushE, 1'b1, MemWriteD, MemWriteE);
PIPE_REG #(.WIDTH( 5)) PREG2__4(HCLK, HRSTn, FlushE, 1'b1, ALUControlD, ALUControlE);
PIPE_REG #(.WIDTH( 1)) PREG2__5(HCLK, HRSTn, FlushE, 1'b1, ALUSrcD, ALUSrcE);
PIPE_REG #(.WIDTH( 1)) PREG2__6(HCLK, HRSTn, FlushE, 1'b1, RegDstD, RegDstE);
PIPE_REG #(.WIDTH( 2)) PREG2__7(HCLK, HRSTn, FlushE, 1'b1, hilomoveD, hilomoveE);
PIPE_REG #(.WIDTH( 2)) PREG2__8(HCLK, HRSTn, FlushE, 1'b1, tohiD, tohiE);
PIPE_REG #(.WIDTH( 2)) PREG2__9(HCLK, HRSTn, FlushE, 1'b1, toloD, toloE);
PIPE_REG #(.WIDTH( 1)) PREG2_10(HCLK, HRSTn, FlushE, 1'b1, bywuD, bywuE);
PIPE_REG #(.WIDTH( 1)) PREG2_11(HCLK, HRSTn, FlushE, 1'b1, bywsD, bywsE);
PIPE_REG #(.WIDTH( 1)) PREG2_12(HCLK, HRSTn, FlushE, 1'b1, hwwuD, hwwuE);
PIPE_REG #(.WIDTH( 1)) PREG2_13(HCLK, HRSTn, FlushE, 1'b1, hwwsD, hwwsE);
PIPE_REG #(.WIDTH( 1)) PREG2_14(HCLK, HRSTn, FlushE, 1'b1, bystoreD, bystoreE);
PIPE_REG #(.WIDTH( 1)) PREG2_15(HCLK, HRSTn, FlushE, 1'b1, hwstoreD, hwstoreE);
PIPE_REG #(.WIDTH(32)) PREG2_16(HCLK, HRSTn, FlushE, 1'b1, SignImmD, SignImmE);
PIPE_REG #(.WIDTH( 5)) PREG2_17(HCLK, HRSTn, FlushE, 1'b1, InstrD[25:21], RsE);
PIPE_REG #(.WIDTH( 5)) PREG2_18(HCLK, HRSTn, FlushE, 1'b1, InstrD[20:16], RtE);
PIPE_REG #(.WIDTH( 5)) PREG2_19(HCLK, HRSTn, FlushE, 1'b1, InstrD[15:11], RdE);
PIPE_REG #(.WIDTH(32)) PREG2_20(HCLK, HRSTn, FlushE, 1'b1, RD1, RD1E);
PIPE_REG #(.WIDTH(32)) PREG2_21(HCLK, HRSTn, FlushE, 1'b1, RD2, RD2E);
PIPE_REG #(.WIDTH( 5)) PREG2_23(HCLK, HRSTn, FlushE, 1'b1, InstrD[10:6], shamtE);
PIPE_REG #(.WIDTH(32)) PREG2_24(HCLK, HRSTn, 1'b0, 1'b1, CoD, CoE);

//Forwarding muxes
MUX4 #(.WIDTH(32)) FORALUAMUX(RD1E, ResultW, ALUOutM, 0, ForwardAE, SrcAE);
MUX4 #(.WIDTH(32)) FORALUBMUX(RD2E, ResultW, ALUOutM, 0, ForwardBE, WriteDataE);

//ALU srcB mux selection
MUX #(.WIDTH(32)) ALUMUX(WriteDataE, SignImmE, ALUSrcE, SrcBE);

//Distenation mux to Rt or to Rd
MUX #(.WIDTH(5)) RTRDMUX(RtE, RdE, RegDstE, WriteRegE);

//ALU
ALU ALUINT( SrcAE, SrcBE, ALUControlE, shamtE, 
    ALUOutE, div_mult_result, ovf, divz);

//Hi and lo selection logic
MUX4 #(.WIDTH(32)) HMUX(hi, div_mult_result[63:32], RD1E, 0, tohiE, H_INPUT);
MUX4 #(.WIDTH(32)) LMUX(lo, div_mult_result[31:0],  RD1E, 0, toloE, L_INPUT);
//Hi and lo registers
HI_LO_REGS HLR(HCLK, HRSTn, H_INPUT, L_INPUT, hi, lo);

// (0,0) (^,^) (x, x) PIPELINE REG  (0,0) (^,^) (x, x) \\
PIPE_REG #(.WIDTH( 1)) PREG3__1(HCLK, HRSTn, 1'b0, 1'b1, RegWriteE, RegWriteM);
PIPE_REG #(.WIDTH( 2)) PREG3__2(HCLK, HRSTn, 1'b0, 1'b1, MemtoRegE, MemtoRegM);
PIPE_REG #(.WIDTH( 1)) PREG3__3(HCLK, HRSTn, 1'b0, 1'b1, MemWriteE, MemWriteM);
PIPE_REG #(.WIDTH( 1)) PREG3_10(HCLK, HRSTn, 1'b0, 1'b1, bywuE, bywuM);
PIPE_REG #(.WIDTH( 1)) PREG3_11(HCLK, HRSTn, 1'b0, 1'b1, bywsE, bywsM);
PIPE_REG #(.WIDTH( 1)) PREG3_12(HCLK, HRSTn, 1'b0, 1'b1, hwwuE, hwwuM);
PIPE_REG #(.WIDTH( 1)) PREG3_13(HCLK, HRSTn, 1'b0, 1'b1, hwwsE, hwwsM);
PIPE_REG #(.WIDTH( 1)) PREG3_14(HCLK, HRSTn, 1'b0, 1'b1, bystoreE, bystoreM);
PIPE_REG #(.WIDTH( 1)) PREG3_15(HCLK, HRSTn, 1'b0, 1'b1, hwstoreE, hwstoreM);
PIPE_REG #(.WIDTH(32)) PREG3_16(HCLK, HRSTn, 1'b0, 1'b1, ALUOutE, ALUOutM);
PIPE_REG #(.WIDTH(32)) PREG3_17(HCLK, HRSTn, 1'b0, 1'b1, WriteDataE, WriteDataM);
PIPE_REG #(.WIDTH( 5)) PREG3_18(HCLK, HRSTn, 1'b0, 1'b1, WriteRegE, WriteRegM);
PIPE_REG #(.WIDTH(32)) PREG3_19(HCLK, HRSTn, 1'b0, 1'b1, hi, hiM);
PIPE_REG #(.WIDTH(32)) PREG3_20(HCLK, HRSTn, 1'b0, 1'b1, lo, loM);
PIPE_REG #(.WIDTH( 2)) PREG3_21(HCLK, HRSTn, 1'b0, 1'b1, hilomoveE, hilomoveM);
PIPE_REG #(.WIDTH(32)) PREG3_22(HCLK, HRSTn, 1'b0, 1'b1, CoE, CoM);
PIPE_REG #(.WIDTH( 5)) PREG3_23(HCLK, HRSTn, 1'b0, 1'b1, RtE, RtM);

//AHB Controller
wire HREADY;
wire HRESP;
wire [15:0] HADDR;
wire HWRITE;
wire [2:0] HSIZE;
wire [2:0] HBURST;
wire [1:0] HTRANS;
wire [31:0] HWDATA;
H_CONTROLLER AHBC(
    MemtoRegE[0]&~MemtoRegE[1], MemWriteE, MemtoRegM[0]&~MemtoRegM[1],
    MemWriteM, 
    WriteDataM, ALUOutM[15:0], HCLK, HRSTn, HREADY, HRESP, HADDR, HWRITE,
    HSIZE, HBURST, HTRANS, HWDATA 
);

//AHB Decoder
wire [5:0] HSEL;
H_DECODER AHBD(
    HADDR, HSEL
);

//Memory slave
wire [31:0] HRDATA_MEM;
wire HREADYOUT_MEM;
wire HRESP_MEM;
RAM_MEMORY DMEM(
    HCLK, HWRITE, HADDR, HWDATA, bywuM, bywsM,
    hwwuM, hwwsM, bystoreM, hwstoreM, HSEL[5], 
    HBURST, HTRANS, HREADY, HRDATA_MEM, HREADYOUT_MEM,
    HRESP_MEM
);

//GPIO slave
wire [31:0] HRDATA_GPIO;
wire HREADYOUT_GPIO;
wire HRESP_GPIO;
cmsdk_ahb_gpio GPIO(
    // AHB inputs
    HCLK, HRSTnm, HCLK, HSEL[0], HREADY, HTRANS, HSIZE,
    HWRITE, HADDR[11:0], HWDATA,
    // Unknown
    4'b0000, 
    // GPIO input
    GPIO_PORTIN,
    // AHB outputs
    HREADYOUT_GPIO, HRESP_GPIO, HRDATA_GPIO,
    // GPIO outputs
    GPIO_PORTOUT, GPIO_PORTEN, GPIO_PORTFUNC,
    GPIO_ALT_FUNC, GPIO_GPIOINT, GPIO_COMBINT
);

//APB bridge
wire [31:0] HRDATA_APB;
wire HREADYOUT_APB;
wire HRESP_APB;
wire [15:0] PADDR;
wire [3:0] PSTRB;
wire [2:0] PPROT;
wire [31:0] PWDATA;
wire PSEL;
cmsdk_ahb_to_apb APB_BRIDGE(
    HCLK, HRSTn, 1'b1, (HSEL[1]|HSEL[3]), HADDR, 
    HTRANS, HSIZE, 4'b0001, HWRITE, HREADY, HWDATA,

    HREADYOUT_APB, HRDATA_APB, HRESP_APB, 

    PADDR, PENABLE, PWRITE, PSTRB, PPROT, PWDATA,
    PSEL, APBACTIVE, 0, 1'b0, 1'b0 
);


//Timer slave
wire [31:0] PRDATA_TIMER;
wire PREADYOUT_TIMER;
wire PSLVERR_TIMER;
cmsdk_apb_timer TIMER(
    HCLK, 1'b1, HRSTn, HSEL[3], {2'b00, PADDR[9:2]},
    1'b0, HWRITE, PWDATA, 4'b0000, PRDATA_TIMER,
    PREADYOUT_TIMER, PSLVERR_TIMER, TIMER_EXTIN,
    TIMER_TIMERINT
);


//AHB Multiplexor
wire [31:0] HRDATA;
H_MULTIPLEXOR AHBM(
    HSEL, HRDATA_MEM, HRDATA_GPIO, 0, 0, PRDATA_TIMER, 0,
    HREADYOUT_MEM, HREADYOUT_GPIO, 1'b0, 1'b0, PREADYOUT_TIMER, 1'b0,
    HRESP_MEM, HRESP_GPIO, 1'b0, 1'b0, PSLVERR_TIMER, 1'b0,
    HRDATA, HREADY, HRESP
);

// (0,0) (^,^) (x, x) PIPELINE REG  (0,0) (^,^) (x, x) \\
PIPE_REG #(.WIDTH( 1)) PREG4__1(HCLK, HRSTn, 1'b0, 1'b1, RegWriteM, RegWriteW);
PIPE_REG #(.WIDTH( 2)) PREG4__2(HCLK, HRSTn, 1'b0, 1'b1, MemtoRegM, MemtoRegW);
//PIPE_REG #(.WIDTH(32)) PREG4__3(HCLK, HRSTn, 1'b0, 1'b1, ReadDataM, ReadDataW);
PIPE_REG #(.WIDTH(32)) PREG4__4(HCLK, HRSTn, 1'b0, 1'b1, ALUOutM, ALUOutW);
PIPE_REG #(.WIDTH( 5)) PREG4__5(HCLK, HRSTn, 1'b0, 1'b1, WriteRegM, WriteRegW);
PIPE_REG #(.WIDTH(32)) PREG4__6(HCLK, HRSTn, 1'b0, 1'b1, hiM, hiW);
PIPE_REG #(.WIDTH(32)) PREG4__7(HCLK, HRSTn, 1'b0, 1'b1, loM, loW);
PIPE_REG #(.WIDTH( 2)) PREG4__8(HCLK, HRSTn, 1'b0, 1'b1, hilomoveM, hilomoveW);
PIPE_REG #(.WIDTH(32)) PREG4__9(HCLK, HRSTn, 1'b0, 1'b1, CoM, CoW);

//Write Data logic of the RF
MUX4 #(.WIDTH(32)) HLALMUX(ALUOutW, loW, hiW, 0, hilomoveW, HLAResult);
MUX4 #(.WIDTH(32)) MALMUX(HLAResult, HRDATA, CoW, 0, MemtoRegW, ResultW);

// (0,0) (^,^) (0,0) (^,^) (0,0) (^,^) HAZARDS UNIT (0,0) (^,^) (0,0) (^,^) (0,0) (^,^) \\
HAZARDS_UNIT HAZUNIT(
    HCLK, HRSTn,
    RegWriteW, WriteRegW, RegWriteM, MemtoRegM,
    WriteRegM, RegWriteE, MemtoRegE, WriteRegE,
    RtE, RsE, InstrD[20:16], InstrD[25:21], RtM, RdM,
    Branch, Branch_nz, branch_ltz_gez, branch_ltez,
    branch_gtz, Jump, jumpRegister, EPCJump,
    ForwardBE, ForwardAE, FlushE, ForwardBD,
    ForwardAD, ForwardCoF, StallD, StallF, StallDj, DJflush
);



endmodule


module PIPE_MIPS_CP0_TOP_tb;

reg HCLK, HRSTn;
reg wren;
reg [3:0] wr_data;
reg irq;
wire [3:0] s16;

reg  [7:0]  PORTIN;     // GPIO Interface input
wire [7:0]  PORTOUT;    // GPIO output
wire [7:0]  PORTEN;     // GPIO output enable
wire [7:0]  PORTFUNC;   // Alternate function control
wire [8*$clog2(4)-1:0] ALT_FUNC;   // Alternate function selector
wire [7:0]  GPIOINT;    // Interrupt output for each pin
wire         COMBINT;   // Combined interrupt

reg  TIMER_EXTIN;
wire TIMER_TIMERINT;

localparam period = 10;
always #(period/2) HCLK = ~HCLK;

PIPE_MIPS_CP0_TOP DUT(
    HCLK, HRSTn, wren, wr_data, irq,
    PORTIN, PORTOUT, PORTEN, PORTFUNC, ALT_FUNC,
    GPIOINT, COMBINT,
    TIMER_EXTIN, TIMER_TIMERINT,
    s16
);

reg signed [31:0] x1;
reg signed [31:0] y;
reg [31:0] z;

integer x;
integer j;
initial begin
    x1 = 32'hffff_fff4;
    y = 32'hffff_fff0;
    z = x1+y;


    HCLK = 1'b0;
    wren = 1'b0;
    wr_data = 0;
    irq = 0;
    HRSTn = 1'b1;
    #(period);
    HRSTn = 1'b0;
    #(period);
    HRSTn = 1'b1;
    #(period);
    //DUT.RF.register_file[16] = 32'h7fff_ffff;
    //DUT.RF.register_file[17] = 32'h0000_0000;
    //DUT.RF.register_file[16] = 32'h7fff_ffff;
    //DUT.RF.register_file[17] = 32'h7fff_ffff;
    #(500*period);
    $stop;
end

    
endmodule