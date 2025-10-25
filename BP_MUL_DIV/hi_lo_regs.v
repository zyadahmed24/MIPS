module HI_LO_REGS (
    input wire clk, rst,
    input wire [31:0] H_INPUT,
    input wire [31:0] L_INPUT,
    
    output reg [31:0] hi,
    output reg [31:0] lo
);

always @(posedge clk or negedge rst) begin
    if(!rst) begin
        hi <= 32'h00000000;
        lo <= 32'h00000000;
    end
    else begin
        hi <= H_INPUT;
        lo <= L_INPUT;
    end
end
    
endmodule