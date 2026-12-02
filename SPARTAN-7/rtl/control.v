`timescale 1ns / 1ps

module control(
    input wire clk,
    input wire rstn,
    
    output wire [7:0] rx,
    output reg valid_rx
);
    localparam integer BURST_NUM = 4;
    localparam integer INSTRUCTION_ADDR_WIDTH = 6;
    localparam integer INSTRUCTION_WIDTH = 32;
    
    wire burst_valid_instruction;
    wire [INSTRUCTION_ADDR_WIDTH-1:0] burst_instruction;
    
    spi_burst #( .BURST_NUM(BURST_NUM) ) uut_inst_burst (
        .clk(clk),
        .rstn(rstn),
        
        .rx_valid(valid_rx),
        .rx_data(rx),
        
        .valid_instruction(burst_valid_instruction),
        .burst_instruction(burst_instruction)
    );
    
    wire filler_valid_inst;
    wire [INSTRUCTION_WIDTH-1:0] filler_inst;
    wire [1:0] filler_state;
    wire p_start_rerill;
    intsruction_filler #(
        .INSTRUCTION_ADDR_WIDTH(INSTRUCTION_ADDR_WIDTH),
        .BURST_NUM(BURST_NUM)
    ) uut_host_ints (
        .clk(clk),
        .rstn(rstn),
        
        .p_start(p_start_rerill),
        .burst_valid_instruction(burst_valid_instruction),
        .burst_instruction(burst_instruction),
        
        .valid_inst(filler_valid_inst),
        .inst(filler_inst),
        .state(filler_state)
    );
    
    
    wire fetch_enable;
    wire fetch_valid_pc;
    wire [INSTRUCTION_ADDR_WIDTH-1:0] fetch_pc;
    fetch #(
        .INSTRUCTION_ADDR_WIDTH(INSTRUCTION_ADDR_WIDTH)
    ) uut_fetch (
        .clk(clk),
        .rstn(rstn),
        
        .clear(p_start_rerill),
        
        .enable(fetch_enable),
        
        .valid_pc(fetch_valid_pc),
        .pc(fetch_pc)
    );
    
    
    wire rom_enable = fetch_valid_pc;
    wire [INSTRUCTION_ADDR_WIDTH-1:0] rom_inst_addr = fetch_pc;
    
    wire rom_valid_instruction;
    wire [INSTRUCTION_WIDTH-1:0] rom_instruction;
    
    program_rom #(
        .INSTRUCTION_WIDTH(INSTRUCTION_WIDTH),
        .INSTRUCTION_ADDR_WIDTH(INSTRUCTION_ADDR_WIDTH)
    ) uut_rom (
        .clk(clk),
        .rstn(rstn),
        
        .enable(rom_enable),
        .inst_addr(rom_inst_addr),
        
        .host_valid_instruction(filler_valid_inst),
        .host_instruction(burst_instruction),
        
        .valid_instruction(rom_valid_instruction),
        .instruction(rom_instruction)
    );
    
    wire valid_refill;
    upcode uut_upcode (
        .valid_instruction(rom_valid_instruction),
        .instruction(rom_instruction),
        
        .valid_refill(valid_refill)
    );
    
    instruction_controller uut_instruction_ctrl (
        .clk(clk),
        .rstn(rstn),
        
        .valid_refill(valid_refill),
        .fetch_enable(fetch_enable),
        
        .filler_state(filler_state),
        
        .p_refill(p_start_rerill)
    );
    
    descriptor uut_desc (
        .clk(clk),
        .rstn(rstn)
    );

endmodule

