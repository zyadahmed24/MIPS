`timescale 1ns/1ps
module NEW_CACHE (
    input wire clk, rst,
    input wire [31:0] cpu_addr,
    input wire [31:0] cpu_data,
    input wire load, store,
    input wire [31:0] mem_data,
    input wire bywu,
    input wire byws,
    input wire hwwu,
    input wire hwws,
    input wire bystore,
    input wire hwstore,

    output reg mem_read,
    output reg [31:0] mem_addr,
    output reg [31:0] word_to_cpu,
    output reg cache_stall,
    output reg [31:0] word_to_mem_direct_store,
    output reg [31:0] addr_to_mem_direct_store,
    output reg mem_write_en_direct_store,
    output reg replace_enable,
    output reg [31:0] word_to_mem_replace,
    output reg [31:0] addr_to_mem_replace
);

localparam IDLE = 2'b00;
localparam QUES = 2'b01;
localparam MFTH1 = 2'b10;
localparam MFTH2 = 2'b11;

localparam WORD_SIZE = 32;
localparam BLOCK_SIZE = 16 * WORD_SIZE;
localparam SET_ENTRY_SIZE = 2 * BLOCK_SIZE;
localparam TAG_SIZE = 20;
localparam TAG_ENTRY_SIZE = 2 * TAG_SIZE;
localparam NUMBER_OF_SETS = 64;

reg [SET_ENTRY_SIZE-1:0] set_data [NUMBER_OF_SETS-1:0];
reg [TAG_ENTRY_SIZE-1:0] set_tag  [NUMBER_OF_SETS-1:0];

reg [1:0] set_use [NUMBER_OF_SETS-1:0];
reg [1:0] set_dir [NUMBER_OF_SETS-1:0];
reg [1:0] set_val [NUMBER_OF_SETS-1:0];

reg [31:0] temp [15:0];


reg [1:0] current;
reg [1:0] next;

reg [4:0] fetch_counter;
reg [4:0] fetch_counter_reg;

reg [31:0] cpu_addr_reg;

always @(posedge clk or negedge rst) begin
    if(!rst) begin
        current <= IDLE;
    end
    else begin
        current <= next;
    end
end

wire debug;
wire debug2;
wire debug3;
assign debug = (set_tag[cpu_addr[11:6]][19:0]==cpu_addr[31:12])? 1:0;
assign debug2 = (set_val[cpu_addr_reg[11:6]][0]==1'b1 || set_val[cpu_addr_reg[11:6]][1]==1'b1)? 1:0;
assign debug3 = (fetch_counter == 5'b0)? 1:0;

always @(*) begin
    case (current)
        IDLE : begin
            if(load==1'b1 || store==1'b1) begin
                next = QUES;
            end
            else begin
                next = IDLE;
            end
        end
        QUES : begin
            if(set_val[cpu_addr_reg[11:6]][0]==1'b1 || set_val[cpu_addr_reg[11:6]][1]==1'b1) begin
                if(set_tag[cpu_addr[11:6]][19:0]==cpu_addr[31:12] || set_tag[cpu_addr[11:6]][39:20]==cpu_addr[31:12]) begin
                    if(fetch_counter == 5'b0) begin
                        next = IDLE;
                    end
                    else begin
                        next = MFTH1;
                    end
                end
                else begin
                    next = MFTH1;
                end
            end
            else begin
                next = MFTH1;
            end
        end
        MFTH1 : begin
            next = MFTH2;
        end
        MFTH2 : begin
            if(load==1'b1 || store==1'b1) begin
                next = QUES;
            end
            else if(fetch_counter==5'd16) begin
                next = IDLE;
            end
            else begin
                next = MFTH2;
            end
        end
        default: begin
            if(load==1'b1 || store==1'b1) begin
                next = QUES;
            end
            else begin
                next = IDLE;
            end
        end
    endcase
end

always @(*) begin
    case (current)
        IDLE : begin
            fetch_counter = 5'b0;
            mem_read = 1'b0;
            mem_addr = 0;
            word_to_cpu = 32'b0;
            cache_stall = 1'b0;
        end
        QUES : begin
            fetch_counter = 5'b0;
            mem_read = 1'b0;
            mem_addr = 0;
            if(set_val[cpu_addr_reg[11:6]][0]==1'b1) begin
                if(set_tag[cpu_addr_reg[11:6]][19:0]==cpu_addr_reg[31:12]) begin
                    case (cpu_addr_reg[5:2])
                        4'b0000: begin word_to_cpu = set_data[cpu_addr_reg[11:6]][WORD_SIZE*01-1:WORD_SIZE*00]; end 
                        4'b0001: begin word_to_cpu = set_data[cpu_addr_reg[11:6]][WORD_SIZE*02-1:WORD_SIZE*01]; end 
                        4'b0010: begin word_to_cpu = set_data[cpu_addr_reg[11:6]][WORD_SIZE*03-1:WORD_SIZE*02]; end 
                        4'b0011: begin word_to_cpu = set_data[cpu_addr_reg[11:6]][WORD_SIZE*04-1:WORD_SIZE*03]; end 
                        4'b0100: begin word_to_cpu = set_data[cpu_addr_reg[11:6]][WORD_SIZE*05-1:WORD_SIZE*04]; end 
                        4'b0101: begin word_to_cpu = set_data[cpu_addr_reg[11:6]][WORD_SIZE*06-1:WORD_SIZE*05]; end 
                        4'b0110: begin word_to_cpu = set_data[cpu_addr_reg[11:6]][WORD_SIZE*07-1:WORD_SIZE*06]; end 
                        4'b0111: begin word_to_cpu = set_data[cpu_addr_reg[11:6]][WORD_SIZE*08-1:WORD_SIZE*07]; end 
                        4'b1000: begin word_to_cpu = set_data[cpu_addr_reg[11:6]][WORD_SIZE*09-1:WORD_SIZE*08]; end 
                        4'b1001: begin word_to_cpu = set_data[cpu_addr_reg[11:6]][WORD_SIZE*10-1:WORD_SIZE*09]; end 
                        4'b1010: begin word_to_cpu = set_data[cpu_addr_reg[11:6]][WORD_SIZE*11-1:WORD_SIZE*10]; end 
                        4'b1011: begin word_to_cpu = set_data[cpu_addr_reg[11:6]][WORD_SIZE*12-1:WORD_SIZE*11]; end 
                        4'b1100: begin word_to_cpu = set_data[cpu_addr_reg[11:6]][WORD_SIZE*13-1:WORD_SIZE*12]; end 
                        4'b1101: begin word_to_cpu = set_data[cpu_addr_reg[11:6]][WORD_SIZE*14-1:WORD_SIZE*13]; end 
                        4'b1110: begin word_to_cpu = set_data[cpu_addr_reg[11:6]][WORD_SIZE*15-1:WORD_SIZE*14]; end 
                        4'b1111: begin word_to_cpu = set_data[cpu_addr_reg[11:6]][WORD_SIZE*16-1:WORD_SIZE*15]; end 
                        default: begin word_to_cpu = set_data[cpu_addr_reg[11:6]][WORD_SIZE*01-1:WORD_SIZE*00]; end 
                    endcase
                    cache_stall = 1'b0;
                end
                else begin
                    word_to_cpu = 32'b0;
                    cache_stall = 1'b1;
                end
            end
            else if(set_val[cpu_addr_reg[11:6]][1]==1'b1) begin
                if(set_tag[cpu_addr_reg[11:6]][39:20]==cpu_addr_reg[31:12]) begin
                    case (cpu_addr_reg[5:2])
                        4'b0000: begin word_to_cpu = set_data[cpu_addr_reg[11:6]][WORD_SIZE*01-1+512:WORD_SIZE*00+512]; end 
                        4'b0001: begin word_to_cpu = set_data[cpu_addr_reg[11:6]][WORD_SIZE*02-1+512:WORD_SIZE*01+512]; end 
                        4'b0010: begin word_to_cpu = set_data[cpu_addr_reg[11:6]][WORD_SIZE*03-1+512:WORD_SIZE*02+512]; end 
                        4'b0011: begin word_to_cpu = set_data[cpu_addr_reg[11:6]][WORD_SIZE*04-1+512:WORD_SIZE*03+512]; end 
                        4'b0100: begin word_to_cpu = set_data[cpu_addr_reg[11:6]][WORD_SIZE*05-1+512:WORD_SIZE*04+512]; end 
                        4'b0101: begin word_to_cpu = set_data[cpu_addr_reg[11:6]][WORD_SIZE*06-1+512:WORD_SIZE*05+512]; end 
                        4'b0110: begin word_to_cpu = set_data[cpu_addr_reg[11:6]][WORD_SIZE*07-1+512:WORD_SIZE*06+512]; end 
                        4'b0111: begin word_to_cpu = set_data[cpu_addr_reg[11:6]][WORD_SIZE*08-1+512:WORD_SIZE*07+512]; end 
                        4'b1000: begin word_to_cpu = set_data[cpu_addr_reg[11:6]][WORD_SIZE*09-1+512:WORD_SIZE*08+512]; end 
                        4'b1001: begin word_to_cpu = set_data[cpu_addr_reg[11:6]][WORD_SIZE*10-1+512:WORD_SIZE*09+512]; end 
                        4'b1010: begin word_to_cpu = set_data[cpu_addr_reg[11:6]][WORD_SIZE*11-1+512:WORD_SIZE*10+512]; end 
                        4'b1011: begin word_to_cpu = set_data[cpu_addr_reg[11:6]][WORD_SIZE*12-1+512:WORD_SIZE*11+512]; end 
                        4'b1100: begin word_to_cpu = set_data[cpu_addr_reg[11:6]][WORD_SIZE*13-1+512:WORD_SIZE*12+512]; end 
                        4'b1101: begin word_to_cpu = set_data[cpu_addr_reg[11:6]][WORD_SIZE*14-1+512:WORD_SIZE*13+512]; end 
                        4'b1110: begin word_to_cpu = set_data[cpu_addr_reg[11:6]][WORD_SIZE*15-1+512:WORD_SIZE*14+512]; end 
                        4'b1111: begin word_to_cpu = set_data[cpu_addr_reg[11:6]][WORD_SIZE*16-1+512:WORD_SIZE*15+512]; end 
                        default: begin word_to_cpu = set_data[cpu_addr_reg[11:6]][WORD_SIZE*01-1+512:WORD_SIZE*00+512]; end 
                    endcase
                    cache_stall = 1'b0;
                end
                else begin
                    word_to_cpu = 32'b0;
                    cache_stall = 1'b1;
                end
            end
            else begin
                word_to_cpu = 32'b0;
                cache_stall = 1'b1;
            end
        end
        MFTH1 : begin
            fetch_counter = fetch_counter_reg + 1;
            mem_read = 1'b1;
            mem_addr = cpu_addr;
            word_to_cpu = mem_data;
            cache_stall = 1'b0;
        end
        MFTH2 : begin
            fetch_counter = fetch_counter_reg + 1;
            mem_read = 1'b1;
            mem_addr = cpu_addr_reg + fetch_counter_reg;
            word_to_cpu = 32'b0;
            cache_stall = 1'b0;
        end
    endcase
end

reg reged_store;
reg reg_the_store;
always @(posedge clk or negedge rst) begin
    if(!rst) begin
        reged_store = 1'b0;
    end
    else begin
        if(reg_the_store==1'b1) begin
            reged_store = store;
        end
    end
end

reg [31:0] cpu_data_reg;
always @(posedge clk or negedge rst) begin
    if(!rst) begin
        cpu_data_reg = 32'b0;
    end
    else begin
        if(store==1'b1 && current==IDLE) begin
            cpu_data_reg = cpu_data;
        end
    end
end

reg store_written_to_set_data;
always @(*) begin
    case (current)
        IDLE : begin
            if(store==1'b1) begin
                store_written_to_set_data = 1'b0;
                mem_write_en_direct_store = 1'b0;
                reg_the_store = 1'b1;
            end
            else begin
                store_written_to_set_data = 1'b0;
                mem_write_en_direct_store = 1'b0;
                reg_the_store = 1'b0;
            end
        end
        QUES : begin
            if(set_val[cpu_addr_reg[11:6]][0]==1'b1) begin
                if(set_tag[cpu_addr_reg[11:6]][19:0]==cpu_addr_reg[31:12]) begin
                    if(reged_store==1'b1) begin
                        store_written_to_set_data = 1'b1;
                        mem_write_en_direct_store = 1'b0;
                        reg_the_store = 1'b0;
                    end
                    else begin
                        store_written_to_set_data = 1'b0;
                        mem_write_en_direct_store = 1'b0;
                        reg_the_store = 1'b0;
                    end
                end
                else begin
                    if(reged_store==1'b1) begin
                        store_written_to_set_data = 1'b0;
                        mem_write_en_direct_store = 1'b1;
                        reg_the_store = 1'b0;
                    end
                    else begin
                        store_written_to_set_data = 1'b0;
                        mem_write_en_direct_store = 1'b0;
                        reg_the_store = 1'b0;
                    end
                end
            end
            else if(set_val[cpu_addr_reg[11:6]][1]==1'b1) begin
                if(set_tag[cpu_addr_reg[11:6]][39:20]==cpu_addr_reg[31:12]) begin
                    if(reged_store==1'b1) begin
                        store_written_to_set_data = 1'b1;
                        mem_write_en_direct_store = 1'b0;
                        reg_the_store = 1'b0;
                    end
                    else begin
                        store_written_to_set_data = 1'b0;
                        mem_write_en_direct_store = 1'b0;
                        reg_the_store = 1'b0;
                    end
                end
                else begin
                    if(reged_store==1'b1) begin
                        store_written_to_set_data = 1'b0;
                        mem_write_en_direct_store = 1'b1;
                        reg_the_store = 1'b0;
                    end
                    else begin
                        store_written_to_set_data = 1'b0;
                        mem_write_en_direct_store = 1'b0;
                        reg_the_store = 1'b0;
                    end
                end
            end
        end
        default: begin
            store_written_to_set_data = 1'b0;
            mem_write_en_direct_store = 1'b0;
            reg_the_store = 1'b0;
        end
    endcase
end

always @(*) begin
    if(mem_write_en_direct_store) begin
        word_to_mem_direct_store = cpu_data_reg;
        addr_to_mem_direct_store = cpu_addr_reg;
    end
    else begin
        word_to_mem_direct_store = 32'b0;
        addr_to_mem_direct_store = 32'b0;
    end
end

always @(posedge clk or negedge rst) begin
    if(!rst) begin
        fetch_counter_reg <= 5'b0;
    end
    else begin
        fetch_counter_reg <= fetch_counter;
    end
end

always @(posedge clk or negedge rst) begin
    if(!rst) begin
        cpu_addr_reg <= 32'b0;
    end
    else begin
        if(current==IDLE) begin
            cpu_addr_reg <= cpu_addr;
        end
    end
end


integer i;
always @(posedge clk or negedge rst) begin
    if(!rst) begin
        for(i=0; i<NUMBER_OF_SETS; i=i+1) begin
            set_data[i] <= 1024'b0;
            set_tag[i] <= 40'b0;
            set_val[i] <= 2'b0;
            set_use[i] <= 2'b0;
        end
        for(i=0; i<16; i=i+1) begin
            temp[i] <= 32'b0;
        end
        word_to_mem_replace <= 32'b0;
        addr_to_mem_replace <= 32'b0;
        replace_enable <= 1'b0;
    end
    else begin
        if(current==MFTH1||current==MFTH2) begin
            temp[fetch_counter_reg] <= mem_data;
            if(set_use[cpu_addr_reg[11:6]][0]==1'b0) begin
                if(set_dir[cpu_addr_reg[11:6]][0]) begin
                    case (fetch_counter_reg)
                        4'b0000: begin word_to_mem_replace <= set_data[cpu_addr_reg[11:6]][WORD_SIZE*01-1:WORD_SIZE*00]; end 
                        4'b0001: begin word_to_mem_replace <= set_data[cpu_addr_reg[11:6]][WORD_SIZE*02-1:WORD_SIZE*01]; end 
                        4'b0010: begin word_to_mem_replace <= set_data[cpu_addr_reg[11:6]][WORD_SIZE*03-1:WORD_SIZE*02]; end 
                        4'b0011: begin word_to_mem_replace <= set_data[cpu_addr_reg[11:6]][WORD_SIZE*04-1:WORD_SIZE*03]; end 
                        4'b0100: begin word_to_mem_replace <= set_data[cpu_addr_reg[11:6]][WORD_SIZE*05-1:WORD_SIZE*04]; end 
                        4'b0101: begin word_to_mem_replace <= set_data[cpu_addr_reg[11:6]][WORD_SIZE*06-1:WORD_SIZE*05]; end 
                        4'b0110: begin word_to_mem_replace <= set_data[cpu_addr_reg[11:6]][WORD_SIZE*07-1:WORD_SIZE*06]; end 
                        4'b0111: begin word_to_mem_replace <= set_data[cpu_addr_reg[11:6]][WORD_SIZE*08-1:WORD_SIZE*07]; end 
                        4'b1000: begin word_to_mem_replace <= set_data[cpu_addr_reg[11:6]][WORD_SIZE*09-1:WORD_SIZE*08]; end 
                        4'b1001: begin word_to_mem_replace <= set_data[cpu_addr_reg[11:6]][WORD_SIZE*10-1:WORD_SIZE*09]; end 
                        4'b1010: begin word_to_mem_replace <= set_data[cpu_addr_reg[11:6]][WORD_SIZE*11-1:WORD_SIZE*10]; end 
                        4'b1011: begin word_to_mem_replace <= set_data[cpu_addr_reg[11:6]][WORD_SIZE*12-1:WORD_SIZE*11]; end 
                        4'b1100: begin word_to_mem_replace <= set_data[cpu_addr_reg[11:6]][WORD_SIZE*13-1:WORD_SIZE*12]; end 
                        4'b1101: begin word_to_mem_replace <= set_data[cpu_addr_reg[11:6]][WORD_SIZE*14-1:WORD_SIZE*13]; end 
                        4'b1110: begin word_to_mem_replace <= set_data[cpu_addr_reg[11:6]][WORD_SIZE*15-1:WORD_SIZE*14]; end 
                        4'b1111: begin word_to_mem_replace <= set_data[cpu_addr_reg[11:6]][WORD_SIZE*16-1:WORD_SIZE*15]; end 
                        default: begin word_to_mem_replace <= set_data[cpu_addr_reg[11:6]][WORD_SIZE*01-1:WORD_SIZE*00]; end 
                    endcase
                    addr_to_mem_replace <= fetch_counter_reg + {set_tag[cpu_addr_reg[11:6]][19:0], cpu_addr_reg[11:6], 6'b000000};
                    set_dir[cpu_addr_reg[11:6]][0] <= 1'b0;
                    replace_enable = 1'b1;
                end
                else begin
                    replace_enable = 1'b0;
                end
            end
            else if(set_use[cpu_addr_reg[11:6]][1]==1'b0) begin
                if(set_dir[cpu_addr_reg[11:6]][1]) begin
                    case (fetch_counter_reg)
                        4'b0000: begin word_to_mem_replace <= set_data[cpu_addr_reg[11:6]][WORD_SIZE*01-1+512:WORD_SIZE*00+512]; end 
                        4'b0001: begin word_to_mem_replace <= set_data[cpu_addr_reg[11:6]][WORD_SIZE*02-1+512:WORD_SIZE*01+512]; end 
                        4'b0010: begin word_to_mem_replace <= set_data[cpu_addr_reg[11:6]][WORD_SIZE*03-1+512:WORD_SIZE*02+512]; end 
                        4'b0011: begin word_to_mem_replace <= set_data[cpu_addr_reg[11:6]][WORD_SIZE*04-1+512:WORD_SIZE*03+512]; end 
                        4'b0100: begin word_to_mem_replace <= set_data[cpu_addr_reg[11:6]][WORD_SIZE*05-1+512:WORD_SIZE*04+512]; end 
                        4'b0101: begin word_to_mem_replace <= set_data[cpu_addr_reg[11:6]][WORD_SIZE*06-1+512:WORD_SIZE*05+512]; end 
                        4'b0110: begin word_to_mem_replace <= set_data[cpu_addr_reg[11:6]][WORD_SIZE*07-1+512:WORD_SIZE*06+512]; end 
                        4'b0111: begin word_to_mem_replace <= set_data[cpu_addr_reg[11:6]][WORD_SIZE*08-1+512:WORD_SIZE*07+512]; end 
                        4'b1000: begin word_to_mem_replace <= set_data[cpu_addr_reg[11:6]][WORD_SIZE*09-1+512:WORD_SIZE*08+512]; end 
                        4'b1001: begin word_to_mem_replace <= set_data[cpu_addr_reg[11:6]][WORD_SIZE*10-1+512:WORD_SIZE*09+512]; end 
                        4'b1010: begin word_to_mem_replace <= set_data[cpu_addr_reg[11:6]][WORD_SIZE*11-1+512:WORD_SIZE*10+512]; end 
                        4'b1011: begin word_to_mem_replace <= set_data[cpu_addr_reg[11:6]][WORD_SIZE*12-1+512:WORD_SIZE*11+512]; end 
                        4'b1100: begin word_to_mem_replace <= set_data[cpu_addr_reg[11:6]][WORD_SIZE*13-1+512:WORD_SIZE*12+512]; end 
                        4'b1101: begin word_to_mem_replace <= set_data[cpu_addr_reg[11:6]][WORD_SIZE*14-1+512:WORD_SIZE*13+512]; end 
                        4'b1110: begin word_to_mem_replace <= set_data[cpu_addr_reg[11:6]][WORD_SIZE*15-1+512:WORD_SIZE*14+512]; end 
                        4'b1111: begin word_to_mem_replace <= set_data[cpu_addr_reg[11:6]][WORD_SIZE*16-1+512:WORD_SIZE*15+512]; end 
                        default: begin word_to_mem_replace <= set_data[cpu_addr_reg[11:6]][WORD_SIZE*01-1+512:WORD_SIZE*00+512]; end 
                    endcase
                    addr_to_mem_replace <= fetch_counter_reg + {set_tag[cpu_addr_reg[11:6]][39:20], cpu_addr_reg[11:6], 6'b000000};
                    set_dir[cpu_addr_reg[11:6]][1] <= 1'b0;
                    replace_enable = 1'b1;
                end
                else begin
                    replace_enable = 1'b0;
                end
            end
        end
        // load
        if(fetch_counter_reg==5'd16) begin
            if(set_use[cpu_addr_reg[11:6]][0]==1'b0) begin
                set_data[cpu_addr_reg[11:6]][511:0] <= {temp[16],
                                                        temp[15], temp[14], temp[13], temp[12],
                                                        temp[11], temp[10], temp[09], temp[08],
                                                        temp[07], temp[06], temp[05], temp[04],
                                                        temp[03], temp[02], temp[01], temp[00]};
                set_tag[cpu_addr_reg[11:6]][19:0] <= cpu_addr_reg[31:12];
                set_val[cpu_addr_reg[11:6]][0] <= 1'b1;
                set_use[cpu_addr_reg[11:6]][0] <= 1'b1;
                set_use[cpu_addr_reg[11:6]][1] <= 1'b0;
            end
            else begin
                set_data[cpu_addr_reg[11:6]][1024:512] <= {temp[16],
                                                        temp[15], temp[14], temp[13], temp[12],
                                                        temp[11], temp[10], temp[09], temp[08],
                                                        temp[07], temp[06], temp[05], temp[04],
                                                        temp[03], temp[02], temp[01], temp[00]};
                set_tag[cpu_addr_reg[11:6]][39:20] <= cpu_addr_reg[31:12];
                set_val[cpu_addr_reg[11:6]][1] <= 1'b1;
                set_use[cpu_addr_reg[11:6]][0] <= 1'b0;
                set_use[cpu_addr_reg[11:6]][1] <= 1'b1;
            end
        end
        // Store
        if(reged_store && store_written_to_set_data) begin
            if(set_tag[cpu_addr_reg[11:6]][19:0]==cpu_addr_reg[31:12]) begin
                case (cpu_addr_reg[5:2])
                    4'b0000: begin set_data[cpu_addr_reg[11:6]][WORD_SIZE*01-1:WORD_SIZE*00] = cpu_data_reg; end 
                    4'b0001: begin set_data[cpu_addr_reg[11:6]][WORD_SIZE*02-1:WORD_SIZE*01] = cpu_data_reg; end 
                    4'b0010: begin set_data[cpu_addr_reg[11:6]][WORD_SIZE*03-1:WORD_SIZE*02] = cpu_data_reg; end 
                    4'b0011: begin set_data[cpu_addr_reg[11:6]][WORD_SIZE*04-1:WORD_SIZE*03] = cpu_data_reg; end 
                    4'b0100: begin set_data[cpu_addr_reg[11:6]][WORD_SIZE*05-1:WORD_SIZE*04] = cpu_data_reg; end 
                    4'b0101: begin set_data[cpu_addr_reg[11:6]][WORD_SIZE*06-1:WORD_SIZE*05] = cpu_data_reg; end 
                    4'b0110: begin set_data[cpu_addr_reg[11:6]][WORD_SIZE*07-1:WORD_SIZE*06] = cpu_data_reg; end 
                    4'b0111: begin set_data[cpu_addr_reg[11:6]][WORD_SIZE*08-1:WORD_SIZE*07] = cpu_data_reg; end 
                    4'b1000: begin set_data[cpu_addr_reg[11:6]][WORD_SIZE*09-1:WORD_SIZE*08] = cpu_data_reg; end 
                    4'b1001: begin set_data[cpu_addr_reg[11:6]][WORD_SIZE*10-1:WORD_SIZE*09] = cpu_data_reg; end 
                    4'b1010: begin set_data[cpu_addr_reg[11:6]][WORD_SIZE*11-1:WORD_SIZE*10] = cpu_data_reg; end 
                    4'b1011: begin set_data[cpu_addr_reg[11:6]][WORD_SIZE*12-1:WORD_SIZE*11] = cpu_data_reg; end 
                    4'b1100: begin set_data[cpu_addr_reg[11:6]][WORD_SIZE*13-1:WORD_SIZE*12] = cpu_data_reg; end 
                    4'b1101: begin set_data[cpu_addr_reg[11:6]][WORD_SIZE*14-1:WORD_SIZE*13] = cpu_data_reg; end 
                    4'b1110: begin set_data[cpu_addr_reg[11:6]][WORD_SIZE*15-1:WORD_SIZE*14] = cpu_data_reg; end 
                    4'b1111: begin set_data[cpu_addr_reg[11:6]][WORD_SIZE*16-1:WORD_SIZE*15] = cpu_data_reg; end 
                    default: begin set_data[cpu_addr_reg[11:6]][WORD_SIZE*01-1:WORD_SIZE*00] = cpu_data_reg; end 
                endcase
                set_use[cpu_addr_reg[11:6]][0] <= 1'b1;
                set_use[cpu_addr_reg[11:6]][1] <= 1'b0;
                set_dir[cpu_addr_reg[11:6]][0] <= 1'b1;
            end
            else if(set_tag[cpu_addr_reg[11:6]][39:20]==cpu_addr_reg[31:12]) begin
                case (cpu_addr_reg[5:2])
                    4'b0000: begin set_data[cpu_addr_reg[11:6]][WORD_SIZE*01-1+512:WORD_SIZE*00+512] = cpu_data_reg; end 
                    4'b0001: begin set_data[cpu_addr_reg[11:6]][WORD_SIZE*02-1+512:WORD_SIZE*01+512] = cpu_data_reg; end 
                    4'b0010: begin set_data[cpu_addr_reg[11:6]][WORD_SIZE*03-1+512:WORD_SIZE*02+512] = cpu_data_reg; end 
                    4'b0011: begin set_data[cpu_addr_reg[11:6]][WORD_SIZE*04-1+512:WORD_SIZE*03+512] = cpu_data_reg; end 
                    4'b0100: begin set_data[cpu_addr_reg[11:6]][WORD_SIZE*05-1+512:WORD_SIZE*04+512] = cpu_data_reg; end 
                    4'b0101: begin set_data[cpu_addr_reg[11:6]][WORD_SIZE*06-1+512:WORD_SIZE*05+512] = cpu_data_reg; end 
                    4'b0110: begin set_data[cpu_addr_reg[11:6]][WORD_SIZE*07-1+512:WORD_SIZE*06+512] = cpu_data_reg; end 
                    4'b0111: begin set_data[cpu_addr_reg[11:6]][WORD_SIZE*08-1+512:WORD_SIZE*07+512] = cpu_data_reg; end 
                    4'b1000: begin set_data[cpu_addr_reg[11:6]][WORD_SIZE*09-1+512:WORD_SIZE*08+512] = cpu_data_reg; end 
                    4'b1001: begin set_data[cpu_addr_reg[11:6]][WORD_SIZE*10-1+512:WORD_SIZE*09+512] = cpu_data_reg; end 
                    4'b1010: begin set_data[cpu_addr_reg[11:6]][WORD_SIZE*11-1+512:WORD_SIZE*10+512] = cpu_data_reg; end 
                    4'b1011: begin set_data[cpu_addr_reg[11:6]][WORD_SIZE*12-1+512:WORD_SIZE*11+512] = cpu_data_reg; end 
                    4'b1100: begin set_data[cpu_addr_reg[11:6]][WORD_SIZE*13-1+512:WORD_SIZE*12+512] = cpu_data_reg; end 
                    4'b1101: begin set_data[cpu_addr_reg[11:6]][WORD_SIZE*14-1+512:WORD_SIZE*13+512] = cpu_data_reg; end 
                    4'b1110: begin set_data[cpu_addr_reg[11:6]][WORD_SIZE*15-1+512:WORD_SIZE*14+512] = cpu_data_reg; end 
                    4'b1111: begin set_data[cpu_addr_reg[11:6]][WORD_SIZE*16-1+512:WORD_SIZE*15+512] = cpu_data_reg; end 
                    default: begin set_data[cpu_addr_reg[11:6]][WORD_SIZE*01-1+512:WORD_SIZE*00+512] = cpu_data_reg; end 
                endcase
                set_use[cpu_addr_reg[11:6]][0] <= 1'b0;
                set_use[cpu_addr_reg[11:6]][1] <= 1'b1;
                set_dir[cpu_addr_reg[11:6]][1] <= 1'b1;
            end
        end
    end
end

endmodule

//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

module main_mem (
    input wire clk, rst,
    input wire read_enable,
    input wire [31:0] addr,
    input wire [31:0] word_to_mem_direct_store,
    input wire [31:0] addr_to_mem_direct_store,
    input wire mem_write_en_direct_store,
    input wire replace_enable,
    input wire [31:0] word_to_mem_replace,
    input wire [31:0] addr_to_mem_replace,

    
    output reg [31:0] data
);

reg [31:0] mem [2**15:0];

always @(*) begin
    if(read_enable) begin
        data = mem[addr];
    end
    else begin
        data = 0;
    end
end


always @(posedge clk or negedge rst) begin
    if(mem_write_en_direct_store) begin
        mem[addr_to_mem_direct_store] = word_to_mem_direct_store;
    end
    if(replace_enable) begin
        mem[addr_to_mem_replace] = word_to_mem_replace;
    end
end
endmodule


module new_cache_tb;

reg clk, rst;
reg [31:0] cpu_addr;
reg [31:0] cpu_data;
reg load, store;
wire [31:0] mem_data;

wire mem_read;
wire [31:0] mem_addr;
wire [31:0] word_to_cpu;
wire cache_stall;
wire [31:0] word_to_mem_direct_store;
wire [31:0] addr_to_mem_direct_store;
wire mem_write_en_direct_store;
wire replace_enable;
wire [31:0] word_to_mem_replace;
wire [31:0] addr_to_mem_replace;

localparam period = 10;
always #(period/2) clk = ~clk;

NEW_CACHE DUT(clk, rst, cpu_addr, cpu_data, load, store, mem_data, mem_read, mem_addr, word_to_cpu,
              cache_stall, word_to_mem_direct_store, addr_to_mem_direct_store,
              mem_write_en_direct_store, replace_enable, word_to_mem_replace, addr_to_mem_replace);

main_mem MEMO(clk, rst, mem_read, mem_addr, word_to_mem_direct_store, addr_to_mem_direct_store, 
              mem_write_en_direct_store, replace_enable, word_to_mem_replace, addr_to_mem_replace, mem_data);

initial begin
    $readmemh("tb_mem.txt", MEMO.mem);
    clk=1'b0;
    load=1'b0;
    store=1'b0;
    cpu_addr=0;
    cpu_data=0;
    rst=1'b1;
    #(period);
    rst=1'b0;
    #(period);
    rst=1'b1;
    #(10*period);

    load = 1'b1;
    cpu_addr = 32'h0000_1050;
    #(period);
    load=1'b0;
    cpu_addr=0;

    #(30*period);
    load = 1'b1;
    cpu_addr = 32'h0000_1050;
    #(period);
    load=1'b0;
    cpu_addr=0;

    #(30*period);
    store=1'b1;
    cpu_addr=32'h0000_1050;
    cpu_data=32'hFFFF_FFFF;
    #(period);
    store=1'b0;
    cpu_addr=0;
    cpu_data=0;

    #(100*period);
    store=1'b1;
    cpu_addr=32'h0000_0050;
    cpu_data=32'hFFFF_FFFF;
    #(period);
    store=1'b0;
    cpu_addr=0;
    cpu_data=0;

    #(100*period);
    load = 1'b1;
    cpu_addr = 32'h0000_1040;
    #(period);
    load=1'b0;
    cpu_addr=0;
    #(100*period);
    $stop;
end

endmodule