`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10.06.2026 11:14:51
// Design Name: 
// Module Name: Single_master_multi_slave1
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module i2c_single_master_multi_slave1(
 input  clk,
    input   reset,
    input   [1:0] slave_select,   //slave slection line
    output reg  i2c_sda,     //serial data line
    output  i2c_scl          //serial clock line
);
localparam state_idle       = 0;
localparam state_start      = 1;
localparam state_addr       = 2;
localparam state_rw         = 3;
localparam state_wack       = 4;
localparam state_data       = 5;
localparam state_wack2      = 6;
localparam state_stop_confg = 7;
localparam state_stop       = 8;

reg [3:0] state;
reg [6:0] addr;
reg [7:0] count;
reg [7:0] data;

reg i2c_scl_enable; //clock enable signal

assign i2c_scl = (i2c_scl_enable == 0) ? 1'b1 : clk;

always @(posedge clk)
begin
    if(reset)
        i2c_scl_enable <= 0;
    else if((state == state_idle) ||
            (state == state_stop) ||   
            (state == state_stop_confg))
        i2c_scl_enable <= 0;
    else
        i2c_scl_enable <= 1;
end

always @(*)
begin
    case(slave_select)   // 7-bit slave selection
        2'b00: addr = 7'h50; 
        2'b01: addr = 7'h51;  
        2'b10: addr = 7'h52;  
        2'b11: addr = 7'h53;  
        default: addr = 7'h50;  
    endcase 
end

always @(posedge clk)
begin
    if(reset)    //initial reset state
    begin      
        state   <= state_idle;   //initial state
        i2c_sda <= 1'b1;
        count   <= 0;
        data    <= 8'hAA; //8 bit data
    end
    else
    begin
        case(state)  //start of fsm states
        state_idle:   //idle state
        begin
            i2c_sda <= 0;
            state   <= state_start;
        end
        state_start:     //start condition
        begin
            i2c_sda <= 0;
            state   <= state_addr;
            count   <= 6;
        end
        state_addr:      //address  state
        begin
            i2c_sda <= addr[count];  //selcting 7bit address
            if(count == 0)
                state <= state_rw;   //read/write  rw=0=write  rw=1=read
            else
                count <= count - 1;
        end
        state_rw:     //read/write state
        begin
            i2c_sda <= 0; 
            state   <= state_wack;
        end
        state_wack:    //acknowledge  state
        begin
            i2c_sda <= 0; 
            state   <= state_data;
            count   <= 7;
        end
        state_data:          //data transfer starts
        begin
            i2c_sda <= data[count];  //8bit data transfer

            if(count == 0)
                state <= state_wack2;
            else
                count <= count - 1;
        end
        state_wack2:   //acknowledge  state
         begin
            i2c_sda <= 0; 
            state   <= state_stop_confg;
        end
        state_stop_confg:      //stop configuration condition
        begin
            i2c_sda <= 0;
            state   <= state_stop;
        end
        state_stop:   //stop condition
        begin
            i2c_sda <= 1;
            state   <= state_idle;
    end
    default:     
      state <= state_idle;   //default state =idle
     endcase    
    end
end

endmodule
