`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10.06.2026 11:20:22
// Design Name: 
// Module Name: tb_Single_master_multi_slave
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
////////////////////////////////////////////////////////////////////////////////

module tb_Single_master_multi_slave;

reg clk;
reg reset;
reg [1:0] slave_select;

wire i2c_sda;
wire i2c_scl;
//module instantion
i2c_single_master_multi_slave1 dut (       
    .clk(clk),
    .reset(reset),
    .slave_select(slave_select),
    .i2c_sda(i2c_sda),
    .i2c_scl(i2c_scl)     
);
always #5 clk = ~clk;        //generation of clock
initial
begin
    clk = 0;
    reset = 1;
    slave_select = 2'b00;  //default slave  7'h50
    #20;
    reset = 0;
    slave_select = 2'b00; //select 7'h50
    #300;
    slave_select = 2'b01; //select 7'h51
    #300;
    slave_select = 2'b10; //select 7'h52
    #300;
    slave_select = 2'b11; // select 7'h53
    #300;
    $finish;      //end of simulation 
end

initial
begin
    $monitor("Time=%0t Reset=%b Slave=%b SDA=%b SCL=%b State=%d",  $time, reset, slave_select,
    i2c_sda,i2c_scl,dut.state);
end
endmodule
