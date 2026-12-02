`timescale 1ns / 1ps

module register_config #(
    parameter integer WORD_WIDTH = 64
)(
    input wire clk,
    input wire rstn,
    
    input wire input_mover,
    input wire output_mover,
    input wire config_sistolik_array,
    input wire pool,
    input wire global_pool,
    input wire psum_accumulator,
    
    output reg valid_bus_cmd,
    output reg [WORD_WIDTH-1:0] bus_cmd
);

endmodule
