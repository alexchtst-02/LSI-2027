`timescale 1ns / 1ps

module upcode  #(
    parameter INSTRUCTION_WIDTH = 32
)(
    input wire valid_instruction,
    input wire [INSTRUCTION_WIDTH-1:0] instruction,
    
    output reg valid_stop,
    output reg valid_nop,
    output reg valid_conf,
    output reg valid_exec,
    output reg valid_wait,
    output reg valid_jump,
    output reg valid_refill,
    
    output reg ilegal_upcode,
    
    output reg [INSTRUCTION_WIDTH-4-1:0] body_inst 
);
    
    
    localparam [3:0] UPCODE_STOP = {4{1'b0}};
    localparam [3:0] UPCODE_NOP = 4'b0001;
    localparam [3:0] UPCODE_CONF = 4'b0010;
    localparam [3:0] UPCODE_EXEC = 4'b0011;
    localparam [3:0] UPCODE_WAIT = 4'b0100;
    
    // gadipake ini cuman biarin aja disini wkwk
    localparam [3:0] UPCODE_JUMP = 4'b0101;
    
    // special new upcode so the controller :
    // 1. stop the program fetch
    // 2. and spi begin to refill the partial instructions
    localparam [3:0] UPCODE_REFILL_FETCHER = {4{1'b1}};
    
    wire [3:0] upcode_header = instruction[31:28];
    
    always @(*) begin
        valid_stop = 1'b0;
        valid_nop = 1'b0;
        valid_conf = 1'b0;
        valid_exec = 1'b0;
        valid_wait = 1'b0;
        valid_jump = 1'b0;
        valid_refill = 1'b0;
        
        ilegal_upcode = 1'b0;
        
        body_inst = {(INSTRUCTION_WIDTH-4){1'b0}};
        
        if (valid_instruction) begin
        
            body_inst = instruction[27:0];
            
            case (upcode_header)
                UPCODE_STOP: valid_stop = 1'b1;
                UPCODE_NOP: valid_nop = 1'b1;
                UPCODE_CONF: valid_conf = 1'b1;
                UPCODE_EXEC: valid_exec = 1'b1;
                UPCODE_WAIT: valid_wait = 1'b1;
                UPCODE_JUMP: valid_jump = 1'b1;
                UPCODE_REFILL_FETCHER: valid_refill = 1'b1;
                default: ilegal_upcode = 1'b1;
            endcase
        end        
    end

endmodule
