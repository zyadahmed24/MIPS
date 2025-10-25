module INST_MEMORY (
    input wire [11:0] ADDRESS, 
    
    output reg [31:0] RD
);

reg [7:0] mem [(2**12)-1:0];

//little endian
always @(*) begin
    RD = {mem[ADDRESS+3], mem[ADDRESS+2], mem[ADDRESS+1], mem[ADDRESS]};
end
    
endmodule