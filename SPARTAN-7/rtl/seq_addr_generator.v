`timescale 1ns / 1ps

module seq_addr_generator #(
    parameter integer DEPTH_WIDTH = 10
)(
    input wire clk,
    input wire rstn,
    
    input wire p_start,
    
    input wire [DEPTH_WIDTH-1:0] start_addr,
    input wire [DEPTH_WIDTH-1:0] end_addr,
    
    output wire valid,
    output wire [DEPTH_WIDTH-1:0] addr_out,
    
    output reg [1:0] state
);

    reg [DEPTH_WIDTH-1:0] start_addr_reg, end_addr_reg;
    
    localparam [1:0] IDLE_STATE = 2'b00;
    localparam [1:0] RUNNING_STATE = 2'b01;
    localparam [1:0] END_STATE = 2'b10;
    
    assign valid = (state == RUNNING_STATE);
    assign addr_out = start_addr_reg;
    
    always @(posedge clk) begin
        if (!rstn) begin
            state <= IDLE_STATE;
            start_addr_reg <= {DEPTH_WIDTH{1'b0}};
            end_addr_reg <= {DEPTH_WIDTH{1'b0}};
        end
        else begin
            case (state)
                IDLE_STATE: begin
                    if (p_start) begin
                        state <= RUNNING_STATE;
                        start_addr_reg <= start_addr;
                        end_addr_reg <= end_addr;
                    end
                end
                RUNNING_STATE: begin
                    if (start_addr_reg < end_addr_reg) begin
                        start_addr_reg <= start_addr_reg + 1'b1;
                    end
                    else begin
                        state <= END_STATE;
                    end
                end
                END_STATE: begin
                    state <= IDLE_STATE;
                    start_addr_reg <= {DEPTH_WIDTH{1'b0}};
                    end_addr_reg <= {DEPTH_WIDTH{1'b0}};
                end
                default: state <= IDLE_STATE;
            endcase
        end
    end

endmodule
