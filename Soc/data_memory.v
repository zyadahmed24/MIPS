module RAM_MEMORY #(parameter depth = 60*1024, parameter width = 8) (

    //input
    input HCLK, 
    input HWRITE,
    input [16-1:0] HADDR,
    input [32-1:0] HWDATA,

    input wire bywu,
    input wire byws,
    input wire hwwu,
    input wire hwws,
    input wire bystore,
    input wire hwstore,

    //AHB inputs
    input wire HSEL,
    input wire [2:0] HBURST,
    input wire [1:0] HTRANS,
    input wire HREADY,

    //output
    output reg [32-1:0] HRDATA,
    
    //AHB outs
    output wire HREADYOUT,
    output reg HRESP

);



parameter SIZE = 60*1024/4; // 28 KB

// --- Memory Array ---
reg [7:0] BRAM0 [0:SIZE-1];
reg [7:0] BRAM1 [0:SIZE-1];
reg [7:0] BRAM2 [0:SIZE-1];
reg [7:0] BRAM3 [0:SIZE-1];

reg [15:0] phyAddr;



// the virtual address starts at 0x1000 so the physical address starts at 0x0000
reg [15:0] HADDR_DELAY;
always @(posedge HCLK) begin
    HADDR_DELAY <= HADDR;
end
reg [15:0] phyAddr_delay;
always @(*) begin
    phyAddr_delay = HADDR_DELAY - 16'h1000;
    phyAddr = HADDR -  16'h1000;
end

reg HWRITE_DELAY;
always @(posedge HCLK) begin
    HWRITE_DELAY <= HWRITE;
end


always @(posedge(HCLK)) begin
    if (HWRITE_DELAY || bystore || hwstore)       BRAM0[phyAddr_delay>>2] <= HWDATA [7:0];
    if ((HWRITE_DELAY || hwstore) && !bystore)    BRAM1[phyAddr_delay>>2] <= HWDATA [15:8];
    if (HWRITE_DELAY && !bystore && !hwstore)     BRAM2[phyAddr_delay>>2] <= HWDATA [23:16];
    if (HWRITE_DELAY && !bystore && !hwstore)     BRAM3[phyAddr_delay>>2] <= HWDATA [31:24];

    if(HSEL==1) begin
        HRDATA = {BRAM3[phyAddr>>2], BRAM2[phyAddr>>2], BRAM1[phyAddr>>2], BRAM0[phyAddr>>2]};
    end
end

assign HREADYOUT = 1'b1;

// always @(posedge(HCLK)) begin
//    if(bywu) begin
//        HRDATA <= {{24{1'b0}}, BRAM0[HADDR]};
//    end
//    else if(byws) begin
//        HRDATA = {{24{BRAM0[HADDR][7]}}, BRAM0[HADDR]};
//    end
//    else if(hwwu) begin
//        HRDATA = {{16{1'b0}}, BRAM1[HADDR], BRAM0[HADDR]};
//    end
//    else if(hwws) begin
//        HRDATA = {{16{BRAM1[HADDR][7]}}, BRAM1[HADDR], BRAM0[HADDR]};
//    end
//    else begin
//        HRDATA = {BRAM3[HADDR], BRAM2[HADDR], BRAM1[HADDR], BRAM0[HADDR]};
//    end
// end

endmodule