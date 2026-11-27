`timescale 1ns / 1ps

module activation_function(
   input wire clk,
   input wire rstn,
   
   input wire [3:0] opt
);

    euler_number uut_euler_rom ();
    
    reciprocal uut_reciprocal_rom ();
    
    relu uut_relu ();

endmodule
