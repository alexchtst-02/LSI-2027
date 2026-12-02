`timescale 1ns / 1ps

module sequencer_runner #(
    parameter integer WORD_WIDTH = 64
)(
    input wire clk,
    input wire rstn,
    
    input wire p_exec,
    
    input wire valid_bus_cmd,
    input wire [WORD_WIDTH-1:0] bus_cmd,
    
    output reg [1:0] state
);

    localparam [1:0] IDLE_STATE = 2'b00;
    localparam [1:0] PROCES_STATE = 2'b01;
    localparam [1:0] DONE_STATE = 2'b10;

endmodule
