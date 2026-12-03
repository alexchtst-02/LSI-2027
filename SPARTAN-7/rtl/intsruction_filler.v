`timescale 1ns / 1ps

module intsruction_filler #(
    parameter integer INSTRUCTION_ADDR_WIDTH = 6,
    parameter integer BURST_NUM = 4
)(
    input wire clk,
    input wire rstn,
    
    input wire p_start,
    
    input wire burst_valid_instruction,
    input wire [BURST_NUM*8-1:0] burst_instruction,
    
    output wire valid_inst,
    output wire [INSTRUCTION_ADDR_WIDTH-1:0] addr_instr,
    output wire [BURST_NUM*8-1:0] inst,
    
    output reg [1:0] state
);
    
    localparam integer INSTRUCTION_MEM_DEPTH = 1 << INSTRUCTION_ADDR_WIDTH;
    reg [INSTRUCTION_ADDR_WIDTH:0] instruction_counter;
    
    localparam [1:0] IDLE_STATE = 2'b00;
    localparam [1:0] FILLING_STATE = 2'b01;
    localparam [1:0] DONE_STATE = 2'b10;
    
    assign valid_inst = state == FILLING_STATE ? burst_valid_instruction : 1'b0;
    assign addr_instr = instruction_counter[INSTRUCTION_ADDR_WIDTH-1:0];
    assign inst = burst_instruction;
    
    always @(posedge clk) begin
        if (!rstn) begin
            state <= IDLE_STATE;
            instruction_counter <= {(INSTRUCTION_ADDR_WIDTH+1){1'b0}};
        end
        else begin
            case (state)
                IDLE_STATE: begin
                    if (p_start) begin
                        instruction_counter <= {(INSTRUCTION_ADDR_WIDTH+1){1'b0}};
                        state <= FILLING_STATE;
                    end
                end
                FILLING_STATE: begin
                    if (instruction_counter < INSTRUCTION_MEM_DEPTH) begin
                        if (burst_valid_instruction) begin
                            instruction_counter <= instruction_counter + 1'b1;
                        end
                    end
                    else begin
                        state <= DONE_STATE;
                    end
                end
                DONE_STATE: begin
                    state <= IDLE_STATE;
                end
                default: state <= IDLE_STATE;
            endcase
        end
    end

endmodule
