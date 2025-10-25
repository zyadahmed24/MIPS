module PC_INC (
    input wire [31:0] PC,
    output reg [31:0] PC_NEXT
);

always @(*) begin
    PC_NEXT = PC + 4;
end
    
endmodule