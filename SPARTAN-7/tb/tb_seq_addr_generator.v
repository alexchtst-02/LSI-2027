`timescale 1ns / 1ps

module tb_seq_addr_generator;

    reg clk, rstn;
    
    reg p_start;
    
    reg [9:0] start_addr, end_addr;
    
    wire valid;
    wire [1:0] state;
    wire [9:0] addr_out;
    
    seq_addr_generator uut_sag (
        .clk(clk),
        .rstn(rstn),
        
        .p_start(p_start),
        .start_addr(start_addr),
        .end_addr(end_addr),
        
        .state(state),
        .valid(valid),
        .addr_out(addr_out)
    );
    
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end
    
    initial begin
        rstn = 0; #10
        
        rstn = 1; 
        p_start = 0;
        start_addr = 0;
        end_addr = 0; 
        #10
        
        p_start = 1;
        start_addr = 10;
        end_addr = 20; 
        #10
        
        p_start = 0;
        start_addr = 0;
        end_addr = 0; 
        #10
        
        $finish;
    
    end

endmodule
