module SHIFTADD (
    input wire [31:0] OP1,
    input wire [31:0] OP2,

    output reg [31:0] RES
);

always @(*) begin
    RES = (OP1<<2) + OP2;
end
    
endmodule