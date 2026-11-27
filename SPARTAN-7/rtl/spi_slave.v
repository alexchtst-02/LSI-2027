`timescale 1ns / 1ps

module spi_slave(
    input wire clk,
    input wire rstn,
    
    input wire sclk,
    input wire cs_n,
    input wire mosi,
    
    output wire miso,
    output wire [7:0] tx,
    output wire [7:0] rx,
    
    output reg valid_rx
);
endmodule
