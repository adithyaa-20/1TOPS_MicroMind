//-----------------------------------------------------------------------
// RegisterFile_tb_top.sv
//-----------------------------------------------------------------------
`timescale 1ns/1ps

module RegisterFile_tb_top;

    import uvm_pkg::*;
    `include "uvm_macros.svh"
    import RegisterFile_pkg::*;

    localparam WIDTH  = 32;
    localparam ADDR_W = 5;

    logic clk;
    logic por_n;      // power-on reset
    wire  rst_n;      // = power-on reset AND test-controlled reset

    // clock generation
    initial clk = 0;
    always #5 clk = ~clk;

    // power-on reset generation
    initial begin
        por_n = 0;
        repeat (5) @(posedge clk);
        por_n = 1;
    end

    RegisterFile_if #(WIDTH, ADDR_W) rf_if (.clk(clk), .rst_n(rst_n));

    // tests can pull rf_if.rst_ctrl low to apply a mid-run reset
    assign rst_n = por_n & rf_if.rst_ctrl;

    RegisterFile #(
        .WIDTH  (WIDTH),
        .ADDR_W (ADDR_W)
    ) dut (
        .clk    (rf_if.clk),
        .rst_n  (rf_if.rst_n),
        .reg_wr (rf_if.reg_wr),
        .rs1    (rf_if.rs1),
        .rs2    (rf_if.rs2),
        .rd     (rf_if.rd),
        .wd     (rf_if.wd),
        .rd1    (rf_if.rd1),
        .rd2    (rf_if.rd2)
    );

    initial begin
        uvm_config_db#(virtual RegisterFile_if)::set(null, "*", "vif", rf_if);
        run_test();
    end

endmodule
