`timescale 1ns / 1ps

module edge_pulse_gen(
    input wire clk,
    input wire rstn,
    
    input wire trig,
    output reg p_out
);

    reg trig_d;
    
    always @(posedge clk) begin
        if (!rstn) begin
            trig_d <= 1'b0;
            p_out <= 1'b0;
        end
        else begin
            trig_d <= trig;
            p_out <= trig & ~trig_d;
        end
    end

endmodule
