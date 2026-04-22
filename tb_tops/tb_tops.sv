`timescale 1ns/1ps
module tb_top;
   reg clk,rst_n;

   //clock generation
   initial begin
           clk = 1'b0;
           forever #5 clk = ~clk;
   end

   //reset
   initial begin
           rst_n = 0;
           repeat (5) @(posedge clk);
           rst_n = 1;
   end

   //run test
   initial begin
           run_test();
   end

endmodule
