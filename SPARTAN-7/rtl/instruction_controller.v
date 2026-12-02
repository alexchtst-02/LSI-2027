`timescale 1ns / 1ps

module instruction_controller #(
    parameter INSTRUCTION_ADDR_WIDTH = 8
)(
    input wire clk,
    input wire rstn,
    
    input wire valid_refill,
    input wire [1:0] filler_state,
    
    output wire p_refill,
    output wire fetch_enable
);

    edge_pulse_gen uut (
        .clk(clk),
        .rstn(rstn),
        
        .trig(valid_refill),
        .p_out(p_refill)
    );
    
    // filler state
    localparam [1:0] IDLE_STATE = 2'b00;
    localparam [1:0] FILLING_STATE = 2'b01;
    localparam [1:0] DONE_STATE = 2'b10;
    // filler state
    
    assign fetch_enable = (filler_state != FILLING_STATE);

endmodule
