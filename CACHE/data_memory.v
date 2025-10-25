module RAM_MEMORY #(parameter depth = 60*1024, parameter width = 8) (
    //input
    input clk,
    input wr_en,
    input [32-1:0] addr,
    input [(64*8)-1:0] data,
    
    //output
    output reg [(64*8)-1:0] rd_data
);

localparam WIDTH = 32;
reg [width-1:0] mem [0:depth-1];
reg [15:0] phyAddr;

// the virtual address starts at 0x1000 so the physical address starts at 0x0000
always @(*) begin
    phyAddr = addr - 16'h1000;
end

always @(posedge(clk)) begin
    if(wr_en) begin
        {mem [addr+3+00], mem [addr+2+00], mem [addr+1+00], mem [addr+00]} <= data[WIDTH*01-1:WIDTH*00];
        {mem [addr+3+04], mem [addr+2+04], mem [addr+1+04], mem [addr+04]} <= data[WIDTH*01-1:WIDTH*00];
        {mem [addr+3+08], mem [addr+2+08], mem [addr+1+08], mem [addr+08]} <= data[WIDTH*01-1:WIDTH*00];
        {mem [addr+3+12], mem [addr+2+12], mem [addr+1+12], mem [addr+12]} <= data[WIDTH*01-1:WIDTH*00];
    end
end

always @(*) begin
    rd_data = {mem [addr+3+12], mem [addr+2+12], mem [addr+1+12], mem [addr+12], mem [addr+3+08], mem [addr+2+08], mem [addr+1+08], mem [addr+08], mem [addr+3+04], mem [addr+2+04], mem [addr+1+04], mem [addr+04], mem [addr+3+00], mem [addr+2+00], mem [addr+1+00], mem [addr+00]};
end
endmodule


////////////////////////////////////////////////////
////////////////////////////////////////////////////
////////////////////////////////////////////////////
////////////////////////////////////////////////////
////////////////////////////////////////////////////




module main_mem (
    input wire clk, rst,
    input wire read_enable,
    input wire [31:0] addr,
    input wire [31:0] word_to_mem_direct_store,
    input wire [31:0] addr_to_mem_direct_store,
    input wire mem_write_en_direct_store,
    input wire replace_enable,
    input wire [31:0] word_to_mem_replace,
    input wire [31:0] addr_to_mem_replace,

    
    output reg [31:0] data
);

reg [7:0] mem [2**15:0];

always @(*) begin
    if(read_enable) begin
        data = {mem[addr+3], mem[addr+2], mem[addr+1], mem[addr+0]};
    end
    else begin
        data = 0;
    end
end


always @(posedge clk or negedge rst) begin
    if(mem_write_en_direct_store) begin
        {mem[addr_to_mem_direct_store+3], mem[addr_to_mem_direct_store+2], mem[addr_to_mem_direct_store+1], mem[addr_to_mem_direct_store+0]} = word_to_mem_direct_store;
    end
    if(replace_enable) begin
        {mem[addr_to_mem_replace+3], mem[addr_to_mem_replace+2], mem[addr_to_mem_replace+1], mem[addr_to_mem_replace+0]} = word_to_mem_replace;
    end
end
endmodule