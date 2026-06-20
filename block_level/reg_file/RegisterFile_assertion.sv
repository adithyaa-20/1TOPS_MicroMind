//-----------------------------------------------------------------------
// RegisterFile_assertion.sv
//-----------------------------------------------------------------------
import uvm_pkg::*;
`include "uvm_macros.svh"
module RegisterFile_assertion #(
    parameter WIDTH  = 32,
    parameter ADDR_W = 5
)(
    input              clk,
    input              rst_n,
    input              reg_wr,
    input [ADDR_W-1:0] rs1,
    input [ADDR_W-1:0] rs2,
    input [ADDR_W-1:0] rd,
    input [WIDTH-1:0]  wd,
    input [WIDTH-1:0]  rd1,
    input [WIDTH-1:0]  rd2
);
    property p_x0_read1;
        @(posedge clk) disable iff (!rst_n)
        (rs1 == 0) |-> (rd1 == '0);
    endproperty
    a_x0_read1: assert property (p_x0_read1)
        else `uvm_error("ASSERT", "rd1 nonzero while rs1 == x0")

    property p_x0_read2;
        @(posedge clk) disable iff (!rst_n)
        (rs2 == 0) |-> (rd2 == '0);
    endproperty
    a_x0_read2: assert property (p_x0_read2)
        else `uvm_error("ASSERT", "rd2 nonzero while rs2 == x0")

    property p_write_then_read1;
        logic [ADDR_W-1:0] saved_rd;
        logic [WIDTH-1:0]  saved_wd;
        @(posedge clk) disable iff (!rst_n)
        (reg_wr && rd != 0 && rd == rs1,
         saved_rd = rd, saved_wd = wd)
        |=> (rs1 == saved_rd) |-> (rd1 == saved_wd);
    endproperty
    a_write_then_read1: assert property (p_write_then_read1)
        else `uvm_error("ASSERT", "Write not observed on rd1 the following cycle")

    property p_write_then_read2;
        logic [ADDR_W-1:0] saved_rd;
        logic [WIDTH-1:0]  saved_wd;
        @(posedge clk) disable iff (!rst_n)
        (reg_wr && rd != 0 && rd == rs2,
         saved_rd = rd, saved_wd = wd)
        |=> (rs2 == saved_rd) |-> (rd2 == saved_wd);
    endproperty
    a_write_then_read2: assert property (p_write_then_read2)
        else `uvm_error("ASSERT", "Write not observed on rd2 the following cycle")

    property p_no_x_rd1;
        @(posedge clk) disable iff (!rst_n)
        $rose(rst_n) |-> ##3 !$isunknown(rd1);
    endproperty
    a_no_x_rd1: assert property (p_no_x_rd1)
        else `uvm_error("ASSERT", "rd1 is X/Z out of reset")

    property p_no_x_rd2;
        @(posedge clk) disable iff (!rst_n)
        $rose(rst_n) |-> ##3 !$isunknown(rd2);
    endproperty
    a_no_x_rd2: assert property (p_no_x_rd2)
        else `uvm_error("ASSERT", "rd2 is X/Z out of reset")

endmodule

bind RegisterFile RegisterFile_assertion #(
    .WIDTH  (WIDTH),
    .ADDR_W (ADDR_W)
) u_RegisterFile_assertion (.*);
