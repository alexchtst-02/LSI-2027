`timescale 1ns / 1ps

module control(

    input wire clk,
    input wire rstn
);
    
    localparam integer INSTRUCTION_WIDTH = 32;
    localparam integer INSTRUCTION_ADDR_WIDTH = 6;
    
    wire fetch_enable;
    wire fetch_valid_pc;
    wire [INSTRUCTION_ADDR_WIDTH-1:0] fetch_pc;
    fetch #(
        .INSTRUCTION_ADDR_WIDTH(INSTRUCTION_ADDR_WIDTH)
    ) uut_fetch (
        .clk(clk),
        .rstn(rstn),
        
        .enable(fetch_enable),
        
        .valid_pc(fetch_valid_pc),
        .pc(fetch_pc)
    );
    
    
    wire rom_enable = fetch_valid_pc;
    wire [INSTRUCTION_ADDR_WIDTH-1:0] rom_inst_addr = fetch_pc;
    
    wire rom_raspi_valid_instruction;
    wire [INSTRUCTION_WIDTH-1:0] rom_raspi_instruction;
    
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
        
        .raspi_valid_instruction(rom_raspi_valid_instruction),
        .raspi_instruction(rom_raspi_instruction),
        
        .valid_instruction(rom_valid_instruction),
        .instruction(rom_instruction)
    );
    
    upcode uut_upcode (
        .clk(clk),
        .rstn(rstn)
    );
    
    instruction_controller uut_instruction_ctrl (
        .clk(clk),
        .rstn(rstn)
    );
    
    descriptor uut_desc (
        .clk(clk),
        .rstn(rstn)
    );

endmodule
