module INST_MEMORY (
    input wire clk, rst,
    input wire clear, enable,
    input wire wren,
    input wire [3:0] wr_data,
    input wire [12-1:0] PC_addr, 

    output reg [32-1:0] instruction
);



reg [31:0] virtual_wrdata;
always @(*) begin
    virtual_wrdata = {wr_data, wr_data, wr_data, wr_data, wr_data, wr_data, wr_data, wr_data};
end



parameter SIZE = 3*1024/4; // 3 KB
// --- Memory Array ---
reg [7:0] BRAM0 [0:SIZE-1];
reg [7:0] BRAM1 [0:SIZE-1];
reg [7:0] BRAM2 [0:SIZE-1];
reg [7:0] BRAM3 [0:SIZE-1];


initial begin
    $readmemh("E:/AK MIPS/Expanding test files/Test 6/file0.txt", BRAM0);
    $readmemh("E:/AK MIPS/Expanding test files/Test 6/file1.txt", BRAM1);
    $readmemh("E:/AK MIPS/Expanding test files/Test 6/file2.txt", BRAM2);
    $readmemh("E:/AK MIPS/Expanding test files/Test 6/file3.txt", BRAM3);
end


// --- Infer RAM ---
always @(posedge clk) begin
    if (wren) BRAM0[PC_addr] <= virtual_wrdata[7:0];
    if (wren) BRAM1[PC_addr] <= virtual_wrdata [15:8];
    if (wren) BRAM2[PC_addr] <= virtual_wrdata [23:16];
    if (wren) BRAM3[PC_addr] <= virtual_wrdata [31:24];
    // do not use enable on read interface.
    //instruction <= {BRAM3[PC_addr>>2],BRAM2[PC_addr>>2],BRAM1[PC_addr>>2],BRAM0[PC_addr>>2]};
end



always @(posedge clk or negedge rst) begin
   if(!rst || clear) begin
       instruction <= 0;
   end
   else begin
       if(enable) begin
           // do not use enable on read interface.
           instruction <= {BRAM3[PC_addr>>2],BRAM2[PC_addr>>2],BRAM1[PC_addr>>2],BRAM0[PC_addr>>2]};
       end
   end
end



endmodule