`ifndef HAZARD_SEQ_SV
`define HAZARD_SEQ_SV

// ============================================================
// FILE    : HazardUnit_seq.sv
// BLOCK   : Hazard Unit
// PURPOSE : Complete stimulus library. Every sequence sends >= 20
//           items (default). Priority in RTL:
//   flush > md_busy|md_req > load_use > csr_addr > csr_raw
//         > stall_d > stall_i > buffer_empty
//
//   1       sanity
//   2-16    directed  (+ td16-18 md_req / load-use stall_d split)
//   17-18   random
//   19-23   constrained random
//   24-30   corner
//   31-33   error
//   34-37   stress
//   38-45   CSR hazard
//   46-50   load-use
//   51-54   control priority
//   55-59   forwarding
//   BCov-01..10 branch coverage closure
//   regression
// ============================================================

`include "uvm_macros.svh"
import uvm_pkg::*;

// ---------------- helper macros ----------------
`define HZ_NF  trap_flush == 0; branch_taken == 0; pc_src == `PC_NEXT_IN;
`define HZ_NM  md_busy == 0; md_req == 0;
`define HZ_NS  stall_i == 0; stall_d == 0; buffer_empty == 0;
`define HZ_QUIET_CTRL `HZ_NF `HZ_NM `HZ_NS
`define HZ_NO_CSR csr_enable == 0; csr_enable_ie == 0; csr_imm_sel == 0;

// send N items; soft idle defaults stay on
`define HZ_SEND(LBL, N, CONS) \
    repeat (N) begin \
        tx = hazard_seq_item::type_id::create("tx"); \
        start_item(tx); \
        if (!tx.randomize() with CONS) `uvm_fatal(LBL, "randomize failed") \
        tx.trans_id = tx_id_counter++; tx.trans_type = LBL; \
        finish_item(tx); \
    end

// same, but idle defaults + pc_src legality OFF (full random space)
`define HZ_SEND_FULL(LBL, N, CONS) \
    repeat (N) begin \
        tx = hazard_seq_item::type_id::create("tx"); \
        start_item(tx); \
        tx.c_idle_defaults.constraint_mode(0); \
        tx.c_pc_src_valid.constraint_mode(0); \
        if (!tx.randomize() with CONS) `uvm_fatal(LBL, "randomize failed") \
        tx.trans_id = tx_id_counter++; tx.trans_type = LBL; \
        finish_item(tx); \
    end

// sequence class boilerplate; NTX = default transaction count
`define HZ_SEQ(NAME, NTX, BODY) \
class NAME extends hazard_base_seq; \
    `uvm_object_utils(NAME) \
    function new(string name = `"NAME`"); super.new(name); num_tx = NTX; endfunction \
    task body(); \
        hazard_seq_item tx; \
        BODY \
    endtask \
endclass : NAME

// ============================================================
// BASE SEQUENCE
// ============================================================
class hazard_base_seq extends uvm_sequence #(hazard_seq_item);
    `uvm_object_utils(hazard_base_seq)
    static int unsigned tx_id_counter = 0;
    int unsigned num_tx = 20;
    function new(string name = "hazard_base_seq"); super.new(name); endfunction
endclass : hazard_base_seq

// ============================================================
// 1  SANITY
// ============================================================
`HZ_SEQ(hazard_sanity_seq, 20,
    `HZ_SEND("TS01_SANITY", num_tx, {
        inst_19_15 == 0; inst_24_20 == 0; rd_ie == 0;
        reg_wr == 0; mem_r == 0; use_rs1 == 0; use_rs2 == 0;
        `HZ_QUIET_CTRL `HZ_NO_CSR })
)

// ============================================================
// 2-16  DIRECTED  (+ TD16..TD18)
// ============================================================
`HZ_SEQ(hazard_tcd01_no_hazard_seq, 20,
    `HZ_SEND("TD01_NO_HAZARD", num_tx, {
        reg_wr == 0; mem_r == 0; use_rs1 == 0; use_rs2 == 0;
        `HZ_QUIET_CTRL `HZ_NO_CSR })
)

`HZ_SEQ(hazard_tcd02_trap_flush_seq, 20,
    `HZ_SEND("TD02_TRAP_FLUSH", num_tx, {
        trap_flush == 1; branch_taken == 0; pc_src == `PC_NEXT_IN;
        `HZ_NM `HZ_NS `HZ_NO_CSR })
)

`HZ_SEQ(hazard_tcd03_branch_flush_seq, 20,
    `HZ_SEND("TD03_BRANCH_FLUSH", num_tx, {
        trap_flush == 0; branch_taken == 1; pc_src == `PC_NEXT_IN;
        `HZ_NM `HZ_NS `HZ_NO_CSR })
)

// md_busy stall; md_req random so "busy" and "busy+req" both occur
`HZ_SEQ(hazard_tcd04_mdbusy_seq, 20,
    `HZ_SEND("TD04_MDBUSY", num_tx, {
        md_busy == 1; md_req inside {0,1};
        `HZ_NF `HZ_NS `HZ_NO_CSR })
)

`HZ_SEQ(hazard_tcd05_loaduse_rs1_seq, 20,
    `HZ_SEND("TD05_LOADUSE_RS1", num_tx, {
        use_rs1 == 1; use_rs2 == 0; rd_ie inside {[5'd1:5'd31]}; inst_19_15 == rd_ie;
        mem_r == 1; reg_wr == 1; `HZ_QUIET_CTRL `HZ_NO_CSR })
)

`HZ_SEQ(hazard_tcd06_loaduse_rs2_seq, 20,
    `HZ_SEND("TD06_LOADUSE_RS2", num_tx, {
        use_rs2 == 1; use_rs1 == 0; rd_ie inside {[5'd1:5'd31]}; inst_24_20 == rd_ie;
        mem_r == 1; reg_wr == 1; `HZ_QUIET_CTRL `HZ_NO_CSR })
)

`HZ_SEQ(hazard_tcd07_stalli_seq, 20,
    `HZ_SEND("TD07_STALL_I", num_tx, {
        `HZ_NF `HZ_NM stall_i == 1; stall_d == 0; buffer_empty == 0;
        mem_r == 0; reg_wr == 0; `HZ_NO_CSR })
)

`HZ_SEQ(hazard_tcd08_stalld_seq, 20,
    `HZ_SEND("TD08_STALL_D", num_tx, {
        `HZ_NF `HZ_NM stall_d == 1; stall_i == 0; buffer_empty == 0;
        mem_r == 0; reg_wr == 0; `HZ_NO_CSR })
)

// buffer_empty alone: if_id_stall and id_ie_stall assert, pc_freeze stays 0
`HZ_SEQ(hazard_tcd09_buffer_seq, 20,
    `HZ_SEND("TD09_BUFFER_EMPTY", num_tx, {
        `HZ_NF `HZ_NM stall_i == 0; stall_d == 0; buffer_empty == 1;
        mem_r == 0; reg_wr == 0; `HZ_NO_CSR })
)

`HZ_SEQ(hazard_tcd10_fw1_seq, 20,
    `HZ_SEND("TD10_FW1", num_tx, {
        use_rs1 == 1; rd_ie inside {[5'd1:5'd31]}; inst_19_15 == rd_ie;
        reg_wr == 1; mem_r == 0; `HZ_QUIET_CTRL `HZ_NO_CSR })
)

`HZ_SEQ(hazard_tcd11_fw2_seq, 20,
    `HZ_SEND("TD11_FW2", num_tx, {
        use_rs2 == 1; rd_ie inside {[5'd1:5'd31]}; inst_24_20 == rd_ie;
        reg_wr == 1; mem_r == 0; `HZ_QUIET_CTRL `HZ_NO_CSR })
)

`HZ_SEQ(hazard_tcd12_fw_both_seq, 20,
    `HZ_SEND("TD12_FW_BOTH", num_tx, {
        use_rs1 == 1; use_rs2 == 1; rd_ie inside {[5'd1:5'd31]};
        inst_19_15 == rd_ie; inst_24_20 == rd_ie;
        reg_wr == 1; mem_r == 0; `HZ_QUIET_CTRL `HZ_NO_CSR })
)

`HZ_SEQ(hazard_tcd13_x0_no_hazard_seq, 20,
    `HZ_SEND("TD13_X0_NO_HAZARD", num_tx, {
        rd_ie == 0; use_rs1 == 1; inst_19_15 == 0; mem_r == 1; reg_wr == 1;
        `HZ_QUIET_CTRL `HZ_NO_CSR })
)

`HZ_SEQ(hazard_tcd14_x0_no_fwd_seq, 20,
    `HZ_SEND("TD14_X0_NO_FWD", num_tx, {
        rd_ie == 0; use_rs1 == 1; inst_19_15 == 0; reg_wr == 1; mem_r == 0;
        `HZ_QUIET_CTRL `HZ_NO_CSR })
)

`HZ_SEQ(hazard_tcd15_no_fwd_load_seq, 20,
    `HZ_SEND("TD15_NO_FWD_ON_LOAD", num_tx, {
        mem_r == 1; reg_wr == 1; rd_ie inside {[5'd1:5'd31]};
        use_rs1 == 1; inst_19_15 == rd_ie; `HZ_QUIET_CTRL `HZ_NO_CSR })
)

// md_req asserted, md_busy not yet (early-request cycle)
`HZ_SEQ(hazard_tcd16_mdreq_seq, 20,
    `HZ_SEND("TD16_MDREQ_ONLY", num_tx, {
        md_req == 1; md_busy == 0; `HZ_NF `HZ_NS mem_r == 0; reg_wr == 0; `HZ_NO_CSR })
)

// load-use with stall_d held: id_ie_stall must assert
`HZ_SEQ(hazard_tcd17_loaduse_stalld_seq, 20,
    `HZ_SEND("TD17_LOADUSE_STALLD_HELD", num_tx, {
        mem_r == 1; reg_wr == 1; rd_ie inside {[5'd1:5'd31]};
        use_rs1 == 1; inst_19_15 == rd_ie; use_rs2 == 0; stall_d == 1;
        `HZ_NF `HZ_NM stall_i == 0; buffer_empty == 0; `HZ_NO_CSR })
)

// load-use with stall_d dropped: retire into bubble (id_ie_stall=0, id_ie_flush=1)
`HZ_SEQ(hazard_tcd18_loaduse_stalld_drop_seq, 20,
    `HZ_SEND("TD18_LOADUSE_STALLD_DROP", num_tx, {
        mem_r == 1; reg_wr == 1; rd_ie inside {[5'd1:5'd31]};
        use_rs1 == 1; inst_19_15 == rd_ie; use_rs2 == 0; stall_d == 0;
        `HZ_NF `HZ_NM stall_i == 0; buffer_empty == 0; `HZ_NO_CSR })
)

// ============================================================
// 17-18  RANDOM (everything random incl. md_req / CSR inputs)
// ============================================================
`HZ_SEQ(hazard_tcr01_full_random_seq, 10000,
    `HZ_SEND_FULL("TR01_FULL_RAND", num_tx, { })
)

`HZ_SEQ(hazard_tcr02_pcsrc_sweep_seq, 1000,
    `HZ_SEND_FULL("TR02_PCSRC_SWEEP", num_tx, { trap_flush == 0; })
)

// ============================================================
// 19-23  CONSTRAINED RANDOM
// ============================================================
`HZ_SEQ(hazard_tccr01_weighted_flush_seq, 2000,
    int flush_target = num_tx * 30 / 100;
    for (int i = 0; i < num_tx; i++) begin
        if (i < flush_target)
            `HZ_SEND_FULL("TCR01_WEIGHTED_FLUSH", 1, { trap_flush == 1; })
        else
            `HZ_SEND_FULL("TCR01_WEIGHTED_FLUSH", 1, {
                pc_src inside {3'b000, 3'b001, 3'b010, 3'b100}; })
    end
)

`HZ_SEQ(hazard_tccr02_loaduse_stress_seq, 500,
    `HZ_SEND("TCR02_LOADUSE_STRESS", num_tx, {
        mem_r == 1; reg_wr == 1; rd_ie inside {[5'd1:5'd31]};
        use_rs1 == 1; inst_19_15 == rd_ie; `HZ_QUIET_CTRL `HZ_NO_CSR })
)

`HZ_SEQ(hazard_tccr03_fwd_no_load_seq, 500,
    `HZ_SEND("TCR03_FWD_NO_LOAD", num_tx, {
        mem_r == 0; reg_wr == 1; rd_ie inside {[5'd1:5'd31]};
        use_rs1 == 1; inst_19_15 == rd_ie; `HZ_QUIET_CTRL `HZ_NO_CSR })
)

// stall_i + stall_d together for 40%: stall_d must win
`HZ_SEQ(hazard_tccr04_sim_stalls_seq, 500,
    int both_target = num_tx * 40 / 100;
    for (int i = 0; i < num_tx; i++) begin
        if (i < both_target)
            `HZ_SEND("TCR04_SIM_STALLS", 1, {
                stall_i == 1; stall_d == 1; `HZ_NF `HZ_NM
                mem_r == 0; reg_wr == 0; buffer_empty == 0; `HZ_NO_CSR })
        else
            `HZ_SEND("TCR04_SIM_STALLS", 1, {
                `HZ_NF `HZ_NM mem_r == 0; reg_wr == 0; `HZ_NO_CSR })
    end
)

// md_busy or md_req together with a load-use: MD must win
`HZ_SEQ(hazard_tccr05_mdbusy_loaduse_seq, 200,
    `HZ_SEND("TCR05_MD_LOADUSE", num_tx, {
        md_busy inside {0,1}; md_req inside {0,1}; (md_busy || md_req);
        mem_r == 1; reg_wr == 1; rd_ie inside {[5'd1:5'd31]};
        use_rs1 == 1; inst_19_15 == rd_ie; `HZ_NF `HZ_NS `HZ_NO_CSR })
)

// ============================================================
// 24-30  CORNER
// ============================================================
`HZ_SEQ(hazard_tccc01_allzero_seq, 20,
    `HZ_SEND("TCC01_ALL_ZERO", num_tx, {
        inst_19_15 == 0; inst_24_20 == 0; rd_ie == 0; reg_wr == 0; mem_r == 0;
        use_rs1 == 0; use_rs2 == 0; csr_addr_id == 0; csr_addr_ie == 0;
        `HZ_QUIET_CTRL `HZ_NO_CSR })
)

// every control input asserted: flush must win
`HZ_SEQ(hazard_tccc02_allctrl_one_seq, 20,
    `HZ_SEND("TCC02_ALL_CTRL_ONE", num_tx, {
        trap_flush == 1; branch_taken == 1; pc_src == `PC_NEXT_IN;
        md_busy == 1; md_req == 1; stall_i == 1; stall_d == 1; buffer_empty == 1;
        mem_r == 1; reg_wr == 1; rd_ie inside {[5'd1:5'd31]};
        use_rs1 == 1; inst_19_15 == rd_ie;
        csr_enable == 1; csr_enable_ie == 1; csr_addr_id == csr_addr_ie; csr_imm_sel == 0; })
)

`HZ_SEQ(hazard_tccc03_rd_ie_max_seq, 20,
    `HZ_SEND("TCC03_RD_IE_MAX_LOADUSE", num_tx, {
        rd_ie == 5'b11111; use_rs1 == 1; inst_19_15 == 5'b11111;
        mem_r == 1; reg_wr == 1; `HZ_QUIET_CTRL `HZ_NO_CSR })
    `HZ_SEND("TCC03_RD_IE_MAX_FWD", num_tx, {
        rd_ie == 5'b11111; use_rs1 == 1; inst_19_15 == 5'b11111;
        mem_r == 0; reg_wr == 1; `HZ_QUIET_CTRL `HZ_NO_CSR })
)

`HZ_SEQ(hazard_tccc04_both_rs_match_seq, 20,
    `HZ_SEND("TCC04_BOTH_RS_MATCH", num_tx, {
        rd_ie inside {[5'd1:5'd31]}; inst_19_15 == rd_ie; inst_24_20 == rd_ie;
        use_rs1 == 1; use_rs2 == 1; reg_wr == 1; mem_r == 0;
        `HZ_QUIET_CTRL `HZ_NO_CSR })
)

`HZ_SEQ(hazard_tccc05_trap_mdbusy_seq, 20,
    `HZ_SEND("TCC05_TRAP_MDBUSY", num_tx, {
        trap_flush == 1; md_busy == 1; md_req inside {0,1}; branch_taken == 0;
        pc_src == `PC_NEXT_IN; `HZ_NS `HZ_NO_CSR })
)

// buffer_empty + stall_d: stall_d wins
`HZ_SEQ(hazard_tccc06_buf_stalld_seq, 20,
    `HZ_SEND("TCC06_BUF_STALLD", num_tx, {
        buffer_empty == 1; stall_d == 1; stall_i == 0; mem_r == 0; reg_wr == 0;
        `HZ_NF `HZ_NM `HZ_NO_CSR })
)

`HZ_SEQ(hazard_tccc07_pcsrc_sweep_seq, 24,
    `HZ_SEND("TCC07_BRANCH_TAKEN", num_tx, {
        trap_flush == 0; branch_taken == 1; `HZ_NM `HZ_NS `HZ_NO_CSR })
    for (int pcs = 0; pcs < num_tx; pcs++)
        `HZ_SEND_FULL("TCC07_PCSRC_SWEEP", 1, {
            trap_flush == 0; branch_taken == 0; pc_src == pcs[2:0];
            `HZ_NM `HZ_NS `HZ_NO_CSR })
)

// ============================================================
// 31-33  ERROR / ILLEGAL
// ============================================================
// pc_src 0..7 (4..7 are NOT flush sources in the RTL)
`HZ_SEQ(hazard_tce01_undef_pcsrc_seq, 24,
    for (int pcs = 0; pcs < num_tx; pcs++)
        `HZ_SEND_FULL("TE01_PCSRC_SWEEP", 1, {
            trap_flush == 0; branch_taken == 0; pc_src == pcs[2:0];
            `HZ_NM `HZ_NS mem_r == 0; reg_wr == 0; `HZ_NO_CSR })
)

`HZ_SEQ(hazard_tce02_x_rd_ie_seq, 40,
    `HZ_SEND("TE02_RD_IE_SWEEP", num_tx, { `HZ_QUIET_CTRL `HZ_NO_CSR })
)

`HZ_SEQ(hazard_tce03_regwr0_no_fwd_seq, 20,
    `HZ_SEND("TE03_REGWR0_NO_FWD", num_tx, {
        use_rs1 == 1; rd_ie inside {[5'd1:5'd31]}; inst_19_15 == rd_ie;
        reg_wr == 0; mem_r == 0; `HZ_QUIET_CTRL `HZ_NO_CSR })
)

// ============================================================
// 34-37  STRESS
// ============================================================
`HZ_SEQ(hazard_tcst01_b2b_loaduse_seq, 500,
    for (int i = 0; i < num_tx; i++) begin
        if (i % 2 == 0)
            `HZ_SEND("TST01_B2B_LOADUSE", 1, {
                mem_r == 1; reg_wr == 1; rd_ie inside {[5'd1:5'd15]};
                use_rs1 == 1; inst_19_15 == rd_ie; `HZ_QUIET_CTRL `HZ_NO_CSR })
        else
            `HZ_SEND("TST01_B2B_LOADUSE", 1, {
                mem_r == 0; reg_wr == 0; `HZ_QUIET_CTRL `HZ_NO_CSR })
    end
)

`HZ_SEQ(hazard_tcst02_rapid_flush_seq, 200,
    for (int i = 0; i < num_tx; i++)
        `HZ_SEND("TST02_RAPID_FLUSH", 1, {
            trap_flush == (i % 2); branch_taken == 0; pc_src == `PC_NEXT_IN;
            `HZ_NM `HZ_NS `HZ_NO_CSR })
)

`HZ_SEQ(hazard_tcst03_fwd_every_cycle_seq, 300,
    `HZ_SEND("TST03_FWD_EVERY", num_tx, {
        reg_wr == 1; mem_r == 0; rd_ie inside {[5'd1:5'd31]};
        use_rs1 == 1; inst_19_15 == rd_ie; `HZ_QUIET_CTRL `HZ_NO_CSR })
)

`HZ_SEQ(hazard_tcst04_max_random_seq, 100000,
    `HZ_SEND_FULL("TST04_MAX_RAND", num_tx, { })
)

// ============================================================
// 38-45  CSR HAZARD  (csr_addr_hazard level)
// ============================================================
// 38: same CSR address, ID reads while IE writes -> stall (GPR path disabled)
`HZ_SEQ(hazard_csr_same_addr_raw_seq, 40,
    `HZ_SEND("CSR_SAME_ADDR_RAW", num_tx, {
        csr_enable == 1; csr_enable_ie == 1; csr_addr_id == csr_addr_ie;
        csr_imm_sel inside {0,1}; reg_wr == 0; mem_r == 0; use_rs1 == 0; use_rs2 == 0;
        `HZ_QUIET_CTRL })
)

// 39: write-after-write (csrrwi x0,...): imm source, rd=x0, same address
`HZ_SEQ(hazard_csr_same_addr_waw_seq, 40,
    `HZ_SEND("CSR_SAME_ADDR_WAW", num_tx, {
        csr_enable == 1; csr_enable_ie == 1; csr_addr_id == csr_addr_ie;
        csr_imm_sel == 1; rd_ie == 0; reg_wr inside {0,1}; mem_r == 0;
        use_rs1 == 0; use_rs2 == 0; `HZ_QUIET_CTRL })
)

// 40: both CSR ops, different addresses -> no address hazard
`HZ_SEQ(hazard_csr_different_addr_seq, 40,
    `HZ_SEND("CSR_DIFF_ADDR", num_tx, {
        csr_enable == 1; csr_enable_ie == 1; csr_addr_id != csr_addr_ie;
        csr_imm_sel == 1; reg_wr == 0; mem_r == 0; use_rs1 == 0; use_rs2 == 0;
        `HZ_QUIET_CTRL })
)

// 41: IE instruction is / is not a CSR writer (alternates), same address
`HZ_SEQ(hazard_csr_ie_write_enable_seq, 40,
    for (int i = 0; i < num_tx; i++)
        `HZ_SEND("CSR_IE_WRITE_EN", 1, {
            csr_enable == 1; csr_enable_ie == (i % 2); csr_addr_id == csr_addr_ie;
            csr_imm_sel == 1; reg_wr == 0; mem_r == 0; use_rs1 == 0; use_rs2 == 0;
            `HZ_QUIET_CTRL })
)

// 42: ID instruction is / is not a CSR op (alternates), IE is a CSR writer, same address
`HZ_SEQ(hazard_csr_id_enable_seq, 40,
    for (int i = 0; i < num_tx; i++)
        `HZ_SEND("CSR_ID_EN", 1, {
            csr_enable == (i % 2); csr_enable_ie == 1; csr_addr_id == csr_addr_ie;
            csr_imm_sel == 1; reg_wr == 0; mem_r == 0; use_rs1 == 0; use_rs2 == 0;
            `HZ_QUIET_CTRL })
)

// 43: GPR csr_raw alone (even i), csr_raw + address hazard together (odd i)
`HZ_SEQ(hazard_csr_raw_gpr_overlap_seq, 40,
    for (int i = 0; i < num_tx; i++)
        `HZ_SEND("CSR_RAW_GPR_OVERLAP", 1, {
            csr_enable == 1; csr_imm_sel == 0; reg_wr == 1; mem_r == 0;
            rd_ie inside {[5'd1:5'd31]}; inst_19_15 == rd_ie; use_rs1 == 0; use_rs2 == 0;
            csr_enable_ie == (i % 2);
            ((i % 2) == 1) -> (csr_addr_id == csr_addr_ie);
            `HZ_QUIET_CTRL })
)

// 44: zimm source with rs1==rd_ie: GPR hazard must NOT fire
`HZ_SEQ(hazard_csr_imm_gpr_hazard_seq, 40,
    `HZ_SEND("CSR_IMM_GPR", num_tx, {
        csr_enable == 1; csr_imm_sel == 1; reg_wr == 1; mem_r == 0;
        rd_ie inside {[5'd1:5'd31]}; inst_19_15 == rd_ie; use_rs1 == 0; use_rs2 == 0;
        csr_enable_ie == 0; `HZ_QUIET_CTRL })
)

// 45: hazard -> IE drained (same addr, ie=0) -> different addr, 3-cycle pattern
`HZ_SEQ(hazard_csr_release_after_commit_seq, 60,
    for (int i = 0; i < num_tx; i++)
        `HZ_SEND("CSR_RELEASE", 1, {
            csr_enable == 1; csr_imm_sel == 1; reg_wr == 0; mem_r == 0;
            use_rs1 == 0; use_rs2 == 0;
            ((i % 3) == 0) -> (csr_enable_ie == 1 && csr_addr_id == csr_addr_ie);
            ((i % 3) == 1) -> (csr_enable_ie == 0 && csr_addr_id == csr_addr_ie);
            ((i % 3) == 2) -> (csr_enable_ie == 1 && csr_addr_id != csr_addr_ie);
            `HZ_QUIET_CTRL })
)

// ============================================================
// 46-50  LOAD-USE
// ============================================================
`HZ_SEQ(hazard_loaduse_stall_d_high_seq, 40,
    `HZ_SEND("LU_STALLD_HIGH", num_tx, {
        mem_r == 1; reg_wr == 1; rd_ie inside {[5'd1:5'd31]};
        use_rs1 == 1; inst_19_15 == rd_ie; use_rs2 inside {0,1};
        stall_d == 1; stall_i inside {0,1}; buffer_empty inside {0,1};
        `HZ_NF `HZ_NM `HZ_NO_CSR })
)

`HZ_SEQ(hazard_loaduse_stall_d_low_seq, 40,
    `HZ_SEND("LU_STALLD_LOW", num_tx, {
        mem_r == 1; reg_wr == 1; rd_ie inside {[5'd1:5'd31]};
        use_rs1 == 1; inst_19_15 == rd_ie; use_rs2 inside {0,1};
        stall_d == 0; stall_i inside {0,1}; buffer_empty inside {0,1};
        `HZ_NF `HZ_NM `HZ_NO_CSR })
)

// rs1-only / rs2-only / both, stall_d random
`HZ_SEQ(hazard_loaduse_rs1_rs2_seq, 45,
    for (int i = 0; i < num_tx; i++)
        `HZ_SEND("LU_RS1_RS2", 1, {
            mem_r == 1; reg_wr == 1; rd_ie inside {[5'd1:5'd31]};
            ((i % 3) == 0) -> (use_rs1 == 1 && inst_19_15 == rd_ie && use_rs2 == 0);
            ((i % 3) == 1) -> (use_rs2 == 1 && inst_24_20 == rd_ie && use_rs1 == 0);
            ((i % 3) == 2) -> (use_rs1 == 1 && use_rs2 == 1 && inst_19_15 == rd_ie && inst_24_20 == rd_ie);
            stall_d inside {0,1}; stall_i == 0; buffer_empty == 0;
            `HZ_NF `HZ_NM `HZ_NO_CSR })
)

// match but reg_wr=0 -> no load-use
`HZ_SEQ(hazard_loaduse_no_regwr_seq, 40,
    `HZ_SEND("LU_NO_REGWR", num_tx, {
        mem_r == 1; reg_wr == 0; rd_ie inside {[5'd1:5'd31]};
        use_rs1 == 1; inst_19_15 == rd_ie; stall_d == 0;
        stall_i == 0; buffer_empty == 0; `HZ_NF `HZ_NM `HZ_NO_CSR })
)

// match but mem_r=0 -> forwarding, no load-use
`HZ_SEQ(hazard_loaduse_no_mem_read_seq, 40,
    `HZ_SEND("LU_NO_MEMR", num_tx, {
        mem_r == 0; reg_wr == 1; rd_ie inside {[5'd1:5'd31]};
        use_rs1 == 1; inst_19_15 == rd_ie; `HZ_QUIET_CTRL `HZ_NO_CSR })
)

// ============================================================
// 51-54  CONTROL PRIORITY
// ============================================================
// branch + md_busy/md_req: flush wins
`HZ_SEQ(hazard_branch_mdbusy_priority_seq, 40,
    `HZ_SEND("PRIO_BRANCH_MD", num_tx, {
        branch_taken == 1; trap_flush == 0; pc_src == `PC_NEXT_IN;
        md_busy inside {0,1}; md_req inside {0,1}; (md_busy || md_req);
        stall_i inside {0,1}; stall_d inside {0,1}; buffer_empty inside {0,1}; `HZ_NO_CSR })
)

// trap + load-use: flush wins
`HZ_SEQ(hazard_trap_loaduse_priority_seq, 40,
    `HZ_SEND("PRIO_TRAP_LU", num_tx, {
        trap_flush == 1; branch_taken == 0; pc_src == `PC_NEXT_IN;
        mem_r == 1; reg_wr == 1; rd_ie inside {[5'd1:5'd31]};
        use_rs1 == 1; inst_19_15 == rd_ie;
        `HZ_NM stall_d inside {0,1}; stall_i == 0; buffer_empty == 0; `HZ_NO_CSR })
)

// pc_src 0..7 with trap/branch off: only TARGET(1)/JALR(2)/MRET(3) flush; 4..7 do not
`HZ_SEQ(hazard_pcsrc_flush_seq, 48,
    for (int pcs = 0; pcs < num_tx; pcs++)
        `HZ_SEND_FULL("PCSRC_FLUSH", 1, {
            trap_flush == 0; branch_taken == 0; pc_src == pcs[2:0];
            `HZ_NM `HZ_NS `HZ_NO_CSR })
)

// each flush cause (trap / branch / pc_src / all three) over a fully random background
`HZ_SEQ(hazard_control_flush_outputs_seq, 80,
    for (int i = 0; i < num_tx; i++)
        `HZ_SEND_FULL("CTRL_FLUSH_OUT", 1, {
            ((i % 4) == 0) -> (trap_flush == 1);
            ((i % 4) == 1) -> (branch_taken == 1);
            ((i % 4) == 2) -> (pc_src inside {`PC_TARGET, `JALR_PC, `MRET_PC});
            ((i % 4) == 3) -> (trap_flush == 1 && branch_taken == 1 && pc_src == `MRET_PC); })
)

// ============================================================
// 55-59  FORWARDING
// ============================================================
// md_busy gates forwarding: even i fw fires, odd i fw off
`HZ_SEQ(hazard_fwd_md_busy_seq, 40,
    for (int i = 0; i < num_tx; i++)
        `HZ_SEND("FWD_MD_BUSY", 1, {
            md_busy == (i % 2); md_req == 0;
            reg_wr == 1; mem_r == 0; rd_ie inside {[5'd1:5'd31]};
            use_rs1 == 1; use_rs2 == 1; inst_19_15 == rd_ie; inst_24_20 == rd_ie;
            `HZ_NF `HZ_NS `HZ_NO_CSR })
)

// all four use_rs1/use_rs2 combinations
`HZ_SEQ(hazard_fwd_use_rs_disable_seq, 40,
    for (int i = 0; i < num_tx; i++)
        `HZ_SEND("FWD_USE_RS", 1, {
            use_rs1 == (i % 2); use_rs2 == ((i / 2) % 2);
            reg_wr == 1; mem_r == 0; rd_ie inside {[5'd1:5'd31]};
            inst_19_15 == rd_ie; inst_24_20 == rd_ie; `HZ_QUIET_CTRL `HZ_NO_CSR })
)

// mem_r alternates: 1 -> load-use hazard, no forward ; 0 -> forward
`HZ_SEQ(hazard_fwd_mem_read_seq, 40,
    for (int i = 0; i < num_tx; i++)
        `HZ_SEND("FWD_MEM_READ", 1, {
            mem_r == (i % 2); reg_wr == 1; rd_ie inside {[5'd1:5'd31]};
            use_rs1 == 1; use_rs2 == 1; inst_19_15 == rd_ie; inst_24_20 == rd_ie;
            `HZ_QUIET_CTRL `HZ_NO_CSR })
)

`HZ_SEQ(hazard_fwd_regwr_disable_seq, 40,
    for (int i = 0; i < num_tx; i++)
        `HZ_SEND("FWD_REGWR", 1, {
            reg_wr == (i % 2); mem_r == 0; rd_ie inside {[5'd1:5'd31]};
            use_rs1 == 1; use_rs2 == 1; inst_19_15 == rd_ie; inst_24_20 == rd_ie;
            `HZ_QUIET_CTRL `HZ_NO_CSR })
)

// rd_ie == x0: never forwards, even with matching sources
`HZ_SEQ(hazard_fwd_x0_seq, 40,
    `HZ_SEND("FWD_X0", num_tx, {
        rd_ie == 0; inst_19_15 == 0; inst_24_20 == 0;
        use_rs1 inside {0,1}; use_rs2 inside {0,1};
        reg_wr inside {0,1}; mem_r inside {0,1};
        `HZ_QUIET_CTRL `HZ_NO_CSR })
)

// ============================================================
// BCov-01 — every priority level in isolation
// ============================================================
`HZ_SEQ(hazard_bcov01_priority_isolation_seq, 20,
    `HZ_SEND("BCOV01_B1T_FLUSH", num_tx, {
        trap_flush == 1; branch_taken == 0; pc_src == `PC_NEXT_IN; `HZ_NM `HZ_NS
        mem_r == 0; reg_wr == 0; use_rs1 == 0; use_rs2 == 0; })
    `HZ_SEND("BCOV01_B2T_MD", num_tx, {
        `HZ_NF md_busy == 1; md_req == 0; `HZ_NS mem_r == 0; reg_wr == 0; })
    `HZ_SEND("BCOV01_B3T_RS1", num_tx, {
        `HZ_NF `HZ_NM mem_r == 1; reg_wr == 1; rd_ie inside {[5'd1:5'd15]};
        use_rs1 == 1; inst_19_15 == rd_ie; use_rs2 == 0; `HZ_NS })
    `HZ_SEND("BCOV01_B3T_RS2", num_tx, {
        `HZ_NF `HZ_NM mem_r == 1; reg_wr == 1; rd_ie inside {[5'd16:5'd31]};
        use_rs2 == 1; inst_24_20 == rd_ie; use_rs1 == 0; `HZ_NS })
    `HZ_SEND("BCOV01_B3T_BOTH", num_tx, {
        `HZ_NF `HZ_NM mem_r == 1; reg_wr == 1; rd_ie inside {[5'd1:5'd15]};
        use_rs1 == 1; use_rs2 == 1; inst_19_15 == rd_ie; inst_24_20 == rd_ie; `HZ_NS })
    `HZ_SEND("BCOV01_STALLD", num_tx, {
        `HZ_NF `HZ_NM mem_r == 0; reg_wr == 0; use_rs1 == 0; use_rs2 == 0;
        csr_enable == 0; stall_d == 1; stall_i == 0; buffer_empty == 0; })
    `HZ_SEND("BCOV01_STALLI", num_tx, {
        `HZ_NF `HZ_NM mem_r == 0; reg_wr == 0; use_rs1 == 0; use_rs2 == 0;
        csr_enable == 0; stall_d == 0; stall_i == 1; buffer_empty == 0; })
    `HZ_SEND("BCOV01_BUF", num_tx, {
        `HZ_NF `HZ_NM mem_r == 0; reg_wr == 0; use_rs1 == 0; use_rs2 == 0;
        csr_enable == 0; stall_i == 0; stall_d == 0; buffer_empty == 1; })
    `HZ_SEND("BCOV01_IDLE", num_tx, {
        `HZ_QUIET_CTRL mem_r == 0; reg_wr == 0; use_rs1 == 0; use_rs2 == 0; csr_enable == 0; })
)

// ============================================================
// BCov-02 — higher priority preempts each lower level
// ============================================================
`HZ_SEQ(hazard_bcov02_preemption_seq, 20,
    `HZ_SEND("BCOV02_FLUSH_PREEMPTS_MD", num_tx, {
        trap_flush == 1; md_busy == 1; branch_taken == 0; pc_src == `PC_NEXT_IN;
        `HZ_NS mem_r == 0; reg_wr == 0; })
    `HZ_SEND("BCOV02_FLUSH_PREEMPTS_LU", num_tx, {
        trap_flush == 1; branch_taken == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
        mem_r == 1; reg_wr == 1; rd_ie inside {[5'd1:5'd15]};
        use_rs1 == 1; inst_19_15 == rd_ie; `HZ_NS })
    `HZ_SEND("BCOV02_FLUSH_PREEMPTS_SI", num_tx, {
        trap_flush == 1; stall_i == 1; branch_taken == 0; pc_src == `PC_NEXT_IN;
        md_busy == 0; mem_r == 0; reg_wr == 0; stall_d == 0; buffer_empty == 0; })
    `HZ_SEND("BCOV02_FLUSH_PREEMPTS_SD", num_tx, {
        trap_flush == 1; stall_d == 1; branch_taken == 0; pc_src == `PC_NEXT_IN;
        md_busy == 0; mem_r == 0; reg_wr == 0; stall_i == 0; buffer_empty == 0; })
    `HZ_SEND("BCOV02_FLUSH_PREEMPTS_BUF", num_tx, {
        trap_flush == 1; buffer_empty == 1; branch_taken == 0; pc_src == `PC_NEXT_IN;
        md_busy == 0; mem_r == 0; reg_wr == 0; stall_i == 0; stall_d == 0; })
    `HZ_SEND("BCOV02_MD_PREEMPTS_LU", num_tx, {
        `HZ_NF md_busy == 1; mem_r == 1; reg_wr == 1; rd_ie inside {[5'd1:5'd15]};
        use_rs1 == 1; inst_19_15 == rd_ie; `HZ_NS })
    `HZ_SEND("BCOV02_MD_PREEMPTS_SI", num_tx, {
        `HZ_NF md_busy == 1; stall_i == 1; mem_r == 0; reg_wr == 0;
        stall_d == 0; buffer_empty == 0; })
    `HZ_SEND("BCOV02_MD_PREEMPTS_SD", num_tx, {
        `HZ_NF md_busy == 1; stall_d == 1; mem_r == 0; reg_wr == 0;
        stall_i == 0; buffer_empty == 0; })
    `HZ_SEND("BCOV02_MD_PREEMPTS_BUF", num_tx, {
        `HZ_NF md_busy == 1; buffer_empty == 1; mem_r == 0; reg_wr == 0;
        stall_i == 0; stall_d == 0; })
    `HZ_SEND("BCOV02_LU_PREEMPTS_SI", num_tx, {
        `HZ_NF `HZ_NM mem_r == 1; reg_wr == 1; rd_ie inside {[5'd1:5'd15]};
        use_rs1 == 1; inst_19_15 == rd_ie; stall_i == 1; stall_d == 0; buffer_empty == 0; })
    `HZ_SEND("BCOV02_LU_PREEMPTS_SD", num_tx, {
        `HZ_NF `HZ_NM mem_r == 1; reg_wr == 1; rd_ie inside {[5'd1:5'd15]};
        use_rs1 == 1; inst_19_15 == rd_ie; stall_i == 0; stall_d == 1; buffer_empty == 0; })
    `HZ_SEND("BCOV02_LU_PREEMPTS_BUF", num_tx, {
        `HZ_NF `HZ_NM mem_r == 1; reg_wr == 1; rd_ie inside {[5'd1:5'd15]};
        use_rs1 == 1; inst_19_15 == rd_ie; stall_i == 0; stall_d == 0; buffer_empty == 1; })
    `HZ_SEND("BCOV02_SD_PREEMPTS_SI", num_tx, {
        `HZ_NF `HZ_NM mem_r == 0; reg_wr == 0; use_rs1 == 0; use_rs2 == 0; csr_enable == 0;
        stall_d == 1; stall_i == 1; buffer_empty == 0; })
    `HZ_SEND("BCOV02_SD_PREEMPTS_BUF", num_tx, {
        `HZ_NF `HZ_NM mem_r == 0; reg_wr == 0; use_rs1 == 0; use_rs2 == 0; csr_enable == 0;
        stall_d == 1; stall_i == 0; buffer_empty == 1; })
    `HZ_SEND("BCOV02_SI_PREEMPTS_BUF", num_tx, {
        `HZ_NF `HZ_NM mem_r == 0; reg_wr == 0; use_rs1 == 0; use_rs2 == 0; csr_enable == 0;
        stall_d == 0; stall_i == 1; buffer_empty == 1; })
)

// ============================================================
// BCov-03 — load-use sub-expression arms
// ============================================================
`HZ_SEQ(hazard_bcov03_loaduse_subexpr_seq, 20,
    `HZ_SEND("BCOV03_LU_RS1_ONLY", num_tx, {
        `HZ_NF `HZ_NM mem_r == 1; reg_wr == 1; rd_ie inside {[5'd1:5'd15]};
        use_rs1 == 1; inst_19_15 == rd_ie; use_rs2 == 1; inst_24_20 != rd_ie; `HZ_NS })
    `HZ_SEND("BCOV03_LU_RS2_ONLY", num_tx, {
        `HZ_NF `HZ_NM mem_r == 1; reg_wr == 1; rd_ie inside {[5'd16:5'd31]};
        use_rs2 == 1; inst_24_20 == rd_ie; use_rs1 == 1; inst_19_15 != rd_ie; `HZ_NS })
    `HZ_SEND("BCOV03_LU_BOTH_RS", num_tx, {
        `HZ_NF `HZ_NM mem_r == 1; reg_wr == 1; rd_ie inside {[5'd1:5'd15]};
        use_rs1 == 1; use_rs2 == 1; inst_19_15 == rd_ie; inst_24_20 == rd_ie; `HZ_NS })
    `HZ_SEND("BCOV03_LU_NO_MATCH", num_tx, {
        `HZ_NF `HZ_NM mem_r == 1; reg_wr == 1; rd_ie inside {[5'd1:5'd15]};
        use_rs1 == 1; inst_19_15 != rd_ie; use_rs2 == 1; inst_24_20 != rd_ie; `HZ_NS })
    `HZ_SEND("BCOV03_LU_USE_ZERO", num_tx, {
        `HZ_NF `HZ_NM mem_r == 1; reg_wr == 1; rd_ie inside {[5'd1:5'd15]};
        use_rs1 == 0; use_rs2 == 0; `HZ_NS })
    `HZ_SEND("BCOV03_LU_X0_GUARD", num_tx, {
        `HZ_NF `HZ_NM mem_r == 1; reg_wr == 1; rd_ie == 5'd0;
        use_rs1 == 1; inst_19_15 == 5'd0; `HZ_NS })
)

// ============================================================
// BCov-04 — forwarding sub-expression arms
// ============================================================
`HZ_SEQ(hazard_bcov04_forwarding_subexpr_seq, 30,
    `HZ_SEND("BCOV04_FW1_ONLY", num_tx, {
        `HZ_NF `HZ_NM mem_r == 0; reg_wr == 1; rd_ie inside {[5'd1:5'd15]};
        use_rs1 == 1; inst_19_15 == rd_ie; use_rs2 == 1; inst_24_20 != rd_ie; `HZ_NS })
    `HZ_SEND("BCOV04_FW2_ONLY", num_tx, {
        `HZ_NF `HZ_NM mem_r == 0; reg_wr == 1; rd_ie inside {[5'd16:5'd31]};
        use_rs2 == 1; inst_24_20 == rd_ie; use_rs1 == 1; inst_19_15 != rd_ie; `HZ_NS })
    `HZ_SEND("BCOV04_FW_NEITHER", num_tx, {
        `HZ_NF `HZ_NM mem_r == 0; reg_wr == 1; rd_ie inside {[5'd1:5'd15]};
        use_rs1 == 1; inst_19_15 != rd_ie; use_rs2 == 1; inst_24_20 != rd_ie; `HZ_NS })
    `HZ_SEND("BCOV04_FW_BLOCKED_MEM", num_tx, {
        `HZ_NF `HZ_NM mem_r == 1; reg_wr == 1; rd_ie inside {[5'd1:5'd15]};
        use_rs1 == 1; inst_19_15 == rd_ie; use_rs2 == 1; inst_24_20 == rd_ie; `HZ_NS })
    `HZ_SEND("BCOV04_FW_BLOCKED_X0", num_tx, {
        `HZ_NF `HZ_NM mem_r == 0; reg_wr == 1; rd_ie == 5'd0;
        use_rs1 == 1; inst_19_15 == 5'd0; use_rs2 == 1; inst_24_20 == 5'd0; `HZ_NS })
    `HZ_SEND("BCOV04_FW_WITH_FLUSH", num_tx, {
        trap_flush == 1; branch_taken == 0; pc_src == `PC_NEXT_IN; `HZ_NM
        mem_r == 0; reg_wr == 1; rd_ie inside {[5'd1:5'd15]};
        use_rs1 == 1; inst_19_15 == rd_ie; `HZ_NS })
)

// ============================================================
// BCov-05 — branch_taken and pc_src arms
// ============================================================
`HZ_SEQ(hazard_bcov05_pcsrc_branch_seq, 20,
    `HZ_SEND("BCOV05_BRANCH_TAKEN_1", num_tx, {
        trap_flush == 0; branch_taken == 1; `HZ_NM `HZ_NS mem_r == 0; reg_wr == 0; })
    `HZ_SEND("BCOV05_BRANCH_TAKEN_0", num_tx, {
        trap_flush == 0; branch_taken == 0; `HZ_NM `HZ_NS mem_r == 0; reg_wr == 0; })
    for (int pcs = 0; pcs < num_tx; pcs++)
        `HZ_SEND_FULL("BCOV05_PCSRC_FWDGATE", 1, {
            trap_flush == 0; branch_taken == 0; pc_src == pcs[2:0]; `HZ_NM `HZ_NS `HZ_NO_CSR })
)

// ============================================================
// BCov-06 — short-circuit sub-expression closure
// ============================================================
`HZ_SEQ(hazard_bcov06_shortcircuit_seq, 30,
    `HZ_SEND("BCOV06_LU_RIGHT_ARM", num_tx, {
        `HZ_NF `HZ_NM mem_r == 1; reg_wr == 1; rd_ie inside {[5'd1:5'd31]};
        use_rs1 == 0; use_rs2 == 1; inst_24_20 == rd_ie; `HZ_NS })
    `HZ_SEND("BCOV06_LU_RS1MISS_RS2HIT", num_tx, {
        `HZ_NF `HZ_NM mem_r == 1; reg_wr == 1; rd_ie inside {[5'd1:5'd15]};
        use_rs1 == 1; inst_19_15 != rd_ie; use_rs2 == 1; inst_24_20 == rd_ie; `HZ_NS })
    `HZ_SEND("BCOV06_FW1_ADDR_MATCH_USE0", num_tx, {
        `HZ_NF `HZ_NM mem_r == 0; reg_wr == 1; rd_ie inside {[5'd1:5'd31]};
        inst_19_15 == rd_ie; use_rs1 == 0; `HZ_NS })
    `HZ_SEND("BCOV06_FW1_USE1_ADDRMISS", num_tx, {
        `HZ_NF `HZ_NM mem_r == 0; reg_wr == 1; rd_ie inside {[5'd1:5'd15]};
        inst_19_15 != rd_ie; use_rs1 == 1; `HZ_NS })
    `HZ_SEND("BCOV06_FW1_REGWR0", num_tx, {
        `HZ_NF `HZ_NM mem_r == 0; reg_wr == 0; rd_ie inside {[5'd1:5'd31]};
        inst_19_15 == rd_ie; use_rs1 == 1; `HZ_NS })
    `HZ_SEND("BCOV06_FW2_ADDR_MATCH_USE0", num_tx, {
        `HZ_NF `HZ_NM mem_r == 0; reg_wr == 1; rd_ie inside {[5'd1:5'd31]};
        inst_24_20 == rd_ie; use_rs2 == 0; `HZ_NS })
    `HZ_SEND("BCOV06_FW2_USE1_ADDRMISS", num_tx, {
        `HZ_NF `HZ_NM mem_r == 0; reg_wr == 1; rd_ie inside {[5'd1:5'd31]};
        inst_24_20 != rd_ie; use_rs2 == 1; `HZ_NS })
    `HZ_SEND("BCOV06_FW2_REGWR0", num_tx, {
        `HZ_NF `HZ_NM mem_r == 0; reg_wr == 0; rd_ie inside {[5'd1:5'd31]};
        inst_24_20 == rd_ie; use_rs2 == 1; `HZ_NS })
    `HZ_SEND("BCOV06_FW_MEM_R_BLOCK", num_tx, {
        `HZ_NF `HZ_NM mem_r == 1; reg_wr == 1; rd_ie inside {[5'd1:5'd15]};
        inst_19_15 == rd_ie; use_rs1 == 1; inst_24_20 == rd_ie; use_rs2 == 1; `HZ_NS })
)

// ============================================================
// BCov-07 — trap_flush x pc_src cross
// ============================================================
`HZ_SEQ(hazard_bcov07_trap_pcsrc_cross_seq, 24,
    for (int pcs = 0; pcs < num_tx; pcs++)
        `HZ_SEND_FULL("BCOV07_TRAP_PCSRC", 1, {
            trap_flush == 1; pc_src == pcs[2:0]; branch_taken == 0;
            `HZ_NM `HZ_NS mem_r == 0; reg_wr == 0; `HZ_NO_CSR })
)

// ============================================================
// BCov-08 — CSR read-after-write (GPR) hazard closure
// ============================================================
`HZ_SEQ(hazard_bcov08_csr_raw_hazard_seq, 20,
    `HZ_SEND("BCOV08_CSR_RAW_ISOLATED", num_tx, {
        `HZ_NF `HZ_NM mem_r == 0; use_rs1 == 0; use_rs2 == 0; `HZ_NS
        csr_enable == 1; csr_imm_sel == 0; reg_wr == 1;
        rd_ie inside {[5'd1:5'd31]}; inst_19_15 == rd_ie; })
    `HZ_SEND("BCOV08_CSR_RAW_FALSE", num_tx, {
        `HZ_NF `HZ_NM mem_r == 0; `HZ_NS
        csr_enable == 1; csr_imm_sel == 0; reg_wr == 1;
        rd_ie inside {[5'd1:5'd31]}; inst_19_15 != rd_ie; })
    `HZ_SEND("BCOV08_FLUSH_PREEMPTS_CSR", num_tx, {
        trap_flush == 1; branch_taken == 0; pc_src == `PC_NEXT_IN; `HZ_NM mem_r == 0; `HZ_NS
        csr_enable == 1; csr_imm_sel == 0; reg_wr == 1;
        rd_ie inside {[5'd1:5'd31]}; inst_19_15 == rd_ie; })
    `HZ_SEND("BCOV08_MD_PREEMPTS_CSR", num_tx, {
        `HZ_NF md_busy == 1; mem_r == 0; `HZ_NS
        csr_enable == 1; csr_imm_sel == 0; reg_wr == 1;
        rd_ie inside {[5'd1:5'd31]}; inst_19_15 == rd_ie; })
    `HZ_SEND("BCOV08_LU_PREEMPTS_CSR", num_tx, {
        `HZ_NF `HZ_NM mem_r == 1; reg_wr == 1; rd_ie inside {[5'd1:5'd31]};
        use_rs2 == 1; inst_24_20 == rd_ie;
        csr_enable == 1; csr_imm_sel == 0; inst_19_15 == rd_ie; `HZ_NS })
    `HZ_SEND("BCOV08_CSR_PREEMPTS_SD", num_tx, {
        `HZ_NF `HZ_NM mem_r == 0; csr_enable == 1; csr_imm_sel == 0; reg_wr == 1;
        rd_ie inside {[5'd1:5'd31]}; inst_19_15 == rd_ie;
        stall_d == 1; stall_i == 0; buffer_empty == 0; })
    `HZ_SEND("BCOV08_CSR_PREEMPTS_SI", num_tx, {
        `HZ_NF `HZ_NM mem_r == 0; csr_enable == 1; csr_imm_sel == 0; reg_wr == 1;
        rd_ie inside {[5'd1:5'd31]}; inst_19_15 == rd_ie;
        stall_i == 1; stall_d == 0; buffer_empty == 0; })
    `HZ_SEND("BCOV08_CSR_PREEMPTS_BUF", num_tx, {
        `HZ_NF `HZ_NM mem_r == 0; csr_enable == 1; csr_imm_sel == 0; reg_wr == 1;
        rd_ie inside {[5'd1:5'd31]}; inst_19_15 == rd_ie;
        stall_i == 0; stall_d == 0; buffer_empty == 1; })
    `HZ_SEND("BCOV08_CSR_EN_0", num_tx, {
        `HZ_NF `HZ_NM mem_r == 0; csr_enable == 0; csr_imm_sel == 0; reg_wr == 1;
        rd_ie inside {[5'd1:5'd31]}; inst_19_15 == rd_ie; `HZ_NS })
    `HZ_SEND("BCOV08_CSR_IMM_1", num_tx, {
        `HZ_NF `HZ_NM mem_r == 0; csr_enable == 1; csr_imm_sel == 1; reg_wr == 1;
        rd_ie inside {[5'd1:5'd31]}; inst_19_15 == rd_ie; `HZ_NS })
    `HZ_SEND("BCOV08_CSR_RD_X0", num_tx, {
        `HZ_NF `HZ_NM mem_r == 0; csr_enable == 1; csr_imm_sel == 0; reg_wr == 1;
        rd_ie == 5'd0; inst_19_15 == 5'd0; `HZ_NS })
    `HZ_SEND("BCOV08_CSR_REGWR_0", num_tx, {
        `HZ_NF `HZ_NM mem_r == 0; csr_enable == 1; csr_imm_sel == 0; reg_wr == 0;
        rd_ie inside {[5'd1:5'd31]}; inst_19_15 == rd_ie; `HZ_NS })
)

// ============================================================
// BCov-09 — stall_d / stall_i priority-swap closure
// ============================================================
`HZ_SEQ(hazard_bcov09_priority_swap_seq, 25,
    `HZ_SEND("BCOV09_STALLD_ONLY", num_tx, {
        `HZ_NF `HZ_NM mem_r == 0; reg_wr == 0; use_rs1 == 0; use_rs2 == 0; csr_enable == 0;
        stall_d == 1; stall_i == 0; buffer_empty == 0; })
    `HZ_SEND("BCOV09_STALLI_ONLY", num_tx, {
        `HZ_NF `HZ_NM mem_r == 0; reg_wr == 0; use_rs1 == 0; use_rs2 == 0; csr_enable == 0;
        stall_d == 0; stall_i == 1; buffer_empty == 0; })
    `HZ_SEND("BCOV09_STALLD_PREEMPTS_STALLI", num_tx, {
        `HZ_NF `HZ_NM mem_r == 0; reg_wr == 0; use_rs1 == 0; use_rs2 == 0; csr_enable == 0;
        stall_d == 1; stall_i == 1; buffer_empty == 0; })
    `HZ_SEND("BCOV09_CSR_PREEMPTS_STALLD", num_tx, {
        `HZ_NF `HZ_NM mem_r == 0; reg_wr == 1; rd_ie inside {[5'd1:5'd31]};
        csr_enable == 1; csr_imm_sel == 0; inst_19_15 == rd_ie;
        stall_d == 1; stall_i == 0; buffer_empty == 0; })
    `HZ_SEND("BCOV09_BUFFER_CATCHALL", num_tx, {
        `HZ_NF `HZ_NM mem_r == 0; reg_wr == 0; use_rs1 == 0; use_rs2 == 0; csr_enable == 0;
        stall_d == 0; stall_i == 0; buffer_empty == 1; })
)

// ============================================================
// BCov-10 — bit-independent toggle sweep (rs1/rs2/rd/pc_src/csr addrs)
// ============================================================
`HZ_SEQ(hazard_bcov10_toggle_sweep_seq, 24,
    for (int b = 0; b < 5; b++)
        for (int v = 0; v < 2; v++)
            `HZ_SEND("BCOV10_I1915", 1, {
                `HZ_QUIET_CTRL mem_r == 0; reg_wr == 0; use_rs1 == 0; use_rs2 == 0; csr_enable == 0;
                inst_19_15[b] == v[0:0]; })
    for (int b = 0; b < 5; b++)
        for (int v = 0; v < 2; v++)
            `HZ_SEND("BCOV10_I2420", 1, {
                `HZ_QUIET_CTRL mem_r == 0; reg_wr == 0; use_rs1 == 0; use_rs2 == 0; csr_enable == 0;
                inst_24_20[b] == v[0:0]; })
    for (int b = 0; b < 5; b++)
        for (int v = 0; v < 2; v++)
            `HZ_SEND("BCOV10_RDIE", 1, {
                `HZ_QUIET_CTRL mem_r == 0; reg_wr == 0; use_rs1 == 0; use_rs2 == 0; csr_enable == 0;
                rd_ie[b] == v[0:0]; })
    for (int b = 0; b < 12; b++)
        for (int v = 0; v < 2; v++)
            `HZ_SEND("BCOV10_CSR_ADDR_ID", 1, {
                `HZ_QUIET_CTRL mem_r == 0; reg_wr == 0; use_rs1 == 0; use_rs2 == 0;
                csr_addr_id[b] == v[0:0]; })
    for (int b = 0; b < 12; b++)
        for (int v = 0; v < 2; v++)
            `HZ_SEND("BCOV10_CSR_ADDR_IE", 1, {
                `HZ_QUIET_CTRL mem_r == 0; reg_wr == 0; use_rs1 == 0; use_rs2 == 0;
                csr_addr_ie[b] == v[0:0]; })
    for (int pcs = 0; pcs < num_tx; pcs++)
        `HZ_SEND_FULL("BCOV10_PCSRC", 1, {
            trap_flush == 0; branch_taken == 0; pc_src == pcs[2:0]; `HZ_NM `HZ_NS `HZ_NO_CSR })
)

// ============================================================
// REGRESSION
// ============================================================
`define HZ_RUN(T)    begin T s = T::type_id::create(`"T`"); s.start(m_sequencer); end
`define HZ_RUNN(T,N) begin T s = T::type_id::create(`"T`"); s.num_tx = N; s.start(m_sequencer); end

class hazard_regression_seq extends hazard_base_seq;
    `uvm_object_utils(hazard_regression_seq)
    function new(string name = "hazard_regression_seq"); super.new(name); endfunction

    task body();
        `HZ_RUN(hazard_sanity_seq)
        `HZ_RUN(hazard_tcd01_no_hazard_seq)    `HZ_RUN(hazard_tcd02_trap_flush_seq)
        `HZ_RUN(hazard_tcd03_branch_flush_seq) `HZ_RUN(hazard_tcd04_mdbusy_seq)
        `HZ_RUN(hazard_tcd05_loaduse_rs1_seq)  `HZ_RUN(hazard_tcd06_loaduse_rs2_seq)
        `HZ_RUN(hazard_tcd07_stalli_seq)       `HZ_RUN(hazard_tcd08_stalld_seq)
        `HZ_RUN(hazard_tcd09_buffer_seq)       `HZ_RUN(hazard_tcd10_fw1_seq)
        `HZ_RUN(hazard_tcd11_fw2_seq)          `HZ_RUN(hazard_tcd12_fw_both_seq)
        `HZ_RUN(hazard_tcd13_x0_no_hazard_seq) `HZ_RUN(hazard_tcd14_x0_no_fwd_seq)
        `HZ_RUN(hazard_tcd15_no_fwd_load_seq)  `HZ_RUN(hazard_tcd16_mdreq_seq)
        `HZ_RUN(hazard_tcd17_loaduse_stalld_seq) `HZ_RUN(hazard_tcd18_loaduse_stalld_drop_seq)

        `HZ_RUNN(hazard_tcr01_full_random_seq, 5000)
        `HZ_RUNN(hazard_tcr02_pcsrc_sweep_seq, 500)
        `HZ_RUNN(hazard_tccr01_weighted_flush_seq, 500)
        `HZ_RUNN(hazard_tccr02_loaduse_stress_seq, 200)
        `HZ_RUNN(hazard_tccr03_fwd_no_load_seq, 200)
        `HZ_RUNN(hazard_tccr04_sim_stalls_seq, 200)
        `HZ_RUNN(hazard_tccr05_mdbusy_loaduse_seq, 100)

        `HZ_RUN(hazard_tccc01_allzero_seq)     `HZ_RUN(hazard_tccc02_allctrl_one_seq)
        `HZ_RUN(hazard_tccc03_rd_ie_max_seq)   `HZ_RUN(hazard_tccc04_both_rs_match_seq)
        `HZ_RUN(hazard_tccc05_trap_mdbusy_seq) `HZ_RUN(hazard_tccc06_buf_stalld_seq)
        `HZ_RUN(hazard_tccc07_pcsrc_sweep_seq)
        `HZ_RUN(hazard_tce01_undef_pcsrc_seq)  `HZ_RUN(hazard_tce02_x_rd_ie_seq)
        `HZ_RUN(hazard_tce03_regwr0_no_fwd_seq)

        `HZ_RUN(hazard_csr_same_addr_raw_seq)    `HZ_RUN(hazard_csr_same_addr_waw_seq)
        `HZ_RUN(hazard_csr_different_addr_seq)   `HZ_RUN(hazard_csr_ie_write_enable_seq)
        `HZ_RUN(hazard_csr_id_enable_seq)        `HZ_RUN(hazard_csr_raw_gpr_overlap_seq)
        `HZ_RUN(hazard_csr_imm_gpr_hazard_seq)   `HZ_RUN(hazard_csr_release_after_commit_seq)
        `HZ_RUN(hazard_loaduse_stall_d_high_seq) `HZ_RUN(hazard_loaduse_stall_d_low_seq)
        `HZ_RUN(hazard_loaduse_rs1_rs2_seq)      `HZ_RUN(hazard_loaduse_no_regwr_seq)
        `HZ_RUN(hazard_loaduse_no_mem_read_seq)
        `HZ_RUN(hazard_branch_mdbusy_priority_seq) `HZ_RUN(hazard_trap_loaduse_priority_seq)
        `HZ_RUN(hazard_pcsrc_flush_seq)          `HZ_RUN(hazard_control_flush_outputs_seq)
        `HZ_RUN(hazard_fwd_md_busy_seq)          `HZ_RUN(hazard_fwd_use_rs_disable_seq)
        `HZ_RUN(hazard_fwd_mem_read_seq)         `HZ_RUN(hazard_fwd_regwr_disable_seq)
        `HZ_RUN(hazard_fwd_x0_seq)

        `HZ_RUN(hazard_bcov01_priority_isolation_seq) `HZ_RUN(hazard_bcov02_preemption_seq)
        `HZ_RUN(hazard_bcov03_loaduse_subexpr_seq)    `HZ_RUN(hazard_bcov04_forwarding_subexpr_seq)
        `HZ_RUN(hazard_bcov05_pcsrc_branch_seq)       `HZ_RUN(hazard_bcov06_shortcircuit_seq)
        `HZ_RUN(hazard_bcov07_trap_pcsrc_cross_seq)   `HZ_RUN(hazard_bcov08_csr_raw_hazard_seq)
        `HZ_RUN(hazard_bcov09_priority_swap_seq)      `HZ_RUN(hazard_bcov10_toggle_sweep_seq)

        `HZ_RUNN(hazard_tcst01_b2b_loaduse_seq, 200)
        `HZ_RUNN(hazard_tcst02_rapid_flush_seq, 100)
        `HZ_RUNN(hazard_tcst03_fwd_every_cycle_seq, 100)
        `HZ_RUNN(hazard_tcst04_max_random_seq, 1000)
        `uvm_info("HAZARD_REGR", "REGRESSION COMPLETE", UVM_LOW)
    endtask
endclass : hazard_regression_seq

`endif // HAZARD_SEQ_SV
