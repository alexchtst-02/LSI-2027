`timescale 1ns / 1ps

// if detect as refill then [2] instructions after that is invalid.

module instruction_mask_guard #(
    parameter INSTRUCTION_WIDTH = 32,
    parameter INSTRUCTION_ADDR_WIDTH = 6
)(
    input wire clk,
    input wire rstn,
    
    input wire clear,
    
    input wire i_valid,
    input wire [INSTRUCTION_WIDTH-1:0] i_inst,
    
    output wire o_valid,
    output wire [INSTRUCTION_WIDTH-1:0] o_inst
);

    // note i already check the data hazard latency is 3 cycle
    // make it hardcoded BUFF_SIZE = data hazard latency
    
    localparam integer BUFF_SIZE = 3;
    localparam integer BUFF_WIDTH = $clog2(BUFF_SIZE + 1) > 1 ? $clog2(BUFF_SIZE + 1) : 1;
    
    localparam [INSTRUCTION_WIDTH-1:0] REF_CMD = {INSTRUCTION_WIDTH{1'b1}};
    localparam [INSTRUCTION_WIDTH-1:0] NOP_CMD = {INSTRUCTION_WIDTH{1'b0}};
    
    localparam [1:0] STATE_NOT_JUMP = 2'b00;
    localparam [1:0] STATE_JUMP_DETECT = 2'b01;
    
    reg [1:0] state;
    
    reg [BUFF_WIDTH-1:0] buff_cnt;
    
    assign o_valid = state == STATE_NOT_JUMP ? i_valid : 1'b0;
    assign o_inst = state == STATE_NOT_JUMP ? i_inst : NOP_CMD;

    always @(posedge clk) begin
        if (!rstn || clear) begin
            buff_cnt <= {BUFF_WIDTH{1'b0}};
            state <= STATE_NOT_JUMP;
        end
        else begin
            case (state)
                STATE_NOT_JUMP: begin
                    if ( (i_inst == REF_CMD) && (i_valid == 1'b1) ) begin
                        state <= STATE_JUMP_DETECT;
                        buff_cnt <= {BUFF_WIDTH{1'b0}};
                    end
                end
                STATE_JUMP_DETECT: begin
                    if (buff_cnt < BUFF_SIZE) begin
                        buff_cnt <= buff_cnt + 1'b1;
                    end
                    else begin
                        state <= STATE_NOT_JUMP;
                    end
                end
                default: ;
            endcase
        end
    end

endmodule
