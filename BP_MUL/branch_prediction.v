module BRANCH_PREDICTION (
    input wire clk, rst,
    input wire [5:0] opcode,
    input wire [3:0] bra_inst_addr,
    input wire decorincorstay,

    output reg bpOut,
    output reg bpOutD
);

reg [5:0] opcode_prev;
reg [3:0] bra_inst_addr_prev;
reg [1:0] btb [(2**4)-1:0];
reg [1:0] updated_value;
integer i;

always @(posedge clk or negedge rst) begin
    if(!rst) begin
        for(i=0; i<16; i=i+1) begin
            btb[i] <= 2'b00;
        end
        opcode_prev <= 6'b000000;
        bra_inst_addr_prev <= 4'b0000;
        bpOutD <= 1'b0;
    end
    else begin
        opcode_prev <= opcode;
        bra_inst_addr_prev <= bra_inst_addr;
        btb[bra_inst_addr_prev] <= updated_value;
        bpOutD <= bpOut;
    end
end


always @(*) begin
    if(opcode_prev==6'b000100 || opcode_prev==6'b000101 || opcode_prev==6'b000110 || opcode_prev==6'b000111 || opcode_prev==6'b000001) begin
        if(decorincorstay==1'b1) begin
            if(btb[bra_inst_addr_prev]==2'b11) begin
                updated_value = btb[bra_inst_addr_prev];
            end
            else begin
                updated_value = btb[bra_inst_addr_prev] + 2'b01;
            end
        end
        else begin
            if(btb[bra_inst_addr_prev]==2'b00) begin
                updated_value = btb[bra_inst_addr_prev];
            end
            else begin
                updated_value = btb[bra_inst_addr_prev] - 2'b01;
            end
        end
    end
    else begin
        updated_value = btb[bra_inst_addr_prev];
    end
end

always @(*) begin
    if(opcode==6'b000100 || opcode==6'b000101 || opcode==6'b000110 || opcode==6'b000111 || opcode==6'b000001) begin
        bpOut = btb[bra_inst_addr_prev][1];
    end
    else begin
        bpOut = 1'b0;
    end
end
    
endmodule