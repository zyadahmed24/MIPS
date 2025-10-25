module MUX #(parameter WIDTH=5) (
    input wire [WIDTH-1:0] A0,
    input wire [WIDTH-1:0] A1,
    input wire sel,

    output reg [WIDTH-1:0] OU
);

always @(*) begin
    if(sel) begin
        OU = A1;
    end
    else begin
        OU = A0;
    end
end
    
endmodule

module MUX4 #(parameter WIDTH=5) (
    input wire [WIDTH-1:0] A0,
    input wire [WIDTH-1:0] A1,
    input wire [WIDTH-1:0] A2,
    input wire [WIDTH-1:0] A3,
    input wire [1:0] sel,

    output reg [WIDTH-1:0] OU
);

always @(*) begin
    case (sel)
        2'b00: OU = A0;
        2'b01: OU = A1;
        2'b10: OU = A2;
        2'b11: OU = A3; 
        default: OU = A0;
    endcase
end
    
endmodule