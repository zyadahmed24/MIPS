module REGISTER_FILE (
//input
input wire clk,
input wire rst,
input wire wr_en3,
input wire [4:0] rd_addr1,
input wire [4:0] rd_addr2,
input wire [4:0] wr_addr3,
input wire [31:0] wr_data3,
input wire ra_we,
input wire [31:0] ra_input,
//output
output wire [31:0] rd_data1,
output wire [31:0] rd_data2,
output reg [3:0] ext_output
);

reg [31:0] register_file [0:31];
assign rd_data1 = (rd_addr1 != 0)? register_file[rd_addr1]:0;
assign rd_data2 = (rd_addr2 != 0)? register_file[rd_addr2]:0;


always @(*) begin
	ext_output = register_file[16][3:0];
end

integer i;
always @(negedge clk or negedge rst) begin
    if(!rst) begin
        for(i=0; i<32; i=i+1)begin
            register_file[i] = 0;
        end
    end
    else begin
        if (wr_en3)
        register_file[wr_addr3] <= wr_data3;

        if(ra_we)
        register_file[31] <= ra_input;
    end
end
endmodule