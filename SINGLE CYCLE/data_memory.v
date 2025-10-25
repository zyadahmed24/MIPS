module RAM_MEMORY #(parameter depth = 64*1024, parameter width = 8) (
//input
input clk, input wr_en,
input wire [16-1:0] PC_addr,
input [16-1:0] addr,
input [32-1:0] wr_data,
input wire bywu,
input wire byws,
input wire hwwu,
input wire hwws,
input wire bystore,
input wire hwstore,
//output
output reg [32-1:0] instruction,
output reg [32-1:0] rd_data
);
reg [width-1:0] mem [0:depth-1];

integer i;
integer j;
initial begin
    for(i=16'h8000; i<=16'hFFFF; i=i+1)begin
        mem[i] = 8'hEE;
    end
    for(j=16'h0000; j<=16'h03FF; j=j+1)begin
        mem[i] = 8'hEE;
    end
end

always @(*) begin
    instruction = {mem[PC_addr+3], mem[PC_addr+2], mem[PC_addr+1], mem[PC_addr]};
end

always @(posedge(clk)) begin
    if(wr_en) begin
        if(bystore) begin
            mem[addr] <= wr_data[7:0];
        end
        else if(hwstore) begin
            {mem [addr+1], mem [addr]} <= wr_data[15:0];
        end
        else begin
            {mem [addr+3], mem [addr+2], mem [addr+1], mem [addr]} <= wr_data;
        end
    end
end

always @(*) begin
    if(bywu) begin
        rd_data = {{24{1'b0}}, mem[addr]};
    end
    else if(byws) begin
        rd_data = {{24{mem[addr][7]}}, mem[addr]};
    end
    else if(hwwu) begin
        rd_data = {{16{1'b0}}, mem[addr+1], mem[addr]};
    end
    else if(hwws) begin
        rd_data = {{16{mem[addr+2][7]}}, mem[addr+1], mem[addr]};
    end
    else begin
        rd_data = {mem [addr+3], mem [addr+2], mem [addr+1], mem [addr]};
    end
end
endmodule