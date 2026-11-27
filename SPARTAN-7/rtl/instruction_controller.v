`timescale 1ns / 1ps

module instruction_controller #(
    parameter INSTRUCTION_ADDR_WIDTH = 8
)(
    input wire clk,
    input wire rstn,
    
    output reg fetch_enable,
    output reg raspi_valid_instruction,
    output reg [INSTRUCTION_ADDR_WIDTH-1:0] rom_raspi_instruction
);
endmodule
