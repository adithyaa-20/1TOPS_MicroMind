`ifndef HAZARD_SCOREBOARD_SV
`define HAZARD_SCOREBOARD_SV

// ============================================================
// FILE    : HazardUnit_scoreboard.sv
// BLOCK   : Hazard Unit
// PURPOSE : Golden reference model + per-signal checking.
//
// Priority chain (matches current HazardUnit.v):
//   1. flush (trap | branch | pc_src TARGET/JALR/MRET)
//   2. md_busy | md_req
//   3. load-use (id_ie_stall = stall_d, id_ie_flush = !stall_d)
//   4. csr_addr_hazard  (NEW)
//   5. csr_raw_hazard
//   6. stall_d
//   7. stall_i
//   8. else: if_id_stall = id_ie_stall = buffer_empty, pc_freeze = stall_i
//   Forwarding independent, gated only by !md_busy.
// ============================================================

`include "uvm_macros.svh"
import uvm_pkg::*;

class hazard_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(hazard_scoreboard)

    uvm_analysis_export  #(hazard_seq_item) analysis_export;
    uvm_tlm_analysis_fifo #(hazard_seq_item) txQ;

    int unsigned total_count, pass_count, fail_count;
    int unsigned fail_pc_freeze, fail_if_id_flush, fail_if_id_stall;
    int unsigned fail_id_ie_flush, fail_id_ie_stall, fail_flush_buffer;
    int unsigned fail_fw_1, fail_fw_2, fail_flush_i;
    int unsigned assert_fail_count;

    function new(string name = "hazard_scoreboard", uvm_component parent = null);
        super.new(name, parent);
        total_count = 0; pass_count = 0; fail_count = 0;
        fail_pc_freeze = 0; fail_if_id_flush = 0; fail_if_id_stall = 0;
        fail_id_ie_flush = 0; fail_id_ie_stall = 0; fail_flush_buffer = 0;
        fail_fw_1 = 0; fail_fw_2 = 0; fail_flush_i = 0; assert_fail_count = 0;
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        analysis_export = new("analysis_export", this);
        txQ = new("txQ", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        analysis_export.connect(txQ.analysis_export);
    endfunction

    task run_phase(uvm_phase phase);
        hazard_seq_item tx;
        forever begin
            txQ.get(tx);
            golden_model(tx);
            tx.check_all_outputs();
            total_count++;
            if (tx.pass) pass_count++;
            else begin
                fail_count++;
                report_mismatch(tx);
            end
            tx.eval_assertions();
            check_assertions(tx);
        end
    endtask

    // ─────────────────────────────────────────────────────────
    // GOLDEN MODEL
    // ─────────────────────────────────────────────────────────
    function void golden_model(hazard_seq_item tx);

        tx.exp_pc_freeze    = 1'b0;
        tx.exp_if_id_flush  = 1'b0;
        tx.exp_if_id_stall  = 1'b0;
        tx.exp_id_ie_flush  = 1'b0;
        tx.exp_id_ie_stall  = 1'b0;
        tx.exp_flush_buffer = 1'b0;
        tx.exp_flush_i      = 1'b0;
        tx.exp_fw_1         = 1'b0;
        tx.exp_fw_2         = 1'b0;

        // Level 1: control hazard / trap flush
        if (tx.trap_flush || tx.branch_taken || (tx.pc_src == `PC_TARGET) ||
            (tx.pc_src == `JALR_PC) || (tx.pc_src == `MRET_PC)) begin
            tx.exp_if_id_flush  = 1'b1;
            tx.exp_id_ie_flush  = 1'b1;
            tx.exp_flush_buffer = 1'b1;
            tx.exp_flush_i      = 1'b1;
        end

        // Level 2: MUL/DIV busy or request
        else if (tx.md_busy || tx.md_req) begin
            tx.exp_if_id_stall = 1'b1;
            tx.exp_id_ie_stall = 1'b1;
            tx.exp_pc_freeze   = 1'b1;
        end

        // Level 3: load-use hazard
        else if (((tx.use_rs1 && (tx.inst_19_15 == tx.rd_ie)) ||
                  (tx.use_rs2 && (tx.inst_24_20 == tx.rd_ie))) &&
                 (tx.rd_ie != 5'b00000) && tx.reg_wr && tx.mem_r) begin
            tx.exp_if_id_stall = 1'b1;
            tx.exp_pc_freeze   = 1'b1;
            if (tx.stall_d) begin
                tx.exp_id_ie_stall = 1'b1;      // AXI read in flight: hold everything
            end else begin
                tx.exp_id_ie_stall = 1'b0;      // data valid: retire load into a bubble
                tx.exp_id_ie_flush = 1'b1;
            end
        end

        // Level 4 (NEW): CSR address hazard (same CSR address in ID and IE)
        else if (tx.csr_enable && tx.csr_enable_ie &&
                 (tx.csr_addr_id == tx.csr_addr_ie)) begin
            tx.exp_if_id_stall = 1'b1;
            tx.exp_pc_freeze   = 1'b1;
            tx.exp_id_ie_flush = 1'b1;
        end

        // Level 5: CSR read-after-write hazard (GPR based)
        else if (tx.csr_enable && !tx.csr_imm_sel &&
                 (tx.inst_19_15 == tx.rd_ie) &&
                 (tx.rd_ie != 5'b00000) && tx.reg_wr) begin
            tx.exp_if_id_stall = 1'b1;
            tx.exp_pc_freeze   = 1'b1;
            tx.exp_id_ie_flush = 1'b1;
        end

        // Level 6: data stall
        else if (tx.stall_d) begin
            tx.exp_if_id_stall = 1'b1;
            tx.exp_pc_freeze   = 1'b1;
            tx.exp_id_ie_stall = 1'b1;
        end

        // Level 7: instruction stall
        else if (tx.stall_i) begin
            tx.exp_pc_freeze = 1'b1;
        end

        // Level 8: buffer empty (RTL catch-all else)
        else begin
            tx.exp_if_id_stall = tx.buffer_empty;
            tx.exp_id_ie_stall = tx.buffer_empty;
            tx.exp_pc_freeze   = tx.stall_i;
        end

        // Independent forwarding (gated only by !md_busy)
        if (!tx.md_busy) begin
            if ((tx.inst_19_15 == tx.rd_ie) && tx.use_rs1 && tx.reg_wr && !tx.mem_r &&
                (tx.rd_ie != 5'b00000))
                tx.exp_fw_1 = 1'b1;
            if ((tx.inst_24_20 == tx.rd_ie) && tx.use_rs2 && tx.reg_wr && !tx.mem_r &&
                (tx.rd_ie != 5'b00000))
                tx.exp_fw_2 = 1'b1;
        end
    endfunction

    // ─────────────────────────────────────────────────────────
    // CHECK_ASSERTIONS
    // ─────────────────────────────────────────────────────────
    function void check_assertions(hazard_seq_item tx);
        if (!tx.a01_flush_if_id_flush)     report_assert_fail("A01", "flush cond but if_id_flush=0", tx);
        if (!tx.a02_flush_id_ie_flush)     report_assert_fail("A02", "flush cond but id_ie_flush=0", tx);
        if (!tx.a03_flush_flush_buffer)    report_assert_fail("A03", "flush cond but flush_buffer=0", tx);
        if (!tx.a04_flush_no_stall_freeze) report_assert_fail("A04", "flush with pc_freeze or if_id_stall asserted", tx);
        if (!tx.a05_mdbusy_stall)          report_assert_fail("A05", "md_busy/md_req but pc_freeze or if_id_stall=0", tx);
        if (!tx.a06_mdbusy_id_ie_stall)    report_assert_fail("A06", "md_busy/md_req but id_ie_stall=0", tx);
        if (!tx.a07_loaduse_all_three)     report_assert_fail("A07", "load-use outputs wrong (stall_d split)", tx);
        if (!tx.a08_stalld_id_ie_stall)    report_assert_fail("A08", "stall_d but id_ie_stall=0", tx);
        if (!tx.a09_buffer_no_freeze)      report_assert_fail("A09", "buffer_empty with pc_freeze=1", tx);
        if (!tx.a10_x0_no_forward)         report_assert_fail("A10", "rd_ie=0 but fw_1 or fw_2 asserted", tx);
        if (!tx.a11_x0_no_hazard)          report_assert_fail("A11", "rd_ie=0 but load-use hazard outputs fired", tx);
        if (!tx.a12_load_no_forward)       report_assert_fail("A12", "mem_r=1 but fw_1 or fw_2 asserted", tx);
        if (!tx.a13_default_all_zero)      report_assert_fail("A13", "no condition active but outputs not all zero", tx);
        if (!tx.a14_fw1_preconditions)     report_assert_fail("A14", "fw_1=1 but preconditions not met", tx);
        if (!tx.a15_fw2_preconditions)     report_assert_fail("A15", "fw_2=1 but preconditions not met", tx);
        if (!tx.a16_csr_raw_hazard)        report_assert_fail("A16", "csr_raw_hazard but outputs wrong", tx);
        if (!tx.a17_csr_addr_hazard)       report_assert_fail("A17", "csr_addr_hazard but outputs wrong", tx);
    endfunction

    // ─────────────────────────────────────────────────────────
    // REPORT_MISMATCH
    // ─────────────────────────────────────────────────────────
    function void report_mismatch(hazard_seq_item tx);
        string ctx = $sformatf("trap=%0b br=%0b pc_src=%0h md_busy=%0b md_req=%0b sd=%0b si=%0b buf=%0b csr_en=%0b csr_ie=%0b addr_id=%0h addr_ie=%0h",
                               tx.trap_flush, tx.branch_taken, tx.pc_src, tx.md_busy, tx.md_req,
                               tx.stall_d, tx.stall_i, tx.buffer_empty,
                               tx.csr_enable, tx.csr_enable_ie, tx.csr_addr_id, tx.csr_addr_ie);
        if (!tx.pass_pc_freeze) begin
            fail_pc_freeze++;
            `uvm_error("SBD_FAIL", $sformatf("pc_freeze    MISMATCH | tx#%0d [%s] | DUT=%0b EXP=%0b | %s",
                tx.trans_id, tx.trans_type, tx.dut_pc_freeze, tx.exp_pc_freeze, ctx))
        end
        if (!tx.pass_if_id_flush) begin
            fail_if_id_flush++;
            `uvm_error("SBD_FAIL", $sformatf("if_id_flush  MISMATCH | tx#%0d [%s] | DUT=%0b EXP=%0b | %s",
                tx.trans_id, tx.trans_type, tx.dut_if_id_flush, tx.exp_if_id_flush, ctx))
        end
        if (!tx.pass_if_id_stall) begin
            fail_if_id_stall++;
            `uvm_error("SBD_FAIL", $sformatf("if_id_stall  MISMATCH | tx#%0d [%s] | DUT=%0b EXP=%0b | %s",
                tx.trans_id, tx.trans_type, tx.dut_if_id_stall, tx.exp_if_id_stall, ctx))
        end
        if (!tx.pass_id_ie_flush) begin
            fail_id_ie_flush++;
            `uvm_error("SBD_FAIL", $sformatf("id_ie_flush  MISMATCH | tx#%0d [%s] | DUT=%0b EXP=%0b | %s",
                tx.trans_id, tx.trans_type, tx.dut_id_ie_flush, tx.exp_id_ie_flush, ctx))
        end
        if (!tx.pass_id_ie_stall) begin
            fail_id_ie_stall++;
            `uvm_error("SBD_FAIL", $sformatf("id_ie_stall  MISMATCH | tx#%0d [%s] | DUT=%0b EXP=%0b | %s",
                tx.trans_id, tx.trans_type, tx.dut_id_ie_stall, tx.exp_id_ie_stall, ctx))
        end
        if (!tx.pass_flush_buffer) begin
            fail_flush_buffer++;
            `uvm_error("SBD_FAIL", $sformatf("flush_buffer MISMATCH | tx#%0d [%s] | DUT=%0b EXP=%0b | %s",
                tx.trans_id, tx.trans_type, tx.dut_flush_buffer, tx.exp_flush_buffer, ctx))
        end
        if (!tx.pass_fw_1) begin
            fail_fw_1++;
            `uvm_error("SBD_FAIL", $sformatf("fw_1         MISMATCH | tx#%0d [%s] | DUT=%0b EXP=%0b | rs1=%0h rd_ie=%0h use_rs1=%0b reg_wr=%0b mem_r=%0b md_busy=%0b",
                tx.trans_id, tx.trans_type, tx.dut_fw_1, tx.exp_fw_1,
                tx.inst_19_15, tx.rd_ie, tx.use_rs1, tx.reg_wr, tx.mem_r, tx.md_busy))
        end
        if (!tx.pass_fw_2) begin
            fail_fw_2++;
            `uvm_error("SBD_FAIL", $sformatf("fw_2         MISMATCH | tx#%0d [%s] | DUT=%0b EXP=%0b | rs2=%0h rd_ie=%0h use_rs2=%0b reg_wr=%0b mem_r=%0b md_busy=%0b",
                tx.trans_id, tx.trans_type, tx.dut_fw_2, tx.exp_fw_2,
                tx.inst_24_20, tx.rd_ie, tx.use_rs2, tx.reg_wr, tx.mem_r, tx.md_busy))
        end
        if (!tx.pass_flush_i) begin
            fail_flush_i++;
            `uvm_error("SBD_FAIL", $sformatf("flush_i      MISMATCH | tx#%0d [%s] | DUT=%0b EXP=%0b | %s",
                tx.trans_id, tx.trans_type, tx.dut_flush_i, tx.exp_flush_i, ctx))
        end
    endfunction

    function void report_assert_fail(string aid, string msg, hazard_seq_item tx);
        assert_fail_count++;
        `uvm_error("ASSERT_FAIL", $sformatf(
            "%s: %s | tx#%0d trap=%0b pc_src=%0h md_busy=%0b md_req=%0b mem_r=%0b reg_wr=%0b rd_ie=%0h csr_en=%0b csr_ie=%0b csr_imm=%0b",
            aid, msg, tx.trans_id, tx.trap_flush, tx.pc_src, tx.md_busy, tx.md_req,
            tx.mem_r, tx.reg_wr, tx.rd_ie, tx.csr_enable, tx.csr_enable_ie, tx.csr_imm_sel))
    endfunction

    function void report_phase(uvm_phase phase);
        string result_str = (fail_count == 0 && assert_fail_count == 0) ? "PASSED" : "FAILED";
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
            result_str, total_count, pass_count, fail_count,
            fail_pc_freeze, fail_if_id_flush, fail_if_id_stall,
            fail_id_ie_flush, fail_id_ie_stall, fail_flush_buffer,
            fail_fw_1, fail_fw_2, fail_flush_i, assert_fail_count
        ), UVM_LOW)
    endfunction

endclass : hazard_scoreboard

`endif // HAZARD_SCOREBOARD_SV
