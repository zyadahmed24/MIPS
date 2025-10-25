module INST_MEMORY (
    input wire [12-1:0] PC_addr, 
    
    output reg [32-1:0] instruction
);

reg [7:0] mem [(2**12)-1:0];

//little endian
always @(*) begin
    instruction = {mem[PC_addr+3], mem[PC_addr+2], mem[PC_addr+1], mem[PC_addr]};
end
    
endmodule