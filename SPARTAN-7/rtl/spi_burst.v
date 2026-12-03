`timescale 1ns / 1ps

module spi_burst #(
    parameter integer BURST_NUM = 4
)(
    input wire clk,
    input wire rstn,
    
    input wire rx_valid,
    input wire [7:0] rx_data,
    
    output wire valid,
    output wire [8*BURST_NUM-1:0] burst
);

    localparam integer BURST_NUM_WIDTH = $clog2(BURST_NUM + 1) > 1 ? $clog2(BURST_NUM + 1) : 1;
    reg [BURST_NUM_WIDTH-1:0] burst_count;
    
    reg [7:0] data_reg [0:BURST_NUM-1];
    
    assign valid = (burst_count == BURST_NUM);
    
    genvar g;
    generate 
        for (g = 0; g < BURST_NUM; g = g + 1) begin : gen_out
            assign burst[8*g +: 8] = data_reg[g];
        end
    endgenerate
    
    integer i;
    
    always @(posedge clk) begin
        if (!rstn) begin
            burst_count <= {BURST_NUM_WIDTH{1'b0}};
        end
        else begin
            if (rx_valid) begin
                data_reg[0] <= rx_data;
                
                for (i = 0; i < BURST_NUM - 1; i = i + 1) begin
                    data_reg[i+1] <= data_reg[i];
                end
                
                if (burst_count == BURST_NUM) begin
                    burst_count <= {{(BURST_NUM_WIDTH-1){1'b0}}, 1'b1};
                end else begin
                    burst_count <= burst_count + 1'b1;
                end
                
            end else if (burst_count == BURST_NUM) begin
                burst_count <= {BURST_NUM_WIDTH{1'b0}};
            end
        end
    end

endmodule
