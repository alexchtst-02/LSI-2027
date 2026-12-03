`timescale 1ns / 1ps

module fetch #(
    parameter INSTRUCTION_ADDR_WIDTH = 8
)(
    input wire clk,
    input wire rstn,
    
    input wire clear,
    
    input wire enable,
    
    output reg valid_pc,
    output reg [INSTRUCTION_ADDR_WIDTH-1:0] pc
);
    reg [INSTRUCTION_ADDR_WIDTH-1:0] pc_reg;
    
    always @(posedge clk) begin
        if (!rstn || clear) begin
            valid_pc <= 1'b0;
            pc <= {INSTRUCTION_ADDR_WIDTH{1'b0}};
            pc_reg <= {INSTRUCTION_ADDR_WIDTH{1'b0}};
        end
        else begin
            valid_pc <= 1'b0;
            if (enable) begin
                valid_pc <= 1'b1;
                pc <= pc_reg;
                pc_reg <= pc_reg + 1'b1;
            end
        end
    end

endmodule
