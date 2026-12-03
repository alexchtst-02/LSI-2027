`timescale 1ns / 1ps

module rom_reg #(
    parameter INSTRUCTION_WIDTH = 32,
    parameter INSTRUCTION_ADDR_WIDTH = 6
)(
    input wire clk,
    input wire rstn,
    
    // intsruction_filler ports
    input wire wr_enable,
    input wire [(1 << INSTRUCTION_ADDR_WIDTH)-1:0] wr_addr,
    input wire [INSTRUCTION_ADDR_WIDTH-1:0] wr_data,
    
    // fetch ports
    input wire rd_enable,
    input wire [(1 << INSTRUCTION_ADDR_WIDTH)-1:0] rd_addr,
    
    output reg valid_inst,
    output reg [INSTRUCTION_WIDTH-1:0] inst
);

    localparam integer MEM_DEPTH = 1 << INSTRUCTION_ADDR_WIDTH;
    (* ram_style = "distributed" *) reg [INSTRUCTION_WIDTH-1:0] rom [0:MEM_DEPTH-1];
    
    wire [1:0] state_cond = {wr_enable, rd_enable};
    
    localparam [1:0] IDLE_STATE = 2'b00;
    localparam [1:0] FETCH_STATE = 2'b01;
    localparam [1:0] FILL_STATE = 2'b10;
    localparam [1:0] ILEGAL_STATE = 2'b11;
    
    localparam [INSTRUCTION_WIDTH-1:0] REF_CMD = {INSTRUCTION_WIDTH{1'b1}};
    localparam [INSTRUCTION_WIDTH-1:0] NOP_CMD = {INSTRUCTION_WIDTH{1'b1}};
    
    always @(posedge clk) begin
        if (!rstn) begin
            valid_inst <= 1'b0;
            inst <= REF_CMD;
        end
        else begin
            valid_inst <= 1'b0;
            
            case (state_cond)
                IDLE_STATE: begin
                    // do nothing
                    valid_inst <= 1'b0;
                    inst <= NOP_CMD;
                end
                FETCH_STATE: begin
                    valid_inst <= 1'b1;
                    inst <= rom[rd_addr];
                end
                FILL_STATE: begin
                    rom[wr_addr] <= wr_data;
                    inst <= NOP_CMD;
                end
                ILEGAL_STATE: begin
                    // do nothing for error
                    // make it deadlock hehe
                end
            endcase
        end
    end

endmodule