module HAZARDS_UNIT (
    input wire clk, rst,
    input wire cache_stall,
    input wire RegWriteW,
    input wire [4:0] WriteRegW,
    input wire RegWriteM,
    input wire [1:0] MemtoRegM,
    input wire [4:0] WriteRegM,
    input wire RegWriteE,
    input wire [1:0] MemtoRegE,
    input wire [4:0] WriteRegE,
    input wire [4:0] RtE,
    input wire [4:0] RsE,
    input wire [4:0] RtD,
    input wire [4:0] RsD,
    input wire [4:0] RtM,
    input wire [4:0] RdM,
    input wire BranchD,
    input wire Branch_nzD,
    input wire Branch_ltz_gezD,
    input wire Branch_ltezD,
    input wire Branch_gtzD,
    input wire JumpD,
    input wire JumpRegisterD,
    input wire EPCJumpD,

    output reg [1:0] ForwardBE,
    output reg [1:0] ForwardAE,
    output reg FlushE,
    output reg ForwardBD,
    output reg ForwardAD,
    output reg ForwardCoF,
    output reg StallD,
    output reg StallF,
    output reg StallDj,
    output reg DJflush
);

reg StallDj_delay;
reg AnyBranch;

always @(*) begin
    AnyBranch = BranchD | Branch_nzD | Branch_ltz_gezD | Branch_ltezD | Branch_gtzD;
end

always @(*) begin
    if((RsE != 5'b00000) && (WriteRegM == RsE) && RegWriteM) begin
        ForwardAE = 2'b10;
    end
    else if((RsE != 5'b00000) && (WriteRegW == RsE) && RegWriteW) begin
        ForwardAE = 2'b01;
    end
    else begin
        ForwardAE = 2'b00;
    end
end

always @(*) begin
    if((RtE != 5'b00000) && (WriteRegM == RtE) && RegWriteM) begin
        ForwardBE = 2'b10;
    end
    else if((RtE != 5'b00000) && (WriteRegW == RtE) && RegWriteW) begin
        ForwardBE = 2'b01;
    end
    else begin
        ForwardBE = 2'b00;
    end
end

always @(*) begin
    if(((RsD==RtE) || (RtD==RtE)) && (MemtoRegE==2'b01)) begin
        StallF = 1'b1;
        StallD = 1'b1;
        StallDj = 1'b0;
        FlushE = 1'b1;
    end
    else if((AnyBranch && RegWriteE && (WriteRegE==RsD || WriteRegE==RtD)) || (AnyBranch && (MemtoRegM==2'b01) && (WriteRegM==RsD || WriteRegM==RtD))) begin
        StallF = 1'b1;
        StallD = 1'b1;
        StallDj = 1'b0;
        FlushE = 1'b1;
    end
    else if((JumpRegisterD && RegWriteE && (WriteRegE==RsD)) || (JumpRegisterD && (MemtoRegM==2'b01) && (WriteRegM==RsD))) begin
        StallF = 1'b1;
        StallD = 1'b1;
        StallDj = 1'b1;
        FlushE = 1'b1;
    end
    else if(JumpD || JumpRegisterD) begin
        StallF = 1'b0;
        StallD = 1'b0;
        StallDj = 1'b0;
        FlushE = 1'b1;
    end
    else if(cache_stall) begin
        StallF = 1'b1;
        StallD = 1'b1;
        StallDj = 1'b0;
        FlushE = 1'b1;
    end
    else begin
        StallF = 1'b0;
        StallD = 1'b0;
        StallDj = 1'b0;
        FlushE = 1'b0;
    end
end

always @(posedge clk or negedge rst) begin
    if(!rst)begin
        StallDj_delay <= 1'b0;
    end
    else begin
        StallDj_delay <= StallDj;
    end
end

always @(*) begin
    DJflush = ~StallDj & StallDj_delay;
end

always @(*) begin
    if((RsD==WriteRegM) && (RsD!=5'b00000) && RegWriteM) begin
        ForwardAD = 1'b1;
    end
    else begin
        ForwardAD = 1'b0;
    end
end

always @(*) begin
    if((RtD==WriteRegM) && (RtD!=5'b00000) && RegWriteM) begin
        ForwardBD = 1'b1;
    end
    else begin
        ForwardBD = 1'b0;
    end
end

always @(*) begin
    if((RsD==RtM) && (RsD!=5'b00000) && (RdM==5'b01110) && RegWriteM && JumpRegisterD) begin
        ForwardCoF = 1'b1;
    end
    else begin
        ForwardCoF = 1'b0;
    end
end

endmodule