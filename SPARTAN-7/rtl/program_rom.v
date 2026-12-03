`timescale 1ns / 1ps

module program_rom #(
    parameter INSTRUCTION_WIDTH = 32,
    parameter INSTRUCTION_ADDR_WIDTH = 6
)(
    input wire clk,
    input wire rstn,
    
    input wire filler_valid_inst,
    input wire [INSTRUCTION_ADDR_WIDTH-1:0] filler_addr_instr,
    input wire [INSTRUCTION_WIDTH-1:0] filler_inst,
    
    input wire fetch_valid_pc,
    input wire [INSTRUCTION_ADDR_WIDTH-1:0] fetch_pc,
    
    output reg valid_instruction,
    output reg [INSTRUCTION_WIDTH-1:0] instruction
);

    localparam integer MEM_DEPTH = 1 << INSTRUCTION_ADDR_WIDTH;
    (* ram_style = "distributed" *) reg [INSTRUCTION_WIDTH-1:0] rom [0:MEM_DEPTH-1];
    
    localparam [INSTRUCTION_WIDTH-1:0] REF_CMD = {INSTRUCTION_WIDTH{1'b1}};
    localparam [INSTRUCTION_WIDTH-1:0] NOP_CMD = {INSTRUCTION_WIDTH{1'b0}};
    
    wire [1:0] state_cond = {filler_valid_inst, fetch_valid_pc};

    localparam [1:0] IDLE_STATE = 2'b00;
    localparam [1:0] FETCH_STATE = 2'b01;
    localparam [1:0] FILL_STATE = 2'b10;
    localparam [1:0] ILLEGAL_STATE = 2'b11;

    reg lock;

    always @(posedge clk) begin
        if (!rstn) begin
            valid_instruction <= 1'b0;
            instruction <= NOP_CMD;
            rom[0] <= REF_CMD;
            lock <= 1'b0;
        end
        else if (lock) begin
            valid_instruction <= 1'b0;
            instruction <= NOP_CMD;
        end
        else begin
            valid_instruction <= 1'b0;
            instruction <= NOP_CMD;

            case (state_cond)
                IDLE_STATE: begin
                    // do nothing
                end
                FETCH_STATE: begin
                    valid_instruction <= 1'b1;
                    instruction <= rom[fetch_pc];
                end
                FILL_STATE: begin
                    rom[filler_addr_instr] <= filler_inst;
                end
                ILLEGAL_STATE: begin
                    lock <= 1'b1;
                end
            endcase
        end
    end

endmodule
