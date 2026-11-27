`timescale 1ns / 1ps

module program_rom #(
    parameter INSTRUCTION_WIDTH = 36,
    parameter INSTRUCTION_ADDR_WIDTH = 8
)(
    input wire clk,
    input wire rstn,
    
    input wire enable,
    input wire [INSTRUCTION_ADDR_WIDTH-1:0] inst_addr,
    
    // fill up instruction
    input wire raspi_valid_instruction,
    input wire [INSTRUCTION_WIDTH-1:0] raspi_instruction,
    
    output reg valid_instruction,
    output reg [INSTRUCTION_WIDTH-1:0] instruction
);

    localparam [INSTRUCTION_WIDTH-1:0] STOP_INST = {INSTRUCTION_WIDTH{1'b0}};
    
    localparam integer MEM_DEPTH = 1 << INSTRUCTION_ADDR_WIDTH;
    (* ram_style = "block" *) reg [INSTRUCTION_WIDTH-1:0] rom [0:MEM_DEPTH-1];
    
    always @(posedge clk) begin
        if (!rstn) begin
            valid_instruction <= 1'b0;
            instruction <= STOP_INST;
        end
        else begin
            valid_instruction <= 1'b0;
            if (enable) begin
                valid_instruction <= 1'b1;
                instruction <= rom[inst_addr];
            end
        end
    end

endmodule
