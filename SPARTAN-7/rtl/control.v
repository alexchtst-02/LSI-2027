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
    wire [INSTRUCTION_WIDTH-1:0] burst_instruction;
    
    spi_burst #( .BURST_NUM(BURST_NUM) ) uut_inst_burst (
        .clk(clk),
        .rstn(rstn),
        
        .rx_valid(valid_rx),
        .rx_data(rx),
        
        .valid(burst_valid_instruction),
        .burst(burst_instruction)
    );
    
    wire filler_valid_inst;
    wire [INSTRUCTION_WIDTH-1:0] filler_inst;
    wire [INSTRUCTION_ADDR_WIDTH-1:0] addr_instr;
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
        .addr_instr(addr_instr),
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
        
        .filler_valid_inst(filler_valid_inst),
        .filler_addr_instr(addr_instr),
        .filler_inst(filler_inst),
        
        .fetch_valid_pc(rom_enable),
        .fetch_pc(rom_inst_addr),
        
        .valid_instruction(rom_valid_instruction),
        .instruction(rom_instruction)
    );
    
    wire img_valid_instruction;
    wire [INSTRUCTION_WIDTH-1:0] img_instruction;
    
    instruction_mask_guard #(
        .INSTRUCTION_WIDTH(INSTRUCTION_WIDTH),
        .INSTRUCTION_ADDR_WIDTH(INSTRUCTION_ADDR_WIDTH)
    ) uut_img (
        .clk(clk),
        .rstn(rstn),
        
        // nanti aja ini kalo udah ada jump wkwk
        .clear(1'b0),
        
        .i_valid(rom_valid_instruction),
        .i_inst(rom_instruction),
        
        .o_valid(img_valid_instruction),
        .o_inst(img_instruction)
    );
    
    wire valid_stop, valid_nop, valid_conf, valid_exec, valid_jump, ilegal_upcode, valid_refill;
    wire [INSTRUCTION_WIDTH-4-1:0] body_inst;
    upcode uut_upcode (
        .valid_instruction(img_valid_instruction),
        .instruction(img_instruction),
        
        .valid_stop(valid_stop),
        .valid_nop(valid_nop),
        .valid_conf(valid_conf),
        .valid_exec(valid_exec),
        .valid_wait(valid_wait),
        .valid_jump(valid_jump),
        .valid_refill(valid_refill),
        .ilegal_upcode(ilegal_upcode),
        
        .body_inst(body_inst)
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

