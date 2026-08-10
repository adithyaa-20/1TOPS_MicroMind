// =====================================================================
// hvl_top.sv
// Unsynthesizable top: kicks off UVM.
// =====================================================================

`timescale 1ns/1ps
`include "uvm_macros.svh"

module hvl_top;
    import uvm_pkg::*;

    initial begin
        run_test();
    end

endmodule
