`timescale 1ns / 1ps

module program_rom #(
    parameter INSTRUCTION_WIDTH = 32,
    parameter INSTRUCTION_ADDR_WIDTH = 6
)(
    input wire clk,
    input wire rstn,
    
    input wire p_flip,
    
    input wire filler_valid_inst,
    input wire [(1 << INSTRUCTION_ADDR_WIDTH)-1:0] filler_addr_instr,
    input wire [INSTRUCTION_WIDTH-1:0] filler_inst,
    
    input wire fetch_valid_pc,
    input wire [INSTRUCTION_ADDR_WIDTH-1:0] fetch_pc,
    
    output wire valid_instruction,
    output wire [INSTRUCTION_WIDTH-1:0] instruction
);
    
    reg rom_s;
    
    localparam FILL_A_FETCH_B = 1'b0;
    localparam FILL_B_FETCH_A = 1'b1;
    
    always @(*) begin
        if (!rstn) begin
            rom_s <= FILL_A_FETCH_B;
        end
        else begin
            if (p_flip) begin
                rom_s <= ~rom_s;
            end
        end
    end
    
    
    wire wr_enable_rom_a = rom_s == FILL_A_FETCH_B ? filler_valid_inst : 1'b0;
    wire rd_enable_rom_a = rom_s == FILL_B_FETCH_A ? fetch_valid_pc : 1'b0;
    wire valid_inst_rom_a;
    wire [INSTRUCTION_WIDTH-1:0] inst_rom_a;
    rom_reg #(
        .INSTRUCTION_WIDTH(INSTRUCTION_WIDTH),
        .INSTRUCTION_ADDR_WIDTH(INSTRUCTION_ADDR_WIDTH)
    ) uut_rom_a (
        .clk(clk),
        .rstn(rstn),
        
        .wr_enable(wr_enable_rom_a),
        .wr_addr(filler_addr_instr),
        .wr_data(filler_inst),
        
        .rd_enable(rd_enable_rom_a),
        .rd_addr(fetch_pc),
        
        .valid_inst(valid_inst_rom_a),
        .inst(inst_rom_a)
    );
    
    wire wr_enable_rom_b = rom_s == FILL_B_FETCH_A ? filler_valid_inst : 1'b0;
    wire rd_enable_rom_b = rom_s == FILL_A_FETCH_B ? fetch_valid_pc : 1'b0;
    wire valid_inst_rom_b;
    wire [INSTRUCTION_WIDTH-1:0] inst_rom_b;
    rom_reg #(
        .INSTRUCTION_WIDTH(INSTRUCTION_WIDTH),
        .INSTRUCTION_ADDR_WIDTH(INSTRUCTION_ADDR_WIDTH)
    ) uut_rom_b (
        .clk(clk),
        .rstn(rstn),
        
        .wr_enable(wr_enable_rom_b),
        .wr_addr(filler_addr_instr),
        .wr_data(filler_inst),
        
        .rd_enable(rd_enable_rom_b),
        .rd_addr(fetch_pc),
        
        .valid_inst(valid_inst_rom_b),
        .inst(inst_rom_b)
    );
    
    assign valid_instruction = rom_s == FILL_B_FETCH_A ? valid_inst_rom_a : valid_inst_rom_b;
    assign instruction = rom_s == FILL_B_FETCH_A ? inst_rom_a : inst_rom_b;

endmodule
