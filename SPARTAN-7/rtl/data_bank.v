`timescale 1ns / 1ps

module data_bank #(
    parameter integer DATA_WIDTH = 32,
    parameter integer DEPTH_WIDTH = 15
)(
    input wire clk,
    input wire rstn,
    
    input wire rd_en,
    input wire [DEPTH_WIDTH-1:0] rd_addr,
    
    input wire wr_en,
    input wire [DEPTH_WIDTH-1:0] wr_addr,
    input wire [DATA_WIDTH-1:0] wr_data,
    
    output reg valid_rd_data,
    output reg [DATA_WIDTH-1:0] rd_data
);
    
    localparam integer MEM_DEPTH = 1 << DEPTH_WIDTH;
    (* ram_style = "block" *) reg [DATA_WIDTH-1:0] ram [0:MEM_DEPTH-1];
    
    always @(posedge clk) begin
        if (wr_en) begin
            ram[wr_addr] <= wr_data;
        end
    end
    
    always @(posedge clk) begin
        if (!rstn) begin
            valid_rd_data <= 1'b0;
            rd_data <= {DATA_WIDTH{1'b0}};
        end
        else begin
            if (rd_en) begin
                valid_rd_data <= 1'b1;
                rd_data <= ram[rd_addr];
            end
        end
    end

endmodule
