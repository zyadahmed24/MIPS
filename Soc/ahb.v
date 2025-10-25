module H_DECODER (
    input wire [15:0] HADDR,

    output reg [5:0] HSEL
);

always @(*) begin
    case (HADDR[15:10])
        6'b1010_00: begin HSEL = 6'b000001; end //GPIO
        6'b1010_01: begin HSEL = 6'b000010; end //UART
        6'b1010_10: begin HSEL = 6'b000100; end //SPI
        6'b1010_11: begin HSEL = 6'b001000; end //TIMER
        6'b1011_11: begin HSEL = 6'b010000; end //DEF
        default:    begin HSEL = 6'b010000; end //DEF
    endcase
end
    
endmodule

///////////////////////////////////////////////////
///////////////////////////////////////////////////
///////////////////////////////////////////////////

module H_MULTIPLEXOR  (
    input wire [5:0] HSEL,
    input wire [31:0] HDATA_MEM,
    input wire [31:0] HDATA_GPIO,
    input wire [31:0] HDATA_UART,
    input wire [31:0] HDATA_SPI ,
    input wire [31:0] HDATA_TIMER,
    input wire [31:0] HDATA_DEF,

    input wire HREADYOUT_MEM,
    input wire HREADYOUT_GPIO,
    input wire HREADYOUT_UART,
    input wire HREADYOUT_SPI ,
    input wire HREADYOUT_TIMER,
    input wire HREADYOUT_DEF,

    input wire HRESP_MEM,
    input wire HRESP_GPIO,
    input wire HRESP_UART,
    input wire HRESP_SPI ,
    input wire HRESP_TIMER,
    input wire HRESP_DEF,

    output reg [31:0] HRDATA,
    output reg HREADY,
    output reg HRESP

);


always @(*) begin
    case (HSEL)
        6'b000001: begin HRDATA=HDATA_GPIO ; HREADY=HREADYOUT_GPIO ; HRESP=HRESP_GPIO ; end 
        6'b000010: begin HRDATA=HDATA_UART ; HREADY=HREADYOUT_UART ; HRESP=HRESP_UART ; end 
        6'b000100: begin HRDATA=HDATA_SPI  ; HREADY=HREADYOUT_SPI  ; HRESP=HRESP_SPI  ; end 
        6'b001000: begin HRDATA=HDATA_TIMER; HREADY=HREADYOUT_TIMER; HRESP=HRESP_TIMER; end 
        6'b010000: begin HRDATA=HDATA_DEF  ; HREADY=HREADYOUT_DEF  ; HRESP=HRESP_DEF  ; end 
        6'b100000: begin HRDATA=HDATA_MEM  ; HREADY=HREADYOUT_MEM  ; HRESP=HRESP_MEM  ; end 
        default:   begin HRDATA=1'b0;        HREADY=1'b0;            HRESP=1'b0; end 
    endcase
end
    
endmodule

///////////////////////////////////////////////////
///////////////////////////////////////////////////
///////////////////////////////////////////////////

module H_CONTROLLER (
    input wire MASTER_LOAD_E,
    input wire MASTER_STORE_E,
    input wire MASTER_LOAD_M,
    input wire MASTER_STORE_M,

    input wire [31:0] MASTER_DATA,
    input wire [15:0] MASTER_ADDR,

    //Global signals
    input wire HCLK,
    input wire HRSTn,

    //Slave signals
    input wire        HREADY,
    input wire        HRESP,    

    //Address and control
    output reg [15:0] HADDR,
    output reg         HWRITE,
    output reg  [2:0]  HSIZE,
    output reg  [2:0]  HBURST,
    output reg  [1:0]  HTRANS,
    output reg  [31:0] HWDATA
);


localparam IDLE_PHASE = 2'b00;
localparam ADDR_PHASE = 2'b01;
localparam DATA_PHASE = 2'b10;

reg [1:0] current;
reg [1:0] next;

always @(posedge HCLK or negedge HRSTn) begin
    if(!HRSTn) begin
        current <= IDLE_PHASE;
    end
    else begin
        current <= next;
    end
end

always @(*) begin
    case (current)
        IDLE_PHASE: begin
            if(MASTER_LOAD_E==1'b0 && MASTER_STORE_E==1'b0) begin
                next = IDLE_PHASE;
            end
            else begin
                next = ADDR_PHASE;
            end
        end 
        ADDR_PHASE: begin
            next = DATA_PHASE;
        end
        DATA_PHASE: begin
            if(MASTER_LOAD_M==1'b0 && MASTER_STORE_M==1'b0) begin
                next = IDLE_PHASE;
            end
            else begin
                next = DATA_PHASE;
            end
        end
        default: begin next = IDLE_PHASE; end
    endcase
end

//Delay register
reg [31:0] Q_data;
reg Q_stor;
reg [15:0] Q_addr;
always @(posedge HCLK or negedge HRSTn) begin
    if(!HRSTn) begin
        Q_data <= 0;
        Q_addr <= 16'b0;
        Q_stor <= 1'b0;
    end
    else begin
        Q_data <= MASTER_DATA;
        Q_addr <= MASTER_ADDR;
        Q_stor <= MASTER_STORE_M;
    end
end

always @(*) begin
    case (current)
        IDLE_PHASE: begin
            HADDR = 0;
            HWRITE = 1'b0;
            HSIZE = 3'b000;
            HBURST = 3'b000;
            HTRANS = 2'b00;
            HWDATA = 0;
        end 
        ADDR_PHASE: begin
            HADDR = MASTER_ADDR;
            if(MASTER_STORE_M==1'b1) begin HWRITE=1'b1; end else begin HWRITE=1'b0; end
            HSIZE = 3'b010;
            HBURST = 3'b000;
            HTRANS = 2'b10;
            HWDATA = 0;
        end
        DATA_PHASE: begin
            HADDR = MASTER_ADDR;
            if(MASTER_STORE_M==1'b1) begin HWRITE=1'b1; end else begin HWRITE=1'b0; end
            HSIZE = 3'b010;
            HBURST = 3'b000;
            HTRANS = 2'b10;
            if(Q_stor==1'b1) begin HWDATA=Q_data; end else begin HWDATA=0; end
        end
        default: begin
            HADDR = 0;
            HWRITE = 1'b0;
            HSIZE = 3'b000;
            HBURST = 3'b000;
            HTRANS = 2'b00;
            HWDATA = 0;
        end
    endcase
end
    
endmodule