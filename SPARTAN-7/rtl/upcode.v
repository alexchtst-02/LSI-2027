`timescale 1ns / 1ps

module upcode  #(
    parameter INSTRUCTION_WIDTH = 32
)(
    input wire valid_instruction,
    input wire [INSTRUCTION_WIDTH-1:0] instruction,
    
    output reg valid_refill
);

    // special new upcode so the controller :
    // 1. stop the program fetch
    // 2. and spi begin to refill the partial instructions
    // NOTE : we use vh letter [TODO]
    localparam [3:0] REFILL_FETCHER = {4{1'b1}};
    
    wire [3:0] upcode_header = instruction[31:28];
    
    
    // just to sure the refill works
    
    always @(*) begin
        valid_refill = 1'b0;
        
        case (upcode_header)
            REFILL_FETCHER: begin
                valid_refill = 1'b1;
            end
            default: ;
        endcase
    end

endmodule
