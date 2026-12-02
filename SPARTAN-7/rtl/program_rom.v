`timescale 1ns / 1ps

module program_rom #(
    parameter INSTRUCTION_WIDTH = 32,
    parameter INSTRUCTION_ADDR_WIDTH = 6
)(
    input wire clk,
    input wire rstn,
    
    input wire enable,
    input wire [INSTRUCTION_ADDR_WIDTH-1:0] inst_addr,
    
    // fill up instruction
    input wire host_valid_instruction,
    input wire [INSTRUCTION_WIDTH-1:0] host_instruction,
    
    output reg valid_instruction,
    output reg [INSTRUCTION_WIDTH-1:0] instruction
);

    localparam [INSTRUCTION_WIDTH-1:0] REF_CMD = {INSTRUCTION_WIDTH{1'b1}};
    
    localparam integer MEM_DEPTH = 1 << INSTRUCTION_ADDR_WIDTH;
    (* ram_style = "distributed" *) reg [INSTRUCTION_WIDTH-1:0] rom [0:MEM_DEPTH-1];
    reg [INSTRUCTION_ADDR_WIDTH-1:0] fill_cnt;
    
    always @(posedge clk) begin
        if (!rstn) begin
            valid_instruction <= 1'b0;
            instruction <= REF_CMD;
        end
        else begin
            valid_instruction <= 1'b0;
            if (enable) begin
                valid_instruction <= 1'b1;
                instruction <= rom[inst_addr];
            end
        end
    end
    
    always @(posedge clk) begin
        if (!rstn) begin
            fill_cnt <= {INSTRUCTION_ADDR_WIDTH{1'b0}};
        end
        else begin
            if (host_valid_instruction) begin
                fill_cnt <= fill_cnt + 1'b1;
                rom[inst_addr] <= host_instruction;
            end
        end
    end

endmodule
