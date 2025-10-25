module PIPE_REG #(parameter WIDTH=5)(
    input wire clk, rst,
    input wire clr, enb,
    input wire [WIDTH-1:0] D,

    output reg [WIDTH-1:0] Q
);

always @(posedge clk or negedge rst) begin
    if(!rst || clr)begin
        Q <= 'b0;
    end
    else begin
        if(enb) begin
            Q <= D;
        end
    end
end
    
endmodule