module SHIFT (
    input wire [3:0]  EXE,
    input wire [25:0] OP,
    output reg [31:0] OU
);
    
always @(*) begin
    OU = {EXE, OP, 2'b00};
end

endmodule