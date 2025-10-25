module PC_REG (
    input wire clk, rst,
    input wire [31:0] PC_NEXT,

    output reg [31:0] PC
);

always @(posedge clk or negedge rst) begin
    if(!rst)begin
        PC <= 0;
    end
    else begin
        PC <= PC_NEXT;
    end
end
    
endmodule