`timescale 1ns / 1ps

module reciprocal #(
    parameter integer INPUT_DATA_WIDTH = 48,
    parameter integer OUTPUT_DATA_WIDTH = 16,
    parameter integer DEPTH_WIDTH = 8
)(
    input wire clk,
    input wire rstn,
    
    input wire valid_ipt,
    input wire signed [INPUT_DATA_WIDTH-1:0] ipt_value,
    
    output reg valid_act,
    output reg signed [OUTPUT_DATA_WIDTH-1:0] value_act 
);

    localparam integer MEM_DEPTH = 1 << DEPTH_WIDTH;
    (* ram_style = "block" *) reg [OUTPUT_DATA_WIDTH-1:0] reciprocal_mem [0:MEM_DEPTH-1];

endmodule
