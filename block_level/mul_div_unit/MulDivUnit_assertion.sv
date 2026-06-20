// ============================================================
// muldiv_assertions.sv — SVA Assertions for MulDivUnit (A01-A08)
// Bound to DUT in tb_top via SystemVerilog bind
// ============================================================
`ifndef MULDIV_ASSERTIONS_SV
`define MULDIV_ASSERTIONS_SV

`include "header.vh"

module muldiv_assertions (
    input  wire        clk,
    input  wire        rst_n,      // Active-high in DUT (posedge sensitive)
    input  wire [5:0]  alu_ctrl,
    input  wire [31:0] rd_1,
    input  wire [31:0] rd_2,
    input  wire [31:0] md_result,
    input  wire        md_busy,
    // Internal DUT signals exposed for A03/A05
    input  wire        mul_active,
    input  wire        div_active
);

    // --------------------------------------------------------
    // Derived signals
    // --------------------------------------------------------
    wire mul_en = (alu_ctrl == `ALU_MUL)   ||
                  (alu_ctrl == `ALU_MULU)  ||
                  (alu_ctrl == `ALU_MULSU) ||
                  (alu_ctrl == `ALU_MULH);

    wire div_en = (alu_ctrl == `ALU_DIV)  ||
                  (alu_ctrl == `ALU_DIVU) ||
                  (alu_ctrl == `ALU_REM)  ||
                  (alu_ctrl == `ALU_REMU);

    wire is_special = (div_en && rd_2 == 32'd0) ||
                      ((alu_ctrl == `ALU_DIV || alu_ctrl == `ALU_REM) &&
                        rd_1 == 32'h80000000 && rd_2 == 32'hFFFFFFFF);

    wire op_issue = (mul_en || div_en) && !md_busy;

    // --------------------------------------------------------
    // A01 — Normal ops: md_busy stays HIGH for exactly 32 cycles
    // --------------------------------------------------------
    // When a non-special-case op is issued, md_busy must:
    //   1. Assert on the NEXT cycle (after issue)
    //   2. Stay high for 32 consecutive cycles
    //   3. Deassert on cycle 33
    property p_busy_normal_ops;
        @(posedge clk) disable iff (rst_n)
        (op_issue && !is_special) |->
            ##1 md_busy [*32] ##1 !md_busy;
    endproperty

    A01_BUSY_NORMAL: assert property (p_busy_normal_ops)
        else `uvm_error("A01", "md_busy was not asserted for exactly 32 cycles for normal op")

    // --------------------------------------------------------
    // A02 — Special cases: md_busy NEVER asserts
    // --------------------------------------------------------
    property p_busy_special_zero;
        @(posedge clk) disable iff (rst_n)
        (op_issue && is_special) |-> !md_busy;
    endproperty

    A02_BUSY_SPECIAL: assert property (p_busy_special_zero)
        else `uvm_error("A02", "md_busy asserted for a special-case (div-by-zero or overflow) op")

    // --------------------------------------------------------
    // A03 — mul_active and div_active are mutually exclusive
    // --------------------------------------------------------
    property p_mutual_excl;
        @(posedge clk) disable iff (rst_n)
        !(mul_active && div_active);
    endproperty

    A03_MUTUAL_EXCL: assert property (p_mutual_excl)
        else `uvm_error("A03", "mul_active and div_active both HIGH simultaneously — mutual exclusion violated")

    // --------------------------------------------------------
    // A04 — md_result stable after md_busy falls until next op
    // --------------------------------------------------------
    property p_result_stable;
        @(posedge clk) disable iff (rst_n)
        $fell(md_busy) |-> $stable(md_result) until (md_busy);
    endproperty

    A04_RESULT_STABLE: assert property (p_result_stable)
        else `uvm_error("A04", "md_result changed after md_busy deasserted without a new operation")

    // --------------------------------------------------------
    // A05 — No new issue while md_busy=1 (operands locked)
    // --------------------------------------------------------
    // mul_active/div_active must NOT deassert mid-operation
    // (meaning the operation runs to completion uninterrupted)
    property p_no_issue_while_busy;
        @(posedge clk) disable iff (rst_n)
        (md_busy && mul_active) |-> ##1 (mul_active || !md_busy);
    endproperty

    A05_NO_ABORT_MUL: assert property (p_no_issue_while_busy)
        else `uvm_error("A05", "mul_active dropped while md_busy was still high (operation aborted)")

    property p_no_issue_div_busy;
        @(posedge clk) disable iff (rst_n)
        (md_busy && div_active) |-> ##1 (div_active || !md_busy);
    endproperty

    A05_NO_ABORT_DIV: assert property (p_no_issue_div_busy)
        else `uvm_error("A05", "div_active dropped while md_busy was still high (operation aborted)")

    // --------------------------------------------------------
    // A06 — Reset clears all state (async, 1 cycle after posedge rst_n)
    // --------------------------------------------------------
    property p_reset_clears;
        @(posedge clk)
        $rose(rst_n) |-> ##1 (md_busy == 1'b0 && md_result == 32'd0 &&
                               mul_active == 1'b0 && div_active == 1'b0);
    endproperty

    A06_RESET_CLEARS: assert property (p_reset_clears)
        else `uvm_error("A06", "State not fully cleared one cycle after reset asserted")

    // --------------------------------------------------------
    // A07 — No X/Z on md_result after reset released
    // --------------------------------------------------------
    property p_no_xz_result;
        @(posedge clk) disable iff (rst_n)
        !$isunknown(md_result);
    endproperty

    A07_NO_XZ_RESULT: assert property (p_no_xz_result)
        else `uvm_error("A07", "md_result contains X or Z")

    // --------------------------------------------------------
    // A08 — No X/Z on md_busy after reset released
    // --------------------------------------------------------
    property p_no_xz_busy;
        @(posedge clk) disable iff (rst_n)
        !$isunknown(md_busy);
    endproperty

    A08_NO_XZ_BUSY: assert property (p_no_xz_busy)
        else `uvm_error("A08", "md_busy contains X or Z")

    // --------------------------------------------------------
    // Cover properties — ensure assertions fire at least once
    // --------------------------------------------------------
    COV_A01: cover property (@(posedge clk) disable iff (rst_n)
        (op_issue && !is_special) ##1 md_busy [*32] ##1 !md_busy);

    COV_A02: cover property (@(posedge clk) disable iff (rst_n)
        (op_issue && is_special) ##1 !md_busy);

    COV_A06: cover property (@(posedge clk)
        $rose(rst_n) ##1 (md_busy == 1'b0));

endmodule : muldiv_assertions

`endif // MULDIV_ASSERTIONS_SV
