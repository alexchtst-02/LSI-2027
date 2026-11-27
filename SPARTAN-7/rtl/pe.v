`timescale 1ns / 1ps

(* use_dsp = "yes" *)

module pe #(
    // Q8.10 
    // Range [-256, 255]
    // Resolution 0,0009765625 (2^-10)
    
    parameter integer DATA_WIDTH = 18,
    parameter integer PARAM_WIDTH = 18,
    parameter integer ACC_WIDTH = 48
)(

    input wire clk,
    input wire rstn,
    
    input wire north_valid,
    input wire east_valid,
    input wire [DATA_WIDTH-1:0] north_data,
    input wire [DATA_WIDTH-1:0] east_data,
    
    input wire [PARAM_WIDTH-1:0] param_in,
    output wire [PARAM_WIDTH-1:0] param_out,
    
    output wire south_valid,
    output wire west_valid,
    output wire [DATA_WIDTH-1:0] south_data,
    output wire [DATA_WIDTH-1:0] west_data,
    
    output reg valid,
    output reg [ACC_WIDTH-1:0] result
);

    localparam integer PROD_WIDTH = DATA_WIDTH + PARAM_WIDTH;

endmodule
