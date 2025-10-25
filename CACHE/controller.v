module ctrl_unit (
// inputs
input wire [5:0] funct,
input wire [5:0] opcode,
input wire ovf,
input wire divz,
// outputs
output reg reg_write,
output reg [1:0] mem_to_reg,
output reg mem_write,
output reg mem_read,
output reg [4:0] alu_control,
output reg alu_src,
output reg reg_dst,
output reg branch,
output reg branch_ltz_gez,
output reg branch_nz,
output reg branch_ltez,
output reg branch_gtz,
output reg jump,
output reg jumpRegister,
output reg r_link,
output reg [1:0] hilomove,
output reg [1:0] tohi,
output reg [1:0] tolo,
output reg bywu,
output reg byws,
output reg hwwu,
output reg hwws,
output reg bystore,
output reg hwstore,
output reg EPCWrite,
output reg SyscallE,
output reg BPE,
output reg UDIE,
output reg EPCJump,
output reg CauseWrite
);
reg [3:0] alu_op;

reg reg_write_out;
reg reg_write_in ;
reg EPCJump1;
reg EPCJump2;
reg EPCJump3;
reg UDIE1;
reg UDIE2;
reg EPCWrite1;
reg EPCWrite2;
reg EPCWrite3;
reg CauseWrite1;
reg CauseWrite2;
reg CauseWrite3;

always @(*) begin
    reg_write = reg_write_out & reg_write_in;
    UDIE = UDIE1 | UDIE2;
    EPCJump = EPCJump1 | EPCJump2 | EPCJump3;
    EPCWrite = EPCWrite1 | EPCWrite2 | EPCWrite3;
    CauseWrite = CauseWrite1 | CauseWrite2 | CauseWrite3;
end

always @(*) begin
    if(ovf==1'b1 || divz==1'b1)begin
        EPCJump3 = 1'b1;
        EPCWrite3 = 1'b1;
        CauseWrite3 = 1'b1;
    end
    else begin
        EPCJump3 = 1'b0;
        EPCWrite3 = 1'b0;
        CauseWrite3 = 1'b0;
    end
end

always @(*) begin
case (opcode)
6'b000000 : begin reg_write_out=1; reg_dst=1; alu_src=0; branch=0; branch_nz=0; branch_ltz_gez=0; branch_ltez=0; branch_gtz=0; mem_write=0; mem_read=0; mem_to_reg=2'b00; alu_op=4'b0010; jump=0; bywu=0; byws=0; hwwu=0; hwws=0; bystore=0; hwstore=0; UDIE1=0; EPCJump1=0; CauseWrite1=0; EPCWrite1=0; end // R-type
6'b100011 : begin reg_write_out=1; reg_dst=0; alu_src=1; branch=0; branch_nz=0; branch_ltz_gez=0; branch_ltez=0; branch_gtz=0; mem_write=0; mem_read=1; mem_to_reg=2'b01; alu_op=4'b0000; jump=0; bywu=0; byws=0; hwwu=0; hwws=0; bystore=0; hwstore=0; UDIE1=0; EPCJump1=0; CauseWrite1=0; EPCWrite1=0; end // lw
6'b101011 : begin reg_write_out=0; reg_dst=0; alu_src=1; branch=0; branch_nz=0; branch_ltz_gez=0; branch_ltez=0; branch_gtz=0; mem_write=1; mem_read=0; mem_to_reg=2'b00; alu_op=4'b0000; jump=0; bywu=0; byws=0; hwwu=0; hwws=0; bystore=0; hwstore=0; UDIE1=0; EPCJump1=0; CauseWrite1=0; EPCWrite1=0; end // sw
6'b000100 : begin reg_write_out=0; reg_dst=0; alu_src=0; branch=1; branch_nz=0; branch_ltz_gez=0; branch_ltez=0; branch_gtz=0; mem_write=0; mem_read=0; mem_to_reg=2'b00; alu_op=4'b0001; jump=0; bywu=0; byws=0; hwwu=0; hwws=0; bystore=0; hwstore=0; UDIE1=0; EPCJump1=0; CauseWrite1=0; EPCWrite1=0; end // beq
6'b001000 : begin reg_write_out=1; reg_dst=0; alu_src=1; branch=0; branch_nz=0; branch_ltz_gez=0; branch_ltez=0; branch_gtz=0; mem_write=0; mem_read=0; mem_to_reg=2'b00; alu_op=4'b0000; jump=0; bywu=0; byws=0; hwwu=0; hwws=0; bystore=0; hwstore=0; UDIE1=0; EPCJump1=0; CauseWrite1=0; EPCWrite1=0; end // addi
6'b000010 : begin reg_write_out=0; reg_dst=0; alu_src=0; branch=0; branch_nz=0; branch_ltz_gez=0; branch_ltez=0; branch_gtz=0; mem_write=0; mem_read=0; mem_to_reg=2'b00; alu_op=4'b0000; jump=1; bywu=0; byws=0; hwwu=0; hwws=0; bystore=0; hwstore=0; UDIE1=0; EPCJump1=0; CauseWrite1=0; EPCWrite1=0; end // j
6'b000001 : begin reg_write_out=0; reg_dst=0; alu_src=0; branch=0; branch_nz=0; branch_ltz_gez=1; branch_ltez=0; branch_gtz=0; mem_write=0; mem_read=0; mem_to_reg=2'b00; alu_op=4'b0011; jump=0; bywu=0; byws=0; hwwu=0; hwws=0; bystore=0; hwstore=0; UDIE1=0; EPCJump1=0; CauseWrite1=0; EPCWrite1=0; end // bltz/bgez             //3   //new2
6'b000011 : begin reg_write_out=0; reg_dst=0; alu_src=0; branch=0; branch_nz=0; branch_ltz_gez=0; branch_ltez=0; branch_gtz=0; mem_write=0; mem_read=0; mem_to_reg=2'b00; alu_op=4'b0100; jump=1; bywu=0; byws=0; hwwu=0; hwws=0; bystore=0; hwstore=0; UDIE1=0; EPCJump1=0; CauseWrite1=0; EPCWrite1=0; end // jumb and link         //4   //new2
6'b000101 : begin reg_write_out=0; reg_dst=0; alu_src=0; branch=0; branch_nz=1; branch_ltz_gez=0; branch_ltez=0; branch_gtz=0; mem_write=0; mem_read=0; mem_to_reg=2'b00; alu_op=4'b0001; jump=0; bywu=0; byws=0; hwwu=0; hwws=0; bystore=0; hwstore=0; UDIE1=0; EPCJump1=0; CauseWrite1=0; EPCWrite1=0; end // bne                   //5   //new2
6'b000110 : begin reg_write_out=0; reg_dst=0; alu_src=0; branch=0; branch_nz=0; branch_ltz_gez=0; branch_ltez=1; branch_gtz=0; mem_write=0; mem_read=0; mem_to_reg=2'b00; alu_op=4'b0011; jump=0; bywu=0; byws=0; hwwu=0; hwws=0; bystore=0; hwstore=0; UDIE1=0; EPCJump1=0; CauseWrite1=0; EPCWrite1=0; end // blez                  //6   //new2
6'b000111 : begin reg_write_out=0; reg_dst=0; alu_src=0; branch=0; branch_nz=0; branch_ltz_gez=0; branch_ltez=0; branch_gtz=1; mem_write=0; mem_read=0; mem_to_reg=2'b00; alu_op=4'b0011; jump=0; bywu=0; byws=0; hwwu=0; hwws=0; bystore=0; hwstore=0; UDIE1=0; EPCJump1=0; CauseWrite1=0; EPCWrite1=0; end // bgtz                  //7   //new2
6'b001001 : begin reg_write_out=1; reg_dst=0; alu_src=1; branch=0; branch_nz=0; branch_ltz_gez=0; branch_ltez=0; branch_gtz=0; mem_write=0; mem_read=0; mem_to_reg=2'b00; alu_op=4'b0101; jump=0; bywu=0; byws=0; hwwu=0; hwws=0; bystore=0; hwstore=0; UDIE1=0; EPCJump1=0; CauseWrite1=0; EPCWrite1=0; end // add imm unsigned      //8   //new2
6'b001010 : begin reg_write_out=1; reg_dst=0; alu_src=1; branch=0; branch_nz=0; branch_ltz_gez=0; branch_ltez=0; branch_gtz=0; mem_write=0; mem_read=0; mem_to_reg=2'b00; alu_op=4'b0110; jump=0; bywu=0; byws=0; hwwu=0; hwws=0; bystore=0; hwstore=0; UDIE1=0; EPCJump1=0; CauseWrite1=0; EPCWrite1=0; end // set less than imm     //9   //new2
6'b001011 : begin reg_write_out=1; reg_dst=0; alu_src=1; branch=0; branch_nz=0; branch_ltz_gez=0; branch_ltez=0; branch_gtz=0; mem_write=0; mem_read=0; mem_to_reg=2'b00; alu_op=4'b0111; jump=0; bywu=0; byws=0; hwwu=0; hwws=0; bystore=0; hwstore=0; UDIE1=0; EPCJump1=0; CauseWrite1=0; EPCWrite1=0; end // set less than imm uns //10  //new2
6'b001100 : begin reg_write_out=1; reg_dst=0; alu_src=1; branch=0; branch_nz=0; branch_ltz_gez=0; branch_ltez=0; branch_gtz=0; mem_write=0; mem_read=0; mem_to_reg=2'b00; alu_op=4'b1000; jump=0; bywu=0; byws=0; hwwu=0; hwws=0; bystore=0; hwstore=0; UDIE1=0; EPCJump1=0; CauseWrite1=0; EPCWrite1=0; end // and imm               //11  //new2
6'b001101 : begin reg_write_out=1; reg_dst=0; alu_src=1; branch=0; branch_nz=0; branch_ltz_gez=0; branch_ltez=0; branch_gtz=0; mem_write=0; mem_read=0; mem_to_reg=2'b00; alu_op=4'b1001; jump=0; bywu=0; byws=0; hwwu=0; hwws=0; bystore=0; hwstore=0; UDIE1=0; EPCJump1=0; CauseWrite1=0; EPCWrite1=0; end // or  imm               //12  //new2
6'b001110 : begin reg_write_out=1; reg_dst=0; alu_src=1; branch=0; branch_nz=0; branch_ltz_gez=0; branch_ltez=0; branch_gtz=0; mem_write=0; mem_read=0; mem_to_reg=2'b00; alu_op=4'b1010; jump=0; bywu=0; byws=0; hwwu=0; hwws=0; bystore=0; hwstore=0; UDIE1=0; EPCJump1=0; CauseWrite1=0; EPCWrite1=0; end // xor imm               //13  //new2
6'b001111 : begin reg_write_out=1; reg_dst=0; alu_src=1; branch=0; branch_nz=0; branch_ltz_gez=0; branch_ltez=0; branch_gtz=0; mem_write=0; mem_read=0; mem_to_reg=2'b00; alu_op=4'b1011; jump=0; bywu=0; byws=0; hwwu=0; hwws=0; bystore=0; hwstore=0; UDIE1=0; EPCJump1=0; CauseWrite1=0; EPCWrite1=0; end // load upper imm        //14  //new2
6'b011100 : begin reg_write_out=1; reg_dst=1; alu_src=0; branch=0; branch_nz=0; branch_ltz_gez=0; branch_ltez=0; branch_gtz=0; mem_write=0; mem_read=0; mem_to_reg=2'b00; alu_op=4'b1100; jump=0; bywu=0; byws=0; hwwu=0; hwws=0; bystore=0; hwstore=0; UDIE1=0; EPCJump1=0; CauseWrite1=0; EPCWrite1=0; end // multiply 32           //15  //new2
6'b100000 : begin reg_write_out=1; reg_dst=0; alu_src=1; branch=0; branch_nz=0; branch_ltz_gez=0; branch_ltez=0; branch_gtz=0; mem_write=0; mem_read=1; mem_to_reg=2'b01; alu_op=4'b1101; jump=0; bywu=0; byws=1; hwwu=0; hwws=0; bystore=0; hwstore=0; UDIE1=0; EPCJump1=0; CauseWrite1=0; EPCWrite1=0; end // load byte             //16  //new2
6'b100100 : begin reg_write_out=1; reg_dst=0; alu_src=1; branch=0; branch_nz=0; branch_ltz_gez=0; branch_ltez=0; branch_gtz=0; mem_write=0; mem_read=1; mem_to_reg=2'b01; alu_op=4'b1101; jump=0; bywu=1; byws=0; hwwu=0; hwws=0; bystore=0; hwstore=0; UDIE1=0; EPCJump1=0; CauseWrite1=0; EPCWrite1=0; end // load byte uns         //17  //new2
6'b100001 : begin reg_write_out=1; reg_dst=0; alu_src=1; branch=0; branch_nz=0; branch_ltz_gez=0; branch_ltez=0; branch_gtz=0; mem_write=0; mem_read=1; mem_to_reg=2'b01; alu_op=4'b1101; jump=0; bywu=0; byws=0; hwwu=0; hwws=1; bystore=0; hwstore=0; UDIE1=0; EPCJump1=0; CauseWrite1=0; EPCWrite1=0; end // load hw               //18  //new2
6'b100101 : begin reg_write_out=1; reg_dst=0; alu_src=1; branch=0; branch_nz=0; branch_ltz_gez=0; branch_ltez=0; branch_gtz=0; mem_write=0; mem_read=1; mem_to_reg=2'b01; alu_op=4'b1101; jump=0; bywu=0; byws=0; hwwu=1; hwws=0; bystore=0; hwstore=0; UDIE1=0; EPCJump1=0; CauseWrite1=0; EPCWrite1=0; end // load hw  uns          //19  //new2
6'b101000 : begin reg_write_out=0; reg_dst=0; alu_src=1; branch=0; branch_nz=0; branch_ltz_gez=0; branch_ltez=0; branch_gtz=0; mem_write=1; mem_read=0; mem_to_reg=2'b00; alu_op=4'b1101; jump=0; bywu=0; byws=0; hwwu=0; hwws=0; bystore=1; hwstore=0; UDIE1=0; EPCJump1=0; CauseWrite1=0; EPCWrite1=0; end // store byte            //20  //new2
6'b101001 : begin reg_write_out=0; reg_dst=0; alu_src=1; branch=0; branch_nz=0; branch_ltz_gez=0; branch_ltez=0; branch_gtz=0; mem_write=1; mem_read=0; mem_to_reg=2'b00; alu_op=4'b1101; jump=0; bywu=0; byws=0; hwwu=0; hwws=0; bystore=0; hwstore=1; UDIE1=0; EPCJump1=0; CauseWrite1=0; EPCWrite1=0; end // store hw              //21  //new2
6'b010000 : begin reg_write_out=1; reg_dst=0; alu_src=0; branch=0; branch_nz=0; branch_ltz_gez=0; branch_ltez=0; branch_gtz=0; mem_write=0; mem_read=0; mem_to_reg=2'b10; alu_op=4'b1101; jump=0; bywu=0; byws=0; hwwu=0; hwws=0; bystore=0; hwstore=0; UDIE1=0; EPCJump1=0; CauseWrite1=0; EPCWrite1=0; end // mfc0/mtc0             //22  //new3
default   : begin reg_write_out=0; reg_dst=0; alu_src=0; branch=0; branch_nz=0; branch_ltz_gez=0; branch_ltez=0; branch_gtz=0; mem_write=0; mem_read=0; mem_to_reg=2'b00; alu_op=4'b0000; jump=0; bywu=0; byws=0; hwwu=0; hwws=0; bystore=0; hwstore=0; UDIE1=1; EPCJump1=1; CauseWrite1=1; EPCWrite1=1; end // default
endcase
end

always @(*) begin
casex({alu_op ,funct})
10'b0000_xxxxxx : begin alu_control = 5'b00010; hilomove = 2'b00; tohi = 2'b00; tolo = 2'b00; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b1; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//add                     //2
10'b0001_xxxxxx : begin alu_control = 5'b00110; hilomove = 2'b00; tohi = 2'b00; tolo = 2'b00; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b1; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//subtract                //6
10'b0010_100100 : begin alu_control = 5'b00000; hilomove = 2'b00; tohi = 2'b00; tolo = 2'b00; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b1; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//and                     //0
10'b0010_100101 : begin alu_control = 5'b00001; hilomove = 2'b00; tohi = 2'b00; tolo = 2'b00; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b1; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//or                      //1
10'b0010_100000 : begin alu_control = 5'b00010; hilomove = 2'b00; tohi = 2'b00; tolo = 2'b00; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b1; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//add                     //2
10'b0010_000000 : begin alu_control = 5'b00011; hilomove = 2'b00; tohi = 2'b00; tolo = 2'b00; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b1; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//shift left logical      //3   //new
10'b0010_000010 : begin alu_control = 5'b00100; hilomove = 2'b00; tohi = 2'b00; tolo = 2'b00; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b1; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//shift right logical     //4   //new
10'b0010_000011 : begin alu_control = 5'b00101; hilomove = 2'b00; tohi = 2'b00; tolo = 2'b00; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b1; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//shift right arithmatic  //5   //new
10'b0010_100010 : begin alu_control = 5'b00110; hilomove = 2'b00; tohi = 2'b00; tolo = 2'b00; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b1; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//subtract                //6
10'b0010_101010 : begin alu_control = 5'b00111; hilomove = 2'b00; tohi = 2'b00; tolo = 2'b00; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b1; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//set less than           //7
10'b0010_000100 : begin alu_control = 5'b01000; hilomove = 2'b00; tohi = 2'b00; tolo = 2'b00; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b1; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//shift left logic varib  //8   //new
10'b0010_000110 : begin alu_control = 5'b01001; hilomove = 2'b00; tohi = 2'b00; tolo = 2'b00; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b1; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//shift right logic varib //9   //new
10'b0010_000111 : begin alu_control = 5'b01010; hilomove = 2'b00; tohi = 2'b00; tolo = 2'b00; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b1; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//shift right arith varib //10  //new
10'b0010_100110 : begin alu_control = 5'b01011; hilomove = 2'b00; tohi = 2'b00; tolo = 2'b00; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b1; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//xor                     //11  //new2
10'b0010_100111 : begin alu_control = 5'b01100; hilomove = 2'b00; tohi = 2'b00; tolo = 2'b00; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b1; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//nor                     //12  //new2
10'b0010_101010 : begin alu_control = 5'b01101; hilomove = 2'b00; tohi = 2'b00; tolo = 2'b00; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b1; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//set less than           //13  //new2 //revise
10'b0010_011000 : begin alu_control = 5'b01110; hilomove = 2'b00; tohi = 2'b01; tolo = 2'b01; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b0; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//multiply                //14  //new2
10'b0010_011010 : begin alu_control = 5'b01111; hilomove = 2'b00; tohi = 2'b01; tolo = 2'b01; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b0; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//divide                  //15  //new2
10'b0010_010000 : begin alu_control = 5'b10000; hilomove = 2'b10; tohi = 2'b00; tolo = 2'b00; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b1; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//move from hi            //16  //new2 //move
10'b0010_010001 : begin alu_control = 5'b10001; hilomove = 2'b00; tohi = 2'b10; tolo = 2'b00; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b0; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//move to hi              //17  //new2 //move
10'b0010_010010 : begin alu_control = 5'b10010; hilomove = 2'b01; tohi = 2'b00; tolo = 2'b00; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b1; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//move from lo            //18  //new2 //move
10'b0010_010011 : begin alu_control = 5'b10011; hilomove = 2'b00; tohi = 2'b00; tolo = 2'b10; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b0; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//move to lo              //19  //new2 //move
10'b0010_011001 : begin alu_control = 5'b10100; hilomove = 2'b00; tohi = 2'b01; tolo = 2'b01; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b0; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//multiply unsigned       //20  //new2
10'b0010_011011 : begin alu_control = 5'b10101; hilomove = 2'b00; tohi = 2'b01; tolo = 2'b01; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b0; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//divide unsigned         //21  //new2
10'b0010_100001 : begin alu_control = 5'b10110; hilomove = 2'b00; tohi = 2'b00; tolo = 2'b00; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b1; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//add unsigned            //22  //new2
10'b0010_100011 : begin alu_control = 5'b10111; hilomove = 2'b00; tohi = 2'b00; tolo = 2'b00; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b1; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//subtract unsigned       //23  //new2
10'b0010_101011 : begin alu_control = 5'b11000; hilomove = 2'b00; tohi = 2'b00; tolo = 2'b00; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b1; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//set less than unsigned  //24  //new2
10'b0010_001000 : begin alu_control = 5'b11001; hilomove = 2'b00; tohi = 2'b00; tolo = 2'b00; jumpRegister = 1'b1; r_link = 1'b0; reg_write_in = 1'b0; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//jump register           //25  //new2
10'b0010_001001 : begin alu_control = 5'b11010; hilomove = 2'b00; tohi = 2'b00; tolo = 2'b00; jumpRegister = 1'b1; r_link = 1'b1; reg_write_in = 1'b0; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//jump and link register  //26  //new2
10'b0011_xxxxxx : begin alu_control = 5'b11011; hilomove = 2'b00; tohi = 2'b00; tolo = 2'b00; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b0; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//branch ltz/gez          //27  //new2
10'b0100_xxxxxx : begin alu_control = 5'b11011; hilomove = 2'b00; tohi = 2'b00; tolo = 2'b00; jumpRegister = 1'b0; r_link = 1'b1; reg_write_in = 1'b0; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//branch ltz/gez          //27  //new2
10'b0101_xxxxxx : begin alu_control = 5'b10110; hilomove = 2'b00; tohi = 2'b00; tolo = 2'b00; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b1; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//add imm unsigned        //22  //new2
10'b0110_xxxxxx : begin alu_control = 5'b00111; hilomove = 2'b00; tohi = 2'b00; tolo = 2'b00; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b1; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//set less than imm       //22  //new2
10'b0111_xxxxxx : begin alu_control = 5'b11000; hilomove = 2'b00; tohi = 2'b00; tolo = 2'b00; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b1; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//set less than imm uns   //22  //new2
10'b1000_xxxxxx : begin alu_control = 5'b11100; hilomove = 2'b00; tohi = 2'b00; tolo = 2'b00; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b1; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//and imm                 //22  //new2
10'b1001_xxxxxx : begin alu_control = 5'b11011; hilomove = 2'b00; tohi = 2'b00; tolo = 2'b00; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b1; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//or  imm                 //22  //new2
10'b1010_xxxxxx : begin alu_control = 5'b11101; hilomove = 2'b00; tohi = 2'b00; tolo = 2'b00; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b1; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//xor imm                 //22  //new2
10'b1011_xxxxxx : begin alu_control = 5'b11001; hilomove = 2'b00; tohi = 2'b00; tolo = 2'b00; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b1; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//load upper imm          //22  //new2
10'b1100_000010 : begin alu_control = 5'b11010; hilomove = 2'b00; tohi = 2'b00; tolo = 2'b00; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b1; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//multiply 32             //22  //new2
10'b1101_xxxxxx : begin alu_control = 5'b00010; hilomove = 2'b00; tohi = 2'b00; tolo = 2'b00; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b1; SyscallE=0; BPE=0; EPCJump2=0; UDIE2=0; CauseWrite2=0; EPCWrite2=0; end//load byte               //22  //new2
10'b0010_001100 : begin alu_control = 5'b00010; hilomove = 2'b00; tohi = 2'b00; tolo = 2'b00; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b0; SyscallE=1; BPE=0; EPCJump2=1; UDIE2=0; CauseWrite2=1; EPCWrite2=1; end//syscall                 //22  //new3
10'b0010_001101 : begin alu_control = 5'b00010; hilomove = 2'b00; tohi = 2'b00; tolo = 2'b00; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b0; SyscallE=0; BPE=1; EPCJump2=1; UDIE2=0; CauseWrite2=1; EPCWrite2=1; end//break                   //22  //new3
default         : begin alu_control = 5'b00000; hilomove = 2'b00; tohi = 2'b00; tolo = 2'b00; jumpRegister = 1'b0; r_link = 1'b0; reg_write_in = 1'b0; SyscallE=0; BPE=0; EPCJump2=1; UDIE2=1; CauseWrite2=1; EPCWrite2=1; end//default
endcase
end

endmodule