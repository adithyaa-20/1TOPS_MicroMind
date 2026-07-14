`ifndef HAZARD_SCOREBOARD_SV
`define HAZARD_SCOREBOARD_SV

// ============================================================
// FILE    : HazardUnit_scoreboard.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// BLOCK   : Hazard Unit
// PURPOSE : Implements the full golden reference model for the
//           HazardUnit. For every monitor transaction:
//             1. Calls golden_model() to compute all 8
//                expected output fields independently of RTL.
//             2. Calls check_all_outputs() to compare each
//                field and set per-signal pass flags.
//             3. Calls eval_assertions() to evaluate A01..A15.
//             4. Reports per-signal mismatches with full context.
//
// Golden model exactly mirrors the 6-level priority if/else-if
// chain + 2 independent forwarding ifs from the RTL spec.
// ============================================================

`include "uvm_macros.svh"
import uvm_pkg::*;

class hazard_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(hazard_scoreboard)

    // Analysis export — receives transactions from monitor
    uvm_analysis_export  #(hazard_seq_item) analysis_export;
    uvm_tlm_analysis_fifo #(hazard_seq_item) txQ;

    // Counters
    int unsigned total_count;
    int unsigned pass_count;
    int unsigned fail_count;

    // Per-signal mismatch counters
    int unsigned fail_pc_freeze;
    int unsigned fail_if_id_flush;
    int unsigned fail_if_id_stall;
    int unsigned fail_id_ie_flush;
    int unsigned fail_id_ie_stall;
    int unsigned fail_flush_buffer;
    int unsigned fail_fw_1;
    int unsigned fail_fw_2;
    int unsigned fail_flush_i;

    // Assertion failure counter
    int unsigned assert_fail_count;

    // ─────────────────────────────────────────────────────────
    // CONSTRUCTOR
    // ─────────────────────────────────────────────────────────
    function new(string name = "hazard_scoreboard",
                 uvm_component parent = null);
        super.new(name, parent);
        total_count = 0; pass_count = 0; fail_count = 0;
        fail_pc_freeze = 0; fail_if_id_flush = 0; fail_if_id_stall = 0;
        fail_id_ie_flush = 0; fail_id_ie_stall = 0; fail_flush_buffer = 0;
        fail_fw_1 = 0; fail_fw_2 = 0;fail_flush_i = 0; assert_fail_count = 0;
    endfunction

    // ─────────────────────────────────────────────────────────
    // BUILD PHASE
    // ─────────────────────────────────────────────────────────
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        analysis_export = new("analysis_export", this);
        txQ = new("txQ", this);
    endfunction

    // ─────────────────────────────────────────────────────────
    // CONNECT PHASE
    // ─────────────────────────────────────────────────────────
    function void connect_phase(uvm_phase phase);
        analysis_export.connect(txQ.analysis_export);
    endfunction

    // ─────────────────────────────────────────────────────────
    // RUN PHASE — main comparison loop
    // ─────────────────────────────────────────────────────────
    task run_phase(uvm_phase phase);
        hazard_seq_item tx;
        forever begin
            txQ.get(tx);

            // 1. Compute expected outputs via golden model
            golden_model(tx);

            // 2. Compare each signal
            tx.check_all_outputs();
            total_count++;

            if (tx.pass) begin
                pass_count++;
            end else begin
                fail_count++;
                report_mismatch(tx);
            end

            // 3. Evaluate assertions A01..A15
            tx.eval_assertions();
            check_assertions(tx);
        end
    endtask

    // ─────────────────────────────────────────────────────────
    // GOLDEN MODEL — independent reference implementation.
    // Mirrors HazardUnit.v always@(*) logic exactly but written
    // as an independent SystemVerilog function.
    //
    // Priority chain (6 levels):
    //   1. Control hazard / trap flush
    //   2. Mult/Div busy
    //   3. Load-use hazard
    //   4. Instruction stall
    //   5. Data stall
    //   6. Buffer empty
    //
    // Independent (not else-if):
    //   FW_1 forwarding
    //   FW_2 forwarding
    // ─────────────────────────────────────────────────────────
    function void golden_model(hazard_seq_item tx);

        // ── Defaults (mirrors RTL always@(*) defaults) ────────
        tx.exp_pc_freeze    = 1'b0;
        tx.exp_if_id_flush  = 1'b0;
        tx.exp_if_id_stall  = 1'b0;
        tx.exp_id_ie_flush  = 1'b0;
        tx.exp_id_ie_stall  = 1'b0;
        tx.exp_flush_buffer = 1'b0;
        tx.exp_flush_i      = 1'b0;
	tx.exp_fw_1         = 1'b0;
        tx.exp_fw_2         = 1'b0;

        // ── Priority chain ────────────────────────────────────

        // Level 1: Control hazard / trap flush
        if (tx.trap_flush || tx.branch_taken || (tx.pc_src == `PC_MRET)) begin
            tx.exp_if_id_flush  = 1'b1;
            tx.exp_id_ie_flush  = 1'b1;
            tx.exp_flush_buffer = 1'b1;
	    tx.exp_flush_i      = 1'b1;
        end

        // Level 2: Mult/Div busy
        else if (tx.md_busy) begin
            tx.exp_if_id_stall  = 1'b1;
            tx.exp_id_ie_stall  = 1'b1;
	    tx.exp_pc_freeze    = 1'b1;
        end

        // Level 3: Load-use hazard
        else if (((tx.use_rs1 && (tx.inst_19_15 == tx.rd_ie)) ||
                  (tx.use_rs2 && (tx.inst_24_20 == tx.rd_ie))) &&
                 (tx.rd_ie != 5'b00000) &&
                 tx.reg_wr && tx.mem_r) begin
            tx.exp_if_id_stall  = 1'b1;
            tx.exp_pc_freeze    = 1'b1;
            tx.exp_id_ie_flush  = 1'b1;
        end

        // Level 4: Instruction fetch stall
        else if (tx.stall_i) begin
            tx.exp_pc_freeze    = 1'b1;
        end

        // Level 5: Data memory stall
        else if (tx.stall_d) begin
            tx.exp_if_id_stall  = 1'b1;
            tx.exp_pc_freeze    = 1'b1;
            tx.exp_id_ie_stall  = 1'b1;
        end

        // Level 6: Buffer empty
        else if (tx.buffer_empty) begin
            tx.exp_if_id_stall  = 1'b1;
            // pc_freeze stays 0 — PC keeps running to refill buffer
        end

        // ── Independent forwarding logic ─────────────────────

     	// Forwarding only during normal execution
	if (!tx.md_busy && !tx.trap_flush && (tx.pc_src == `PC_NEXT_IN))
	begin

    		// RS1 forwarding
    		if ((tx.inst_19_15 == tx.rd_ie) && tx.use_rs1 && tx.reg_wr && !tx.mem_r && (tx.rd_ie != 5'b00000))
    		begin
        		tx.exp_fw_1 = 1'b1;
    		end

    		// RS2 forwarding
    		if ((tx.inst_24_20 == tx.rd_ie) && tx.use_rs2 && tx.reg_wr && !tx.mem_r && (tx.rd_ie != 5'b00000))
    		begin
        		tx.exp_fw_2 = 1'b1;
    		end
	end

   	endfunction

    // ─────────────────────────────────────────────────────────
    // CHECK_ASSERTIONS — verify A01..A15 flags
    // ─────────────────────────────────────────────────────────
    function void check_assertions(hazard_seq_item tx);
        if (!tx.a01_flush_if_id_flush)
            report_assert_fail("A01", "flush cond but if_id_flush=0", tx);
        if (!tx.a02_flush_id_ie_flush)
            report_assert_fail("A02", "flush cond but id_ie_flush=0", tx);
        if (!tx.a03_flush_flush_buffer)
            report_assert_fail("A03", "flush cond but flush_buffer=0", tx);
        if (!tx.a04_flush_no_stall_freeze)
            report_assert_fail("A04", "flush with pc_freeze or if_id_stall asserted", tx);
        if (!tx.a05_mdbusy_stall)
            report_assert_fail("A05", "md_busy but pc_freeze or if_id_stall=0", tx);
        if (!tx.a06_mdbusy_id_ie_stall)
            report_assert_fail("A06", "md_busy but id_ie_stall=0", tx);
        if (!tx.a07_loaduse_all_three)
            report_assert_fail("A07", "load-use but not all three signals assert", tx);
        if (!tx.a08_stalld_id_ie_stall)
            report_assert_fail("A08", "stall_d but id_ie_stall=0", tx);
        if (!tx.a09_buffer_no_freeze)
            report_assert_fail("A09", "buffer_empty with pc_freeze=1", tx);
        if (!tx.a10_x0_no_forward)
            report_assert_fail("A10", "rd_ie=0 but fw_1 or fw_2 asserted", tx);
        if (!tx.a11_x0_no_hazard)
            report_assert_fail("A11", "rd_ie=0 but load-use hazard outputs fired", tx);
        if (!tx.a12_load_no_forward)
            report_assert_fail("A12", "mem_r=1 but fw_1 or fw_2 asserted", tx);
        if (!tx.a13_default_all_zero)
            report_assert_fail("A13", "no condition active but outputs not all zero", tx);
        if (!tx.a14_fw1_preconditions)
            report_assert_fail("A14", "fw_1=1 but preconditions not met", tx);
        if (!tx.a15_fw2_preconditions)
            report_assert_fail("A15", "fw_2=1 but preconditions not met", tx);
    endfunction

    // ─────────────────────────────────────────────────────────
    // REPORT_MISMATCH — detailed per-signal error message
    // ─────────────────────────────────────────────────────────
    function void report_mismatch(hazard_seq_item tx);
        if (!tx.pass_pc_freeze) begin
            fail_pc_freeze++;
            `uvm_error("SBD_FAIL", $sformatf(
                "pc_freeze    MISMATCH | tx#%0d [%s] | DUT=%0b EXP=%0b | trap=%0b pc_src=%0h md_busy=%0b",
                tx.trans_id, tx.trans_type,
                tx.dut_pc_freeze, tx.exp_pc_freeze,
                tx.trap_flush, tx.pc_src, tx.md_busy))
        end
        if (!tx.pass_if_id_flush) begin
            fail_if_id_flush++;
            `uvm_error("SBD_FAIL", $sformatf(
                "if_id_flush  MISMATCH | tx#%0d [%s] | DUT=%0b EXP=%0b",
                tx.trans_id, tx.trans_type, tx.dut_if_id_flush, tx.exp_if_id_flush))
        end
        if (!tx.pass_if_id_stall) begin
            fail_if_id_stall++;
            `uvm_error("SBD_FAIL", $sformatf(
                "if_id_stall  MISMATCH | tx#%0d [%s] | DUT=%0b EXP=%0b",
                tx.trans_id, tx.trans_type, tx.dut_if_id_stall, tx.exp_if_id_stall))
        end
        if (!tx.pass_id_ie_flush) begin
            fail_id_ie_flush++;
            `uvm_error("SBD_FAIL", $sformatf(
                "id_ie_flush  MISMATCH | tx#%0d [%s] | DUT=%0b EXP=%0b",
                tx.trans_id, tx.trans_type, tx.dut_id_ie_flush, tx.exp_id_ie_flush))
        end
        if (!tx.pass_id_ie_stall) begin
            fail_id_ie_stall++;
            `uvm_error("SBD_FAIL", $sformatf(
                "id_ie_stall  MISMATCH | tx#%0d [%s] | DUT=%0b EXP=%0b",
                tx.trans_id, tx.trans_type, tx.dut_id_ie_stall, tx.exp_id_ie_stall))
        end
        if (!tx.pass_flush_buffer) begin
            fail_flush_buffer++;
            `uvm_error("SBD_FAIL", $sformatf(
                "flush_buffer MISMATCH | tx#%0d [%s] | DUT=%0b EXP=%0b",
                tx.trans_id, tx.trans_type, tx.dut_flush_buffer, tx.exp_flush_buffer))
        end
        if (!tx.pass_fw_1) begin
            fail_fw_1++;
            `uvm_error("SBD_FAIL", $sformatf(
                "fw_1         MISMATCH | tx#%0d [%s] | DUT=%0b EXP=%0b | rs1=%0h rd_ie=%0h use_rs1=%0b reg_wr=%0b mem_r=%0b",
                tx.trans_id, tx.trans_type, tx.dut_fw_1, tx.exp_fw_1,
                tx.inst_19_15, tx.rd_ie, tx.use_rs1, tx.reg_wr, tx.mem_r))
        end
        if (!tx.pass_fw_2) begin
            fail_fw_2++;
            `uvm_error("SBD_FAIL", $sformatf(
                "fw_2         MISMATCH | tx#%0d [%s] | DUT=%0b EXP=%0b | rs2=%0h rd_ie=%0h use_rs2=%0b reg_wr=%0b mem_r=%0b",
                tx.trans_id, tx.trans_type, tx.dut_fw_2, tx.exp_fw_2,
                tx.inst_24_20, tx.rd_ie, tx.use_rs2, tx.reg_wr, tx.mem_r))
        end
	if (!tx.pass_flush_i) begin      
            fail_flush_i++;
            `uvm_error("SBD_FAIL", $sformatf(
                "flush_i      MISMATCH | tx#%0d [%s] | DUT=%0b EXP=%0b",
                tx.trans_id, tx.trans_type, tx.dut_flush_i, tx.exp_flush_i))
        end
    endfunction

    // ─────────────────────────────────────────────────────────
    // REPORT_ASSERT_FAIL
    // ─────────────────────────────────────────────────────────
    function void report_assert_fail(string aid, string msg, hazard_seq_item tx);
        assert_fail_count++;
        `uvm_error("ASSERT_FAIL", $sformatf(
            "%s: %s | tx#%0d trap=%0b pc_src=%0h md_busy=%0b mem_r=%0b reg_wr=%0b rd_ie=%0h",
            aid, msg, tx.trans_id, tx.trap_flush, tx.pc_src, tx.md_busy,
            tx.mem_r, tx.reg_wr, tx.rd_ie))
    endfunction

    // ─────────────────────────────────────────────────────────
    // REPORT PHASE — extended per-signal breakdown
    // ─────────────────────────────────────────────────────────
    function void report_phase(uvm_phase phase);
        string result_str = (fail_count == 0 && assert_fail_count == 0)
                            ? "PASSED" : "FAILED";
        `uvm_info("SBD_REPORT", $sformatf(
            "\n╔══════════════════════════════════════════════╗\
             \n║  HAZARD UNIT SCOREBOARD REPORT : %-8s   ║\
             \n╠══════════════════════════════════════════════╣\
             \n║  Total Transactions : %-6d                 ║\
             \n║  PASS               : %-6d                 ║\
             \n║  FAIL               : %-6d                 ║\
             \n╠══════════════════════════════════════════════╣\
             \n║  Per-signal fail counts:                     ║\
             \n║    pc_freeze    : %-6d                      ║\
             \n║    if_id_flush  : %-6d                      ║\
             \n║    if_id_stall  : %-6d                      ║\
             \n║    id_ie_flush  : %-6d                      ║\
             \n║    id_ie_stall  : %-6d                      ║\
             \n║    flush_buffer : %-6d                      ║\
             \n║    fw_1         : %-6d                      ║\
             \n║    fw_2         : %-6d                      ║\
	     \n║    flush_i      : %-6d                      ║\
             \n╠══════════════════════════════════════════════╣\
             \n║  Assertion failures : %-6d                 ║\
             \n╚══════════════════════════════════════════════╝",
            result_str,
            total_count, pass_count, fail_count,
            fail_pc_freeze, fail_if_id_flush, fail_if_id_stall,
            fail_id_ie_flush, fail_id_ie_stall, fail_flush_buffer,
            fail_fw_1, fail_fw_2,fail_flush_i,
            assert_fail_count
        ), UVM_LOW)
    endfunction

endclass : hazard_scoreboard

`endif // HAZARD_SCOREBOARD_SV
