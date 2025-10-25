module RAM_MEMORY #(parameter depth = 60*1024, parameter width = 8) (

    //input
    input clk, input wr_en,
    input [16-1:0] addr,
    input [32-1:0] wr_data,

    input wire bywu,
    input wire byws,
    input wire hwwu,
    input wire hwws,
    input wire bystore,
    input wire hwstore,
    //output
    output reg [32-1:0] rd_data

);



parameter SIZE = 28*1024/4; // 28 KB

// --- Memory Array ---
reg [7:0] BRAM0 [0:SIZE-1];
reg [7:0] BRAM1 [0:SIZE-1];
reg [7:0] BRAM2 [0:SIZE-1];
reg [7:0] BRAM3 [0:SIZE-1];

reg [15:0] phyAddr;



// the virtual address starts at 0x1000 so the physical address starts at 0x0000
always @(*) begin
    phyAddr = addr - 16'h1000;
end



always @(posedge(clk)) begin
    if (wr_en || bystore || hwstore)       BRAM0[phyAddr>>2] <= wr_data [7:0];
    if ((wr_en || hwstore) && !bystore)    BRAM1[phyAddr>>2] <= wr_data [15:8];
    if (wr_en && !bystore && !hwstore)     BRAM2[phyAddr>>2] <= wr_data [23:16];
    if (wr_en && !bystore && !hwstore)     BRAM3[phyAddr>>2] <= wr_data [31:24];

    rd_data = {BRAM3[phyAddr>>2], BRAM2[phyAddr>>2], BRAM1[phyAddr>>2], BRAM0[phyAddr>>2]};
end



// always @(posedge(clk)) begin
//    if(bywu) begin
//        rd_data <= {{24{1'b0}}, BRAM0[addr]};
//    end
//    else if(byws) begin
//        rd_data = {{24{BRAM0[addr][7]}}, BRAM0[addr]};
//    end
//    else if(hwwu) begin
//        rd_data = {{16{1'b0}}, BRAM1[addr], BRAM0[addr]};
//    end
//    else if(hwws) begin
//        rd_data = {{16{BRAM1[addr][7]}}, BRAM1[addr], BRAM0[addr]};
//    end
//    else begin
//        rd_data = {BRAM3[addr], BRAM2[addr], BRAM1[addr], BRAM0[addr]};
//    end
// end

endmodule