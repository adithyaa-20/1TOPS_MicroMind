`ifndef HAZARD_ASSERTION_SV
`define HAZARD_ASSERTION_SV

// ============================================================
// FILE    : HazardUnit_assertion.sv
// BLOCK   : Hazard Unit
// PURPOSE : SVA module bound to HazardUnit. A01..A17.
//           Failures are reported via uvm_report_error() so they
//           count in uvm_report_server.
//
// RTL priority: flush > md_busy|md_req > load_use > csr_addr_hazard
//               > csr_raw_hazard > stall_d > stall_i > buffer_empty
// Forwarding is gated only by !md_busy.
// ============================================================

`include "header.vh"
`include "uvm_macros.svh"
import uvm_pkg::*;

module hazard_assertions (
    input logic        clk,
    // Inputs
    input logic [4:0]  inst_19_15,
    input logic [4:0]  inst_24_20,
    input logic [4:0]  rd_ie,
    input logic        stall_i,
    input logic        stall_d,
    input logic        reg_wr,
    input logic        mem_r,
    input logic        buffer_empty,
    input logic        use_rs1,
    input logic        use_rs2,
    input logic        md_busy,
    input logic        md_req,
    input logic        trap_flush,
    input logic [2:0]  pc_src,
    input logic        branch_taken,
    input logic        csr_enable,
    input logic        csr_imm_sel,
    input logic [11:0] csr_addr_id,     // NEW
    input logic [11:0] csr_addr_ie,     // NEW
    input logic        csr_enable_ie,   // NEW
    // Outputs
    input logic        pc_freeze,
    input logic        if_id_flush,
    input logic        if_id_stall,
    input logic        id_ie_flush,
    input logic        id_ie_stall,
    input logic        flush_buffer,
    input logic        fw_1,
    input logic        fw_2,
    input logic        flush_i
);

    // ── Helper wires ──────────────────────────────────────────
    wire flush_cond  = (trap_flush || branch_taken ||
                        (pc_src == `PC_TARGET) || (pc_src == `JALR_PC) ||
                        (pc_src == `MRET_PC));
    wire load_use    = (((use_rs1 && (inst_19_15 == rd_ie)) ||
                         (use_rs2 && (inst_24_20 == rd_ie))) &&
                        (rd_ie != 5'b00000) && reg_wr && mem_r);
    wire csr_raw_hazard  = (csr_enable && !csr_imm_sel &&
                            (inst_19_15 == rd_ie) && (rd_ie != 5'b00000) && reg_wr);
    // NEW
    wire csr_addr_hazard = (csr_enable && csr_enable_ie && (csr_addr_id == csr_addr_ie));

    wire no_flush   = !flush_cond;
    wire no_f_md    = !flush_cond && !md_busy && !md_req;
    wire no_f_md_lu = no_f_md && !load_use;
    // guard for stall_d (level 6): flush/md/lu/csr_addr/csr_raw are higher
    wire no_f_md_lu_csr       = no_f_md_lu && !csr_addr_hazard && !csr_raw_hazard;
    // guard for stall_i (level 7)
    wire no_f_md_lu_csr_sd    = no_f_md_lu_csr && !stall_d;
    // guard for buffer_empty (level 8)
    wire no_f_md_lu_csr_sd_si = no_f_md_lu_csr_sd && !stall_i;

    // A01
    property p_a01_flush_if_id_flush;
        @(posedge clk) flush_cond |-> if_id_flush;
    endproperty
    A01_FLUSH_IF_ID_FLUSH: assert property (p_a01_flush_if_id_flush)
        else uvm_report_error("A01", $sformatf(
            "A01 FAIL: flush cond but if_id_flush=0 (trap=%0b pc_src=%0h)", trap_flush, pc_src));

    // A02
    property p_a02_flush_id_ie_flush;
        @(posedge clk) flush_cond |-> id_ie_flush;
    endproperty
    A02_FLUSH_ID_IE_FLUSH: assert property (p_a02_flush_id_ie_flush)
        else uvm_report_error("A02", "A02 FAIL: flush cond but id_ie_flush=0");

    // A03
    property p_a03_flush_buffer;
        @(posedge clk) flush_cond |-> flush_buffer;
    endproperty
    A03_FLUSH_BUFFER: assert property (p_a03_flush_buffer)
        else uvm_report_error("A03", "A03 FAIL: flush cond but flush_buffer=0");

    // A04
    property p_a04_flush_no_stall_freeze;
        @(posedge clk) flush_cond |-> (!pc_freeze && !if_id_stall);
    endproperty
    A04_FLUSH_NO_STALL_FREEZE: assert property (p_a04_flush_no_stall_freeze)
        else uvm_report_error("A04", $sformatf(
            "A04 FAIL: flush with pc_freeze=%0b if_id_stall=%0b", pc_freeze, if_id_stall));

    // A05 (md_busy or md_req)
    property p_a05_mdbusy_stall;
        @(posedge clk) ((md_busy || md_req) && no_flush) |-> (pc_freeze && if_id_stall);
    endproperty
    A05_MDBUSY_STALL: assert property (p_a05_mdbusy_stall)
        else uvm_report_error("A05", $sformatf(
            "A05 FAIL: md busy/req but pc_freeze=%0b if_id_stall=%0b", pc_freeze, if_id_stall));

    // A06
    property p_a06_mdbusy_id_ie_stall;
        @(posedge clk) ((md_busy || md_req) && no_flush) |-> id_ie_stall;
    endproperty
    A06_MDBUSY_ID_IE_STALL: assert property (p_a06_mdbusy_id_ie_stall)
        else uvm_report_error("A06", "A06 FAIL: md busy/req but id_ie_stall=0");

    // A07 (load-use, stall_d low: bubble)  — stall_d high is covered by A07b
    property p_a07_loaduse_all_three;
        @(posedge clk) (load_use && no_f_md && !stall_d) |->
            (pc_freeze && if_id_stall && id_ie_flush && !id_ie_stall);
    endproperty
    A07_LOADUSE_ALL_THREE: assert property (p_a07_loaduse_all_three)
        else uvm_report_error("A07", $sformatf(
            "A07 FAIL: load-use pc_freeze=%0b if_id_stall=%0b id_ie_flush=%0b id_ie_stall=%0b",
            pc_freeze, if_id_stall, id_ie_flush, id_ie_stall));

    // A07b: load-use with stall_d high: hold everything (id_ie_stall=1, no flush)
    property p_a07b_loaduse_stalld_hold;
        @(posedge clk) (load_use && no_f_md && stall_d) |->
            (pc_freeze && if_id_stall && id_ie_stall && !id_ie_flush);
    endproperty
    A07B_LOADUSE_STALLD_HOLD: assert property (p_a07b_loaduse_stalld_hold)
        else uvm_report_error("A07B", "A07B FAIL: load-use with stall_d high but outputs not held");

    // A08
    property p_a08_stalld_id_ie_stall;
        @(posedge clk) (stall_d && no_f_md_lu_csr) |-> id_ie_stall;
    endproperty
    A08_STALLD_ID_IE_STALL: assert property (p_a08_stalld_id_ie_stall)
        else uvm_report_error("A08", "A08 FAIL: stall_d but id_ie_stall=0");

    // A09
    property p_a09_buffer_no_freeze;
        @(posedge clk) (buffer_empty && no_f_md_lu_csr_sd_si) |-> !pc_freeze;
    endproperty
    A09_BUFFER_NO_FREEZE: assert property (p_a09_buffer_no_freeze)
        else uvm_report_error("A09", "A09 FAIL: buffer_empty only but pc_freeze=1");

    // A10
    property p_a10_x0_no_forward;
        @(posedge clk) (rd_ie == 5'b00000) |-> (!fw_1 && !fw_2);
    endproperty
    A10_X0_NO_FORWARD: assert property (p_a10_x0_no_forward)
        else uvm_report_error("A10", $sformatf("A10 FAIL: rd_ie=0 but fw_1=%0b fw_2=%0b", fw_1, fw_2));

    // A11: csr_addr_hazard can legitimately raise id_ie_flush with rd_ie==0
    property p_a11_x0_no_hazard;
        @(posedge clk)
        ((rd_ie == 5'b00000) && !flush_cond && !md_busy && !csr_addr_hazard) |-> !id_ie_flush;
    endproperty
    A11_X0_NO_HAZARD: assert property (p_a11_x0_no_hazard)
        else uvm_report_error("A11", "A11 FAIL: rd_ie=0 but id_ie_flush=1 (no flush/md/csr_addr)");

    // A12
    property p_a12_load_no_forward;
        @(posedge clk) (mem_r && reg_wr) |-> (!fw_1 && !fw_2);
    endproperty
    A12_LOAD_NO_FORWARD: assert property (p_a12_load_no_forward)
        else uvm_report_error("A12", $sformatf(
            "A12 FAIL: load in IE but fw_1=%0b fw_2=%0b", fw_1, fw_2));

    // A13
    wire no_condition = !flush_cond && !md_busy && !md_req && !load_use &&
                        !csr_addr_hazard && !csr_raw_hazard &&
                        !stall_d && !stall_i && !buffer_empty;

    // RTL forwarding is gated ONLY by !md_busy
    wire fwd_possible = !md_busy &&
                        ((((inst_19_15 == rd_ie) && use_rs1) ||
                          ((inst_24_20 == rd_ie) && use_rs2)) &&
                         reg_wr && !mem_r && (rd_ie != 5'b00000));

    property p_a13_default_all_zero;
        @(posedge clk) (no_condition && !fwd_possible) |->
            (!pc_freeze && !if_id_flush && !if_id_stall &&
             !id_ie_flush && !id_ie_stall && !flush_buffer && !fw_1 && !fw_2);
    endproperty
    A13_DEFAULT_ALL_ZERO: assert property (p_a13_default_all_zero)
        else uvm_report_error("A13", "A13 FAIL: no condition but outputs non-zero");

    // A14
    property p_a14_fw1_preconditions;
        @(posedge clk) fw_1 |->
            (use_rs1 && reg_wr && !mem_r && (rd_ie != 5'b00000) && (inst_19_15 == rd_ie));
    endproperty
    A14_FW1_PRECONDITIONS: assert property (p_a14_fw1_preconditions)
        else uvm_report_error("A14", "A14 FAIL: fw_1=1 but preconditions not met");

    // A15
    property p_a15_fw2_preconditions;
        @(posedge clk) fw_2 |->
            (use_rs2 && reg_wr && !mem_r && (rd_ie != 5'b00000) && (inst_24_20 == rd_ie));
    endproperty
    A15_FW2_PRECONDITIONS: assert property (p_a15_fw2_preconditions)
        else uvm_report_error("A15", "A15 FAIL: fw_2=1 but preconditions not met");

    // A16
    property p_a16_csr_raw_hazard;
        @(posedge clk) (csr_raw_hazard && no_f_md_lu) |->
            (if_id_stall && pc_freeze && id_ie_flush);
    endproperty
    A16_CSR_RAW_HAZARD: assert property (p_a16_csr_raw_hazard)
        else uvm_report_error("A16", $sformatf(
            "A16 FAIL: csr_raw_hazard if_id_stall=%0b pc_freeze=%0b id_ie_flush=%0b",
            if_id_stall, pc_freeze, id_ie_flush));

    // A17 (NEW): CSR address hazard
    property p_a17_csr_addr_hazard;
        @(posedge clk) (csr_addr_hazard && no_f_md_lu) |->
            (if_id_stall && pc_freeze && id_ie_flush && !id_ie_stall);
    endproperty
    A17_CSR_ADDR_HAZARD: assert property (p_a17_csr_addr_hazard)
        else uvm_report_error("A17", $sformatf(
            "A17 FAIL: csr_addr_hazard if_id_stall=%0b pc_freeze=%0b id_ie_flush=%0b id_ie_stall=%0b",
            if_id_stall, pc_freeze, id_ie_flush, id_ie_stall));

    // ── COVER PROPERTIES ─────────────────────────────────────
    C01_FLUSH_SEEN:    cover property (@(posedge clk) flush_cond);
    C02_TRAP_SEEN:     cover property (@(posedge clk) trap_flush);
    C03_PCSRC_SEEN:    cover property (@(posedge clk) pc_src != `PC_NEXT_IN);
    C04_MDBUSY_SEEN:   cover property (@(posedge clk) md_busy && !flush_cond);
    C05_LOADUSE_SEEN:  cover property (@(posedge clk) load_use && no_f_md);
    C06_STALLI_SEEN:   cover property (@(posedge clk) stall_i && no_f_md_lu_csr_sd);
    C07_STALLD_SEEN:   cover property (@(posedge clk) stall_d && no_f_md_lu_csr);
    C08_BUFFER_SEEN:   cover property (@(posedge clk) buffer_empty && no_f_md_lu_csr_sd_si);
    C09_FW1_SEEN:      cover property (@(posedge clk) fw_1);
    C10_FW2_SEEN:      cover property (@(posedge clk) fw_2);
    C11_X0_SEEN:       cover property (@(posedge clk) rd_ie == 5'b00000);
    C12_LOAD_NO_FWD:   cover property (@(posedge clk) mem_r && reg_wr);
    C13_IDLE_SEEN:     cover property (@(posedge clk) no_condition && !fwd_possible);
    C14_MD_STALL_OK:   cover property (@(posedge clk) md_busy && no_flush && id_ie_stall);
    C15_CSR_RAW_SEEN:  cover property (@(posedge clk) csr_raw_hazard && no_f_md_lu);
    C16_CSR_IMM_NO_HAZARD: cover property (@(posedge clk)
        csr_enable && csr_imm_sel && (inst_19_15 == rd_ie) &&
        (rd_ie != 5'b00000) && reg_wr && !csr_raw_hazard);
    C17_STALLD_PREEMPTS_STALLI: cover property (@(posedge clk)
        stall_d && stall_i && no_f_md_lu_csr && id_ie_stall);
    // NEW
    C18_CSR_ADDR_SEEN:      cover property (@(posedge clk) csr_addr_hazard && no_f_md_lu);
    C19_CSR_DIFF_ADDR:      cover property (@(posedge clk)
        csr_enable && csr_enable_ie && (csr_addr_id != csr_addr_ie));
    C20_CSR_ADDR_AND_RAW:   cover property (@(posedge clk)
        csr_addr_hazard && csr_raw_hazard && no_f_md_lu);
    C21_MDREQ_ONLY:         cover property (@(posedge clk) md_req && !md_busy && no_flush);
    C22_LU_STALLD_HIGH:     cover property (@(posedge clk) load_use && no_f_md && stall_d);
    C23_LU_STALLD_LOW:      cover property (@(posedge clk) load_use && no_f_md && !stall_d);

endmodule : hazard_assertions

`endif // HAZARD_ASSERTION_SV
