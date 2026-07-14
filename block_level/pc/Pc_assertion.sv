`ifndef PC_ASSERTION_SV
`define PC_ASSERTION_SV

module Pc_assertion (
    input wire                      clk,
    input wire                      rst_n,
    input wire [`PC_SRC_WIDTH-1:0]  pc_src,
    input wire                      pc_freeze,
    input wire                      buffer_full,
    input wire [`PC_WIDTH-1:0]      pc_target,
    input wire [`PC_WIDTH-1:0]      jalr_pc,
    input wire [`PC_WIDTH-1:0]      mret_pc,
    input wire [`PC_WIDTH-1:0]      trap_pc,
    input wire [`PC_WIDTH-1:0]      pc_current,
    input wire [`PC_WIDTH-1:0]      pc_next_in
);

    // pc_next_in must always be pc_current + 4 (combinational, checked every cycle)
    property p_pc_next_in_correct;
        @(posedge clk) disable iff (!rst_n || $isunknown(pc_current))
        pc_next_in == (pc_current + 32'd4);
    endproperty
    a_pc_next_in_correct: assert property (p_pc_next_in_correct)
        else `uvm_error("ASSERT", "pc_next_in != pc_current + 4")

    // Async reset must force pc_current to 0 on the following clock edge
    property p_reset_clears_pc;
        @(posedge clk) $fell(rst_n) |=> (pc_current == '0);
    endproperty
    a_reset_clears_pc: assert property (p_reset_clears_pc)
        else `uvm_error("ASSERT", "pc_current not cleared after reset")

    // When frozen (pc_freeze or buffer_full) and not in reset, pc_current must hold
    property p_freeze_holds_pc;
        @(posedge clk) disable iff (!rst_n)
        (rst_n && (pc_freeze || buffer_full)) |=> ($past(pc_current) == pc_current);
    endproperty
    a_freeze_holds_pc: assert property (p_freeze_holds_pc)
        else `uvm_error("ASSERT", "pc_current changed while frozen")

    // No unknowns on pc_current once out of reset (skip the very first
    // pre-reset cycle where the design hasn't taken its first real edge yet)
    property p_no_x_on_pc_current;
        @(posedge clk) disable iff (!rst_n)
        !$isunknown(pc_current);
    endproperty
    a_no_x_on_pc_current: assert property (p_no_x_on_pc_current)
        else `uvm_error("ASSERT", "pc_current has unknown bits")

endmodule

`endif
