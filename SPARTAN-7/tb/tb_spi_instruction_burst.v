`timescale 1ns / 1ps

module tb_spi_instruction_burst;

    reg clk, rstn;
    
    localparam [31:0] INST_0 = 32'd1;
    localparam [31:0] INST_1 = 32'd2;
    localparam [31:0] INST_2 = 32'd3;
    localparam [31:0] INST_3 = 32'd4;
    
    reg rx_valid;
    reg [7:0] rx_data;
    
    task inserting_whole_inst;
        input [1:0] opt;
        reg [31:0] instruction_reg;
        
        
        integer i;
        begin
            case (opt)
                2'b00: begin
                    instruction_reg = INST_0;
                end
                2'b01: begin
                    instruction_reg = INST_1;
                end
                2'b10: begin
                    instruction_reg = INST_2;
                end
                2'b11: begin
                    instruction_reg = INST_3;
                end
            endcase
        
            for (i = 0; i < 4; i = i + 1) begin
                @(negedge clk)
                rx_valid = 1'b1;
                rx_data = instruction_reg[(3 - i)*8 +: 8];
            end
            
            @(negedge clk)
            rx_valid = 1'b0;
        end
    endtask
    
    wire valid_instruction;
    wire [31:0] burst_instruction;
    
    spi_burst #( .BURST_NUM(4) ) uut_spi_burst (
        .clk(clk),
        .rstn(rstn),
        
        .rx_valid(rx_valid),
        .rx_data(rx_data),
        
        .valid_instruction(valid_instruction),
        .burst_instruction(burst_instruction)
    );
    
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end
    
    initial begin
        rstn = 0; 
        rx_valid = 0;
        rx_data = 0;
        #10
        
        rstn = 1; #10
        
        inserting_whole_inst(2'd0);
        #10
        inserting_whole_inst(2'd1);
        #100
        inserting_whole_inst(2'd2);
        #10
        inserting_whole_inst(2'd3);
        
        
        #100
        
        $finish;
    
    end
    
endmodule