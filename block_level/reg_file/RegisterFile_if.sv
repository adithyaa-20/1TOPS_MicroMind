//-----------------------------------------------------------------------
// RegisterFile_if.sv
// DUT interface for RegisterFile (WIDTH=32, ADDR_W=5 by default)
//-----------------------------------------------------------------------
interface RegisterFile_if #(
    parameter WIDTH  = 32,
    parameter ADDR_W = 5
)(
    input logic clk,
    input logic rst_n
);

    logic                reg_wr;
    logic [ADDR_W-1:0]   rs1;
    logic [ADDR_W-1:0]   rs2;
    logic [ADDR_W-1:0]   rd;
    logic [WIDTH-1:0]    wd;
    logic [WIDTH-1:0]    rd1;
    logic [WIDTH-1:0]    rd2;

    // Reset control hook for tests: driven low by a test to assert a
    // mid-run reset. ANDed with the power-on reset in RegisterFile_tb_top.
    logic                rst_ctrl = 1'b1;

endinterface
