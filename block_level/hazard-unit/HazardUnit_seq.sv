`ifndef HAZARD_SEQ_SV
`define HAZARD_SEQ_SV

// ============================================================
// FILE    : HazardUnit_seq.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// BLOCK   : Hazard Unit
// PURPOSE : Complete stimulus library — every sequence mapped
//           1-to-1 with Verification Plan v1.0 test cases.
//
// ── SANITY ──────────────────────────────────────────────────
//   hazard_sanity_seq              TC-S01
//
// ── DIRECTED (TC-D01..TC-D15) ───────────────────────────────
//   hazard_tcd01_no_hazard_seq     TC-D01  Default no-hazard
//   hazard_tcd02_trap_flush_seq    TC-D02  Trap flush
//   hazard_tcd03_branch_flush_seq  TC-D03  Branch flush
//   hazard_tcd04_mdbusy_seq        TC-D04  md_busy stall
//   hazard_tcd05_loaduse_rs1_seq   TC-D05  Load-use RS1
//   hazard_tcd06_loaduse_rs2_seq   TC-D06  Load-use RS2
//   hazard_tcd07_stalli_seq        TC-D07  stall_i
//   hazard_tcd08_stalld_seq        TC-D08  stall_d
//   hazard_tcd09_buffer_seq        TC-D09  buffer_empty
//   hazard_tcd10_fw1_seq           TC-D10  RS1 forward
//   hazard_tcd11_fw2_seq           TC-D11  RS2 forward
//   hazard_tcd12_fw_both_seq       TC-D12  Both forward
//   hazard_tcd13_x0_no_hazard_seq  TC-D13  x0 no hazard
//   hazard_tcd14_x0_no_fwd_seq     TC-D14  x0 no forward
//   hazard_tcd15_no_fwd_load_seq   TC-D15  No forward on load
//
// ── RANDOM (TC-R01..TC-R02) ─────────────────────────────────
//   hazard_tcr01_full_random_seq   TC-R01  Full random toggle
//   hazard_tcr02_pcsrc_sweep_seq   TC-R02  Random pc_src sweep
//
// ── CONSTRAINED RANDOM (TC-CR01..TC-CR05) ───────────────────
//   hazard_tccr01_weighted_flush_seq  TC-CR01
//   hazard_tccr02_loaduse_stress_seq  TC-CR02
//   hazard_tccr03_fwd_no_load_seq     TC-CR03
//   hazard_tccr04_sim_stalls_seq      TC-CR04
//   hazard_tccr05_mdbusy_loaduse_seq  TC-CR05
//
// ── CORNER CASES (TC-CC01..TC-CC07) ─────────────────────────
//   hazard_tccc01_allzero_seq         TC-CC01
//   hazard_tccc02_allctrl_one_seq     TC-CC02
//   hazard_tccc03_rd_ie_max_seq       TC-CC03
//   hazard_tccc04_both_rs_match_seq   TC-CC04
//   hazard_tccc05_trap_mdbusy_seq     TC-CC05
//   hazard_tccc06_buf_stalld_seq      TC-CC06
//   hazard_tccc07_pcsrc_sweep_seq     TC-CC07
//
// ── ERROR / ILLEGAL (TC-E01..TC-E03) ────────────────────────
//   hazard_tce01_undef_pcsrc_seq      TC-E01
//   hazard_tce02_x_rd_ie_seq          TC-E02
//   hazard_tce03_regwr0_no_fwd_seq    TC-E03
//
// ── STRESS (TC-ST01..TC-ST04) ───────────────────────────────
//   hazard_tcst01_b2b_loaduse_seq     TC-ST01
//   hazard_tcst02_rapid_flush_seq     TC-ST02
//   hazard_tcst03_fwd_every_cycle_seq TC-ST03
//   hazard_tcst04_max_random_seq      TC-ST04
//
// ── REGRESSION ──────────────────────────────────────────────
//   hazard_regression_seq             All TCs in plan order
// ============================================================

`include "uvm_macros.svh"
import uvm_pkg::*;

// ============================================================
// ══ BASE SEQUENCE ════════════════════════════════════════════
// ============================================================
class hazard_base_seq extends uvm_sequence #(hazard_seq_item);
    `uvm_object_utils(hazard_base_seq)
    static int unsigned tx_id_counter = 0;

    function new(string name = "hazard_base_seq");
        super.new(name);
    endfunction

    // Helper: create + randomize + drive one item
    task send_item(hazard_seq_item tx, string label);
        start_item(tx);
        tx.trans_id   = tx_id_counter++;
        tx.trans_type = label;
        finish_item(tx);
    endtask

endclass : hazard_base_seq

// ============================================================
// ══ SANITY ═══════════════════════════════════════════════════
// ============================================================

// ------------------------------------------------------------
// TC-S01 — DUT Alive Check
// Drive all inputs to 0. Single clock cycle.
// Expected: All 8 outputs = 0. No X/Z.
// ------------------------------------------------------------
class hazard_sanity_seq extends hazard_base_seq;

    `uvm_object_utils(hazard_sanity_seq)
    function new(string name = "hazard_sanity_seq"); super.new(name); endfunction

    task body();
        hazard_seq_item tx = hazard_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            inst_19_15 == 5'b0; inst_24_20 == 5'b0; rd_ie == 5'b0;
            stall_i == 0; stall_d == 0; reg_wr == 0; mem_r == 0;
            buffer_empty == 0; use_rs1 == 0; use_rs2 == 0;
            md_busy == 0; trap_flush == 0; pc_src == `PC_NEXT_IN;
        }) `uvm_fatal("TS01","Randomize failed")
        tx.trans_id = tx_id_counter++; tx.trans_type = "TS01_SANITY";
        finish_item(tx);
        `uvm_info("TS01","Sanity done", UVM_LOW)
    endtask

endclass : hazard_sanity_seq

// ============================================================
// ══ DIRECTED TEST CASES ══════════════════════════════════════
// ============================================================

// TC-D01: Default No-Hazard
class hazard_tcd01_no_hazard_seq extends hazard_base_seq;
    `uvm_object_utils(hazard_tcd01_no_hazard_seq)
    function new(string name = "hazard_tcd01_no_hazard_seq"); super.new(name); endfunction
    task body();
        hazard_seq_item tx = hazard_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            inst_19_15 == 5'd1; inst_24_20 == 5'd2; rd_ie == 5'd5;
            stall_i == 0; stall_d == 0; reg_wr == 0; mem_r == 0;
            buffer_empty == 0; use_rs1 == 0; use_rs2 == 0;
            md_busy == 0; trap_flush == 0; pc_src == `PC_NEXT_IN;
        }) `uvm_fatal("TD01","Randomize failed")
        tx.trans_id = tx_id_counter++; tx.trans_type = "TD01_NO_HAZARD";
        finish_item(tx);
    endtask
endclass

// TC-D02: Trap Flush
class hazard_tcd02_trap_flush_seq extends hazard_base_seq;
    `uvm_object_utils(hazard_tcd02_trap_flush_seq)
    function new(string name = "hazard_tcd02_trap_flush_seq"); super.new(name); endfunction
    task body();
        hazard_seq_item tx = hazard_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            trap_flush == 1; pc_src == `PC_NEXT_IN;
            md_busy == 0; stall_i == 0; stall_d == 0; buffer_empty == 0;
        }) `uvm_fatal("TD02","Randomize failed")
        tx.trans_id = tx_id_counter++; tx.trans_type = "TD02_TRAP_FLUSH";
        finish_item(tx);
    endtask
endclass

// TC-D03: Branch Flush — pc_src = PC_BRANCH
class hazard_tcd03_branch_flush_seq extends hazard_base_seq;
    `uvm_object_utils(hazard_tcd03_branch_flush_seq)
    function new(string name = "hazard_tcd03_branch_flush_seq"); super.new(name); endfunction
    task body();
        hazard_seq_item tx = hazard_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            trap_flush == 0;  branch_taken == 1; pc_src == `PC_NEXT_IN;
            md_busy == 0; stall_i == 0; stall_d == 0; buffer_empty == 0;
        }) `uvm_fatal("TD03","Randomize failed")
        tx.trans_id = tx_id_counter++; tx.trans_type = "TD03_BRANCH_FLUSH";
        finish_item(tx);
    endtask
endclass

// TC-D04: md_busy Stall
class hazard_tcd04_mdbusy_seq extends hazard_base_seq;
    `uvm_object_utils(hazard_tcd04_mdbusy_seq)
    function new(string name = "hazard_tcd04_mdbusy_seq"); super.new(name); endfunction
    task body();
        hazard_seq_item tx = hazard_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            md_busy == 1; trap_flush == 0; pc_src == `PC_NEXT_IN;
            stall_i == 0; stall_d == 0; buffer_empty == 0;
        }) `uvm_fatal("TD04","Randomize failed")
        tx.trans_id = tx_id_counter++; tx.trans_type = "TD04_MDBUSY";
        finish_item(tx);
    endtask
endclass

// TC-D05: Load-Use RS1
class hazard_tcd05_loaduse_rs1_seq extends hazard_base_seq;
    `uvm_object_utils(hazard_tcd05_loaduse_rs1_seq)
    function new(string name = "hazard_tcd05_loaduse_rs1_seq"); super.new(name); endfunction
    task body();
        hazard_seq_item tx = hazard_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            use_rs1 == 1; inst_19_15 == 5'd5; rd_ie == 5'd5;
            mem_r == 1; reg_wr == 1;
            trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
            use_rs2 == 0;
            stall_i == 0; stall_d == 0; buffer_empty == 0;
        }) `uvm_fatal("TD05","Randomize failed")
        tx.trans_id = tx_id_counter++; tx.trans_type = "TD05_LOADUSE_RS1";
        finish_item(tx);
    endtask
endclass

// TC-D06: Load-Use RS2
class hazard_tcd06_loaduse_rs2_seq extends hazard_base_seq;
    `uvm_object_utils(hazard_tcd06_loaduse_rs2_seq)
    function new(string name = "hazard_tcd06_loaduse_rs2_seq"); super.new(name); endfunction
    task body();
        hazard_seq_item tx = hazard_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            use_rs2 == 1; inst_24_20 == 5'd3; rd_ie == 5'd3;
            mem_r == 1; reg_wr == 1;
            trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
            use_rs1 == 0;
            stall_i == 0; stall_d == 0; buffer_empty == 0;
        }) `uvm_fatal("TD06","Randomize failed")
        tx.trans_id = tx_id_counter++; tx.trans_type = "TD06_LOADUSE_RS2";
        finish_item(tx);
    endtask
endclass

// TC-D07: stall_i
class hazard_tcd07_stalli_seq extends hazard_base_seq;
    `uvm_object_utils(hazard_tcd07_stalli_seq)
    function new(string name = "hazard_tcd07_stalli_seq"); super.new(name); endfunction
    task body();
        hazard_seq_item tx = hazard_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            stall_i == 1;
            trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
            mem_r == 0; reg_wr == 0;
            stall_d == 0; buffer_empty == 0;
        }) `uvm_fatal("TD07","Randomize failed")
        tx.trans_id = tx_id_counter++; tx.trans_type = "TD07_STALL_I";
        finish_item(tx);
    endtask
endclass

// TC-D08: stall_d
class hazard_tcd08_stalld_seq extends hazard_base_seq;
    `uvm_object_utils(hazard_tcd08_stalld_seq)
    function new(string name = "hazard_tcd08_stalld_seq"); super.new(name); endfunction
    task body();
        hazard_seq_item tx = hazard_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            stall_d == 1;
            trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
            mem_r == 0; reg_wr == 0;
            stall_i == 0; buffer_empty == 0;
        }) `uvm_fatal("TD08","Randomize failed")
        tx.trans_id = tx_id_counter++; tx.trans_type = "TD08_STALL_D";
        finish_item(tx);
    endtask
endclass

// TC-D09: buffer_empty — only if_id_stall should assert
class hazard_tcd09_buffer_seq extends hazard_base_seq;
    `uvm_object_utils(hazard_tcd09_buffer_seq)
    function new(string name = "hazard_tcd09_buffer_seq"); super.new(name); endfunction
    task body();
        hazard_seq_item tx = hazard_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            buffer_empty == 1;
            trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
            mem_r == 0; reg_wr == 0;
            stall_i == 0; stall_d == 0;
        }) `uvm_fatal("TD09","Randomize failed")
        tx.trans_id = tx_id_counter++; tx.trans_type = "TD09_BUFFER_EMPTY";
        finish_item(tx);
    endtask
endclass

// TC-D10: RS1 Forwarding
class hazard_tcd10_fw1_seq extends hazard_base_seq;
    `uvm_object_utils(hazard_tcd10_fw1_seq)
    function new(string name = "hazard_tcd10_fw1_seq"); super.new(name); endfunction
    task body();
        hazard_seq_item tx = hazard_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            use_rs1 == 1; inst_19_15 == 5'd7; rd_ie == 5'd7;
            reg_wr == 1; mem_r == 0;
            trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
            stall_i == 0; stall_d == 0; buffer_empty == 0;
        }) `uvm_fatal("TD10","Randomize failed")
        tx.trans_id = tx_id_counter++; tx.trans_type = "TD10_FW1";
        finish_item(tx);
    endtask
endclass

// TC-D11: RS2 Forwarding
class hazard_tcd11_fw2_seq extends hazard_base_seq;
    `uvm_object_utils(hazard_tcd11_fw2_seq)
    function new(string name = "hazard_tcd11_fw2_seq"); super.new(name); endfunction
    task body();
        hazard_seq_item tx = hazard_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            use_rs2 == 1; inst_24_20 == 5'd9; rd_ie == 5'd9;
            reg_wr == 1; mem_r == 0;
            trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
            stall_i == 0; stall_d == 0; buffer_empty == 0;
        }) `uvm_fatal("TD11","Randomize failed")
        tx.trans_id = tx_id_counter++; tx.trans_type = "TD11_FW2";
        finish_item(tx);
    endtask
endclass

// TC-D12: Both RS Forward
class hazard_tcd12_fw_both_seq extends hazard_base_seq;
    `uvm_object_utils(hazard_tcd12_fw_both_seq)
    function new(string name = "hazard_tcd12_fw_both_seq"); super.new(name); endfunction
    task body();
        hazard_seq_item tx = hazard_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            use_rs1 == 1; use_rs2 == 1;
            inst_19_15 == 5'd4; inst_24_20 == 5'd4; rd_ie == 5'd4;
            reg_wr == 1; mem_r == 0;
            trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
            stall_i == 0; stall_d == 0; buffer_empty == 0;
        }) `uvm_fatal("TD12","Randomize failed")
        tx.trans_id = tx_id_counter++; tx.trans_type = "TD12_FW_BOTH";
        finish_item(tx);
    endtask
endclass

// TC-D13: x0 No Hazard — rd_ie=0 guard prevents load-use
class hazard_tcd13_x0_no_hazard_seq extends hazard_base_seq;
    `uvm_object_utils(hazard_tcd13_x0_no_hazard_seq)
    function new(string name = "hazard_tcd13_x0_no_hazard_seq"); super.new(name); endfunction
    task body();
        hazard_seq_item tx = hazard_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            rd_ie == 5'd0; use_rs1 == 1; inst_19_15 == 5'd0;
            mem_r == 1; reg_wr == 1;
            trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
            stall_i == 0; stall_d == 0; buffer_empty == 0;
        }) `uvm_fatal("TD13","Randomize failed")
        tx.trans_id = tx_id_counter++; tx.trans_type = "TD13_X0_NO_HAZARD";
        finish_item(tx);
    endtask
endclass

// TC-D14: x0 No Forward
class hazard_tcd14_x0_no_fwd_seq extends hazard_base_seq;
    `uvm_object_utils(hazard_tcd14_x0_no_fwd_seq)
    function new(string name = "hazard_tcd14_x0_no_fwd_seq"); super.new(name); endfunction
    task body();
        hazard_seq_item tx = hazard_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            rd_ie == 5'd0; use_rs1 == 1; inst_19_15 == 5'd0;
            reg_wr == 1; mem_r == 0;
            trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
            stall_i == 0; stall_d == 0; buffer_empty == 0;
        }) `uvm_fatal("TD14","Randomize failed")
        tx.trans_id = tx_id_counter++; tx.trans_type = "TD14_X0_NO_FWD";
        finish_item(tx);
    endtask
endclass

// TC-D15: No Forward on Load — load in ID/IE suppresses forwarding
class hazard_tcd15_no_fwd_load_seq extends hazard_base_seq;
    `uvm_object_utils(hazard_tcd15_no_fwd_load_seq)
    function new(string name = "hazard_tcd15_no_fwd_load_seq"); super.new(name); endfunction
    task body();
        hazard_seq_item tx = hazard_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            mem_r == 1; reg_wr == 1; rd_ie == 5'd5;
            use_rs1 == 1; inst_19_15 == 5'd5;
            trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
            stall_i == 0; stall_d == 0; buffer_empty == 0;
        }) `uvm_fatal("TD15","Randomize failed")
        tx.trans_id = tx_id_counter++; tx.trans_type = "TD15_NO_FWD_ON_LOAD";
        finish_item(tx);
    endtask
endclass

// ============================================================
// ══ RANDOM TEST CASES ════════════════════════════════════════
// ============================================================

// TC-R01: Full Random Toggle — 10000 cycles, all inputs random
class hazard_tcr01_full_random_seq extends hazard_base_seq;
    int unsigned num_tx;
    `uvm_object_utils(hazard_tcr01_full_random_seq)
    function new(string name = "hazard_tcr01_full_random_seq");
        super.new(name); num_tx = 10000;
    endfunction
    task body();
        hazard_seq_item tx;
        repeat (num_tx) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            // Disable pc_src constraint to allow all 8 values
            tx.c_pc_src_valid.constraint_mode(0);
            if (!tx.randomize())
                `uvm_fatal("TR01","Randomize failed")
            tx.trans_id = tx_id_counter++; tx.trans_type = "TR01_FULL_RAND";
            finish_item(tx);
        end
        `uvm_info("TR01", $sformatf("Full random done — %0d cycles", num_tx), UVM_LOW)
    endtask
endclass

// TC-R02: Random pc_src Sweep — pc_src over all 8 values; other inputs random
class hazard_tcr02_pcsrc_sweep_seq extends hazard_base_seq;
    int unsigned num_tx;
    `uvm_object_utils(hazard_tcr02_pcsrc_sweep_seq)
    function new(string name = "hazard_tcr02_pcsrc_sweep_seq");
        super.new(name); num_tx = 1000;
    endfunction
    task body();
        hazard_seq_item tx;
        repeat (num_tx) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            tx.c_pc_src_valid.constraint_mode(0);
            if (!tx.randomize() with { trap_flush == 0; })
                `uvm_fatal("TR02","Randomize failed")
            tx.trans_id = tx_id_counter++; tx.trans_type = "TR02_PCSRC_SWEEP";
            finish_item(tx);
        end
        `uvm_info("TR02", $sformatf("pc_src sweep done — %0d cycles", num_tx), UVM_LOW)
    endtask
endclass

// ============================================================
// ══ CONSTRAINED RANDOM TEST CASES ════════════════════════════
// ============================================================

// TC-CR01: Weighted Flush Scenario — trap_flush 30%, pc_src non-zero 50%
class hazard_tccr01_weighted_flush_seq extends hazard_base_seq;
    int unsigned num_tx;
    `uvm_object_utils(hazard_tccr01_weighted_flush_seq)
    function new(string name = "hazard_tccr01_weighted_flush_seq");
        super.new(name); num_tx = 2000;
    endfunction
    task body();
        hazard_seq_item tx;
        int flush_count = 0;
        int no_flush_count = 0;
        int flush_target = num_tx * 30 / 100;

        repeat (num_tx) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            tx.c_pc_src_valid.constraint_mode(0);

            if (flush_count < flush_target) begin
                if (!tx.randomize() with {
                    trap_flush == 1;
                }) `uvm_fatal("TCR01","flush randomize failed")
                flush_count++;
            end else begin
                if (!tx.randomize() with {
                    trap_flush inside {0,1};
                    pc_src inside {3'b000, 3'b001, 3'b010, 3'b100};
                }) `uvm_fatal("TCR01","no-flush randomize failed")
                no_flush_count++;
            end
            tx.trans_id = tx_id_counter++; tx.trans_type = "TCR01_WEIGHTED_FLUSH";
            finish_item(tx);
        end
        `uvm_info("TCR01", $sformatf("Weighted flush done: flush=%0d no_flush=%0d",
            flush_count, no_flush_count), UVM_LOW)
    endtask
endclass

// TC-CR02: Load-Use Stress — force load-use condition reliably
class hazard_tccr02_loaduse_stress_seq extends hazard_base_seq;
    int unsigned num_tx;
    `uvm_object_utils(hazard_tccr02_loaduse_stress_seq)
    function new(string name = "hazard_tccr02_loaduse_stress_seq");
        super.new(name); num_tx = 500;
    endfunction
    task body();
        hazard_seq_item tx;
        repeat (num_tx) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                mem_r == 1; reg_wr == 1;
                rd_ie inside {[5'd1 : 5'd31]};
                use_rs1 == 1;
                inst_19_15 == rd_ie;  // force RS1 match
                trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
                stall_i == 0; stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("TCR02","Randomize failed")
            tx.trans_id = tx_id_counter++; tx.trans_type = "TCR02_LOADUSE_STRESS";
            finish_item(tx);
        end
        `uvm_info("TCR02", $sformatf("Load-use stress done — %0d tx", num_tx), UVM_LOW)
    endtask
endclass

// TC-CR03: Forwarding with No Load — fw_1/fw_2 assert, no hazard
class hazard_tccr03_fwd_no_load_seq extends hazard_base_seq;
    int unsigned num_tx;
    `uvm_object_utils(hazard_tccr03_fwd_no_load_seq)
    function new(string name = "hazard_tccr03_fwd_no_load_seq");
        super.new(name); num_tx = 500;
    endfunction
    task body();
        hazard_seq_item tx;
        repeat (num_tx) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                mem_r == 0; reg_wr == 1;
                rd_ie inside {[5'd1 : 5'd31]};
                use_rs1 == 1;
                inst_19_15 == rd_ie;
                trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
                stall_i == 0; stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("TCR03","Randomize failed")
            tx.trans_id = tx_id_counter++; tx.trans_type = "TCR03_FWD_NO_LOAD";
            finish_item(tx);
        end
        `uvm_info("TCR03", $sformatf("Fwd no-load done — %0d tx", num_tx), UVM_LOW)
    endtask
endclass

// TC-CR04: Simultaneous Stalls — stall_i and stall_d both-asserted 40%
class hazard_tccr04_sim_stalls_seq extends hazard_base_seq;
    int unsigned num_tx;
    `uvm_object_utils(hazard_tccr04_sim_stalls_seq)
    function new(string name = "hazard_tccr04_sim_stalls_seq");
        super.new(name); num_tx = 500;
    endfunction
    task body();
        hazard_seq_item tx;
        int both_count = 0;
        int both_target = num_tx * 40 / 100;
        repeat (num_tx) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (both_count < both_target) begin
                if (!tx.randomize() with {
                    stall_i == 1; stall_d == 1;
                    trap_flush == 0; pc_src == `PC_NEXT_IN;
                    md_busy == 0; mem_r == 0; reg_wr == 0; buffer_empty == 0;
                }) `uvm_fatal("TCR04","both-stall randomize failed")
                both_count++;
            end else begin
                if (!tx.randomize() with {
                    trap_flush == 0; pc_src == `PC_NEXT_IN;
                    md_busy == 0; mem_r == 0; reg_wr == 0;
                }) `uvm_fatal("TCR04","random randomize failed")
            end
            tx.trans_id = tx_id_counter++; tx.trans_type = "TCR04_SIM_STALLS";
            finish_item(tx);
        end
        `uvm_info("TCR04", $sformatf("Sim stalls done: both=%0d", both_count), UVM_LOW)
    endtask
endclass

// TC-CR05: md_busy + Load-Use Overlap — md_busy must win
class hazard_tccr05_mdbusy_loaduse_seq extends hazard_base_seq;
    int unsigned num_tx;
    `uvm_object_utils(hazard_tccr05_mdbusy_loaduse_seq)
    function new(string name = "hazard_tccr05_mdbusy_loaduse_seq");
        super.new(name); num_tx = 200;
    endfunction
    task body();
        hazard_seq_item tx;
        repeat (num_tx) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                // Both md_busy AND load-use condition true simultaneously
                md_busy == 1;
                mem_r == 1; reg_wr == 1;
                rd_ie inside {[5'd1 : 5'd31]};
                use_rs1 == 1; inst_19_15 == rd_ie;
                trap_flush == 0; pc_src == `PC_NEXT_IN;
                stall_i == 0; stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("TCR05","Randomize failed")
            tx.trans_id = tx_id_counter++; tx.trans_type = "TCR05_MDBUSY_LOADUSE";
            finish_item(tx);
        end
        `uvm_info("TCR05", $sformatf("md_busy+load-use done — %0d tx", num_tx), UVM_LOW)
    endtask
endclass

// ============================================================
// ══ CORNER CASE TEST CASES ═══════════════════════════════════
// ============================================================

// TC-CC01: All Inputs Zero
class hazard_tccc01_allzero_seq extends hazard_base_seq;
    `uvm_object_utils(hazard_tccc01_allzero_seq)
    function new(string name = "hazard_tccc01_allzero_seq"); super.new(name); endfunction
    task body();
        hazard_seq_item tx = hazard_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            inst_19_15 == 0; inst_24_20 == 0; rd_ie == 0;
            stall_i == 0; stall_d == 0; reg_wr == 0; mem_r == 0;
            buffer_empty == 0; use_rs1 == 0; use_rs2 == 0;
            md_busy == 0; trap_flush == 0; pc_src == 3'b0;
        }) `uvm_fatal("CC01","Randomize failed")
        tx.trans_id = tx_id_counter++; tx.trans_type = "TCC01_ALL_ZERO";
        finish_item(tx);
    endtask
endclass

// TC-CC02: All Control Inputs One — flush must win
class hazard_tccc02_allctrl_one_seq extends hazard_base_seq;
    `uvm_object_utils(hazard_tccc02_allctrl_one_seq)
    function new(string name = "hazard_tccc02_allctrl_one_seq"); super.new(name); endfunction
    task body();
        hazard_seq_item tx = hazard_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            trap_flush == 1; md_busy == 1;
            stall_i == 1; stall_d == 1; buffer_empty == 1;
            mem_r == 1; reg_wr == 1;
            rd_ie inside {[5'd1:5'd31]};
            use_rs1 == 1; inst_19_15 == rd_ie;
            branch_taken == 1; pc_src == `PC_NEXT_IN;
        }) `uvm_fatal("CC02","Randomize failed")
        tx.trans_id = tx_id_counter++; tx.trans_type = "TCC02_ALL_CTRL_ONE";
        finish_item(tx);
    endtask
endclass

// TC-CC03: rd_ie = 5'b11111 (max)
class hazard_tccc03_rd_ie_max_seq extends hazard_base_seq;
    `uvm_object_utils(hazard_tccc03_rd_ie_max_seq)
    function new(string name = "hazard_tccc03_rd_ie_max_seq"); super.new(name); endfunction
    task body();
        hazard_seq_item tx;
        // Load-use with max rd_ie
        tx = hazard_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            rd_ie == 5'b11111;
            use_rs1 == 1; inst_19_15 == 5'b11111;
            mem_r == 1; reg_wr == 1;
            trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
            stall_i == 0; stall_d == 0; buffer_empty == 0;
        }) `uvm_fatal("CC03","Load-use max randomize failed")
        tx.trans_id = tx_id_counter++; tx.trans_type = "TCC03_RD_IE_MAX_LOADUSE";
        finish_item(tx);

        // Forwarding with max rd_ie
        tx = hazard_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            rd_ie == 5'b11111;
            use_rs1 == 1; inst_19_15 == 5'b11111;
            reg_wr == 1; mem_r == 0;
            trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
            stall_i == 0; stall_d == 0; buffer_empty == 0;
        }) `uvm_fatal("CC03","Fwd max randomize failed")
        tx.trans_id = tx_id_counter++; tx.trans_type = "TCC03_RD_IE_MAX_FWD";
        finish_item(tx);
    endtask
endclass

// TC-CC04: Both RS match rd_ie simultaneously
class hazard_tccc04_both_rs_match_seq extends hazard_base_seq;
    `uvm_object_utils(hazard_tccc04_both_rs_match_seq)
    function new(string name = "hazard_tccc04_both_rs_match_seq"); super.new(name); endfunction
    task body();
        hazard_seq_item tx = hazard_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            rd_ie inside {[5'd1:5'd31]};
            inst_19_15 == rd_ie; inst_24_20 == rd_ie;
            use_rs1 == 1; use_rs2 == 1;
            reg_wr == 1; mem_r == 0;
            trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
            stall_i == 0; stall_d == 0; buffer_empty == 0;
        }) `uvm_fatal("CC04","Randomize failed")
        tx.trans_id = tx_id_counter++; tx.trans_type = "TCC04_BOTH_RS_MATCH";
        finish_item(tx);
    endtask
endclass

// TC-CC05: Trap + md_busy same cycle — flush wins
class hazard_tccc05_trap_mdbusy_seq extends hazard_base_seq;
    `uvm_object_utils(hazard_tccc05_trap_mdbusy_seq)
    function new(string name = "hazard_tccc05_trap_mdbusy_seq"); super.new(name); endfunction
    task body();
        hazard_seq_item tx = hazard_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            trap_flush == 1; md_busy == 1;
            pc_src == `PC_NEXT_IN;
            stall_i == 0; stall_d == 0; buffer_empty == 0;
        }) `uvm_fatal("CC05","Randomize failed")
        tx.trans_id = tx_id_counter++; tx.trans_type = "TCC05_TRAP_MDBUSY";
        finish_item(tx);
    endtask
endclass

// TC-CC06: buffer_empty + stall_d — stall_d wins
class hazard_tccc06_buf_stalld_seq extends hazard_base_seq;
    `uvm_object_utils(hazard_tccc06_buf_stalld_seq)
    function new(string name = "hazard_tccc06_buf_stalld_seq"); super.new(name); endfunction
    task body();
        hazard_seq_item tx = hazard_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            buffer_empty == 1; stall_d == 1;
            trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
            mem_r == 0; reg_wr == 0; stall_i == 0;
        }) `uvm_fatal("CC06","Randomize failed")
        tx.trans_id = tx_id_counter++; tx.trans_type = "TCC06_BUF_STALLD";
        finish_item(tx);
    endtask
endclass

// TC-CC07: branch_taken + pc_src sweep — flush trigger and forwarding gate
class hazard_tccc07_pcsrc_sweep_seq extends hazard_base_seq;
    `uvm_object_utils(hazard_tccc07_pcsrc_sweep_seq)
    function new(string name = "hazard_tccc07_pcsrc_sweep_seq"); super.new(name); endfunction
    task body();
        hazard_seq_item tx;

        // branch_taken=1 triggers flush regardless of pc_src
        tx = hazard_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            trap_flush == 0; branch_taken == 1;
            md_busy == 0; stall_i == 0; stall_d == 0; buffer_empty == 0;
        }) `uvm_fatal("CC07","branch_taken randomize failed")
        tx.trans_id = tx_id_counter++;
        tx.trans_type = "TCC07_BRANCH_TAKEN";
        finish_item(tx);

        // pc_src sweep over all 8 values with branch_taken=0 — forwarding gate only
        for (int pcs = 0; pcs <= 7; pcs++) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            tx.c_pc_src_valid.constraint_mode(0);
            if (!tx.randomize() with {
                trap_flush == 0; branch_taken == 0;
                pc_src == pcs[2:0];
                md_busy == 0; stall_i == 0; stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("CC07","Randomize failed")
            tx.trans_id = tx_id_counter++;
            tx.trans_type = $sformatf("TCC07_PCSRC_%0d", pcs);
            finish_item(tx);
        end
        `uvm_info("TCC07","branch_taken + pc_src sweep done", UVM_LOW)
    endtask
endclass

// ============================================================
// ══ ERROR / ILLEGAL INPUT CASES ══════════════════════════════
// ============================================================

// TC-E01: Undefined pc_src (all 8 values) — now only affects forwarding gate
class hazard_tce01_undef_pcsrc_seq extends hazard_base_seq;
    `uvm_object_utils(hazard_tce01_undef_pcsrc_seq)
    function new(string name = "hazard_tce01_undef_pcsrc_seq"); super.new(name); endfunction
    task body();
        hazard_seq_item tx;
        // Sweep all 8 pc_src values, branch_taken held at 0 so we isolate
        // the forwarding-gate effect of pc_src (flush no longer depends on it)
        for (int pcs = 0; pcs <= 7; pcs++) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            tx.c_pc_src_valid.constraint_mode(0);
            if (!tx.randomize() with {
                trap_flush == 0; branch_taken == 0;
                pc_src == pcs[2:0];
                md_busy == 0; stall_i == 0; stall_d == 0; buffer_empty == 0;
                mem_r == 0; reg_wr == 0;
            }) `uvm_fatal("TE01","Randomize failed")
            tx.trans_id = tx_id_counter++;
            tx.trans_type = $sformatf("TE01_PCSRC_%0d", pcs);
            finish_item(tx);
        end
        `uvm_info("TE01","Undefined pc_src sweep done (forwarding gate only)", UVM_LOW)
    endtask
endclass

// TC-E02: Conflicting — use match but reg_wr=0 blocks forward and hazard
class hazard_tce02_x_rd_ie_seq extends hazard_base_seq;
    `uvm_object_utils(hazard_tce02_x_rd_ie_seq)
    function new(string name = "hazard_tce02_x_rd_ie_seq"); super.new(name); endfunction
    task body();
        hazard_seq_item tx;
        // Various rd_ie values with random reg addresses
        repeat (20) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN;
                md_busy == 0; stall_i == 0; stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("TE02","Randomize failed")
            tx.trans_id = tx_id_counter++; tx.trans_type = "TE02_RD_IE_SWEEP";
            finish_item(tx);
        end
        `uvm_info("TE02","rd_ie sweep done", UVM_LOW)
    endtask
endclass

// TC-E03: reg_wr=0 blocks both hazard and forwarding
class hazard_tce03_regwr0_no_fwd_seq extends hazard_base_seq;
    `uvm_object_utils(hazard_tce03_regwr0_no_fwd_seq)
    function new(string name = "hazard_tce03_regwr0_no_fwd_seq"); super.new(name); endfunction
    task body();
        hazard_seq_item tx = hazard_seq_item::type_id::create("tx");
        start_item(tx);
        if (!tx.randomize() with {
            use_rs1 == 1; rd_ie inside {[5'd1:5'd31]};
            inst_19_15 == rd_ie;
            reg_wr == 0; mem_r == 0;    // reg_wr=0 blocks both paths
            trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
            stall_i == 0; stall_d == 0; buffer_empty == 0;
        }) `uvm_fatal("TE03","Randomize failed")
        tx.trans_id = tx_id_counter++; tx.trans_type = "TE03_REGWR0_NO_FWD";
        finish_item(tx);
    endtask
endclass

// ============================================================
// ══ STRESS / BACK-TO-BACK SCENARIOS ══════════════════════════
// ============================================================

// TC-ST01: Back-to-Back Load-Use — 500 cycles
class hazard_tcst01_b2b_loaduse_seq extends hazard_base_seq;
    int unsigned num_cycles;
    `uvm_object_utils(hazard_tcst01_b2b_loaduse_seq)
    function new(string name = "hazard_tcst01_b2b_loaduse_seq");
        super.new(name); num_cycles = 500;
    endfunction
    task body();
        hazard_seq_item tx;
        for (int i = 0; i < num_cycles; i++) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            // Alternate between load-use condition and normal
            if (i % 2 == 0) begin
                if (!tx.randomize() with {
                    mem_r == 1; reg_wr == 1;
                    rd_ie inside {[5'd1:5'd15]};
                    use_rs1 == 1; inst_19_15 == rd_ie;
                    trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
                    stall_i == 0; stall_d == 0; buffer_empty == 0;
                }) `uvm_fatal("TST01","load-use randomize failed")
            end else begin
                if (!tx.randomize() with {
                    mem_r == 0; reg_wr == 0;
                    trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
                    stall_i == 0; stall_d == 0; buffer_empty == 0;
                }) `uvm_fatal("TST01","normal randomize failed")
            end
            tx.trans_id = tx_id_counter++; tx.trans_type = "TST01_B2B_LOADUSE";
            finish_item(tx);
        end
        `uvm_info("TST01", $sformatf("B2B load-use done — %0d cycles", num_cycles), UVM_LOW)
    endtask
endclass

// TC-ST02: Rapid Flush/Resume — toggle trap_flush 200 cycles
class hazard_tcst02_rapid_flush_seq extends hazard_base_seq;
    int unsigned num_cycles;
    `uvm_object_utils(hazard_tcst02_rapid_flush_seq)
    function new(string name = "hazard_tcst02_rapid_flush_seq");
        super.new(name); num_cycles = 200;
    endfunction
    task body();
        hazard_seq_item tx;
        for (int i = 0; i < num_cycles; i++) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == (i % 2);
                pc_src == `PC_NEXT_IN;
                md_busy == 0; stall_i == 0; stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("TST02","Randomize failed")
            tx.trans_id = tx_id_counter++; tx.trans_type = "TST02_RAPID_FLUSH";
            finish_item(tx);
        end
        `uvm_info("TST02", $sformatf("Rapid flush done — %0d cycles", num_cycles), UVM_LOW)
    endtask
endclass

// TC-ST03: Forwarding Every Cycle — 300 cycles
class hazard_tcst03_fwd_every_cycle_seq extends hazard_base_seq;
    int unsigned num_cycles;
    `uvm_object_utils(hazard_tcst03_fwd_every_cycle_seq)
    function new(string name = "hazard_tcst03_fwd_every_cycle_seq");
        super.new(name); num_cycles = 300;
    endfunction
    task body();
        hazard_seq_item tx;
        repeat (num_cycles) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                reg_wr == 1; mem_r == 0;
                rd_ie inside {[5'd1:5'd31]};
                use_rs1 == 1; inst_19_15 == rd_ie;
                trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
                stall_i == 0; stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("TST03","Randomize failed")
            tx.trans_id = tx_id_counter++; tx.trans_type = "TST03_FWD_EVERY";
            finish_item(tx);
        end
        `uvm_info("TST03", $sformatf("Fwd every cycle done — %0d cycles", num_cycles), UVM_LOW)
    endtask
endclass

// TC-ST04: Max Duration Random — 100,000 cycles
class hazard_tcst04_max_random_seq extends hazard_base_seq;
    int unsigned num_tx;
    `uvm_object_utils(hazard_tcst04_max_random_seq)
    function new(string name = "hazard_tcst04_max_random_seq");
        super.new(name); num_tx = 100000;
    endfunction
    task body();
        hazard_seq_item tx;
        repeat (num_tx) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            tx.c_pc_src_valid.constraint_mode(0);
            if (!tx.randomize())
                `uvm_fatal("TST04","Randomize failed")
            tx.trans_id = tx_id_counter++; tx.trans_type = "TST04_MAX_RAND";
            finish_item(tx);
        end
        `uvm_info("TST04", $sformatf("Max random done — %0d tx", num_tx), UVM_LOW)
    endtask
endclass

// ============================================================
// ══ REGRESSION SEQUENCE ══════════════════════════════════════
// Runs ALL test cases from the verification plan in order.
// ============================================================

// ============================================================
// ══ BRANCH COVERAGE CLOSURE SEQUENCES ════════════════════════
//
// These sequences target the exact RTL branch arms that are
// missed by the existing test suite and are responsible for
// the gap between 80% and ≥95% branch coverage.
//
// The HazardUnit always@(*) has this branch structure:
//
//  [B1-T/B1-F]  if (trap_flush || pc_src != PC_NEXT_IN)
//  [B2-T/B2-F]  else if (md_busy)
//  [B3-T/B3-F]  else if (load-use)
//               load-use sub-expression:
//  [B4-T/B4-F]    (use_rs1 && inst_19_15==rd_ie) — RS1 arm
//  [B5-T/B5-F]    (use_rs2 && inst_24_20==rd_ie) — RS2 arm
//  [B6-T/B6-F]  else if (stall_i)
//  [B7-T/B7-F]  else if (stall_d)
//  [B8-T/B8-F]  else if (buffer_empty)
//  [B9-T/B9-F]  if (fw_1 condition)  [independent]
//  [B10-T/B10-F] if (fw_2 condition) [independent]
//
// Typically missing after basic regression:
//   • stall_i NOT taken when higher-priority fires (covered implicitly
//     but the else-arm of B6 when md_busy or load_use fires may miss)
//   • load-use RS1-only arm vs RS2-only arm vs both
//   • buffer_empty NOT taken (else arm)
//   • fw_2 taken with no forwarding on RS1 (fw_2 alone)
//   • All lower-priority branches when a higher one preempts them
// ============================================================

// ------------------------------------------------------------
// BCov-01 — Exhaust every priority level in isolation
//           One transaction per level, all others forced off.
//           Covers B1-T through B8-T plus B1-F through B8-F.
// ------------------------------------------------------------
class hazard_bcov01_priority_isolation_seq extends hazard_base_seq;
    `uvm_object_utils(hazard_bcov01_priority_isolation_seq)
    function new(string name = "hazard_bcov01_priority_isolation_seq");
        super.new(name);
    endfunction

    task body();
        hazard_seq_item tx;

        // --- B1-T: flush fires, everything else 0 ---
        repeat (5) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 1; pc_src == `PC_NEXT_IN;
                md_busy == 0; stall_i == 0; stall_d == 0;
                buffer_empty == 0; mem_r == 0; reg_wr == 0;
                use_rs1 == 0; use_rs2 == 0;
            }) `uvm_fatal("BCOV01","B1-T fail")
            tx.trans_id = tx_id_counter++; tx.trans_type = "BCOV01_B1T";
            finish_item(tx);
        end

        // --- B1-F / B2-T: no flush, md_busy fires ---
        repeat (5) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN;
                md_busy == 1;
                stall_i == 0; stall_d == 0; buffer_empty == 0;
                mem_r == 0; reg_wr == 0;
            }) `uvm_fatal("BCOV01","B2-T fail")
            tx.trans_id = tx_id_counter++; tx.trans_type = "BCOV01_B2T";
            finish_item(tx);
        end

        // --- B2-F / B3-T (RS1 only): no flush, no md_busy, RS1 load-use ---
        repeat (5) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
                mem_r == 1; reg_wr == 1;
                rd_ie inside {[5'd1:5'd15]};
                use_rs1 == 1; inst_19_15 == rd_ie;
                use_rs2 == 0;
                stall_i == 0; stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("BCOV01","B3-T RS1 fail")
            tx.trans_id = tx_id_counter++; tx.trans_type = "BCOV01_B3T_RS1";
            finish_item(tx);
        end

        // --- B3-T (RS2 only): no flush, no md_busy, RS2 load-use only ---
        repeat (5) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
                mem_r == 1; reg_wr == 1;
                rd_ie inside {[5'd16:5'd31]};
                use_rs2 == 1; inst_24_20 == rd_ie;
                use_rs1 == 0;
                stall_i == 0; stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("BCOV01","B3-T RS2 fail")
            tx.trans_id = tx_id_counter++; tx.trans_type = "BCOV01_B3T_RS2";
            finish_item(tx);
        end

        // --- B3-T (both RS1+RS2): load-use via both source regs ---
        repeat (5) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
                mem_r == 1; reg_wr == 1;
                rd_ie inside {[5'd1:5'd15]};
                use_rs1 == 1; use_rs2 == 1;
                inst_19_15 == rd_ie; inst_24_20 == rd_ie;
                stall_i == 0; stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("BCOV01","B3-T both fail")
            tx.trans_id = tx_id_counter++; tx.trans_type = "BCOV01_B3T_BOTH";
            finish_item(tx);
        end

        // --- B3-F / B4-T: no flush, no md_busy, no load-use → stall_i ---
        repeat (5) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
                mem_r == 0; reg_wr == 0;      // no load-use possible
                use_rs1 == 0; use_rs2 == 0;
                stall_i == 1;
                stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("BCOV01","B4-T fail")
            tx.trans_id = tx_id_counter++; tx.trans_type = "BCOV01_B4T_STALLI";
            finish_item(tx);
        end

        // --- B4-F / B5-T: no flush, no md_busy, no load-use, no stall_i → stall_d ---
        repeat (5) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
                mem_r == 0; reg_wr == 0;
                use_rs1 == 0; use_rs2 == 0;
                stall_i == 0; stall_d == 1;
                buffer_empty == 0;
            }) `uvm_fatal("BCOV01","B5-T fail")
            tx.trans_id = tx_id_counter++; tx.trans_type = "BCOV01_B5T_STALLD";
            finish_item(tx);
        end

        // --- B5-F / B6-T: only buffer_empty active ---
        repeat (5) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
                mem_r == 0; reg_wr == 0;
                use_rs1 == 0; use_rs2 == 0;
                stall_i == 0; stall_d == 0;
                buffer_empty == 1;
            }) `uvm_fatal("BCOV01","B6-T fail")
            tx.trans_id = tx_id_counter++; tx.trans_type = "BCOV01_B6T_BUF";
            finish_item(tx);
        end

        // --- B6-F: all priority levels false — pure idle ---
        repeat (5) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
                mem_r == 0; reg_wr == 0;
                use_rs1 == 0; use_rs2 == 0;
                stall_i == 0; stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("BCOV01","B6-F idle fail")
            tx.trans_id = tx_id_counter++; tx.trans_type = "BCOV01_B6F_IDLE";
            finish_item(tx);
        end

        `uvm_info("BCOV01","Priority isolation done", UVM_LOW)
    endtask
endclass

// ------------------------------------------------------------
// BCov-02 — Higher-priority preempts each lower level
//           Ensures the "not-taken" arm of B2-B6 is exercised
//           when a higher-priority condition fires in the same
//           cycle — these are the branches VCS marks "not hit".
// ------------------------------------------------------------
class hazard_bcov02_preemption_seq extends hazard_base_seq;
    `uvm_object_utils(hazard_bcov02_preemption_seq)
    function new(string name = "hazard_bcov02_preemption_seq");
        super.new(name);
    endfunction

    task body();
        hazard_seq_item tx;

        // flush preempts md_busy (md_busy B2 else-arm when flush fires)
        repeat (10) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 1; md_busy == 1;
                pc_src == `PC_NEXT_IN;
                stall_i == 0; stall_d == 0; buffer_empty == 0;
                mem_r == 0; reg_wr == 0;
            }) `uvm_fatal("BCOV02","flush+mdbusy fail")
            tx.trans_id = tx_id_counter++; tx.trans_type = "BCOV02_FLUSH_PREEMPTS_MD";
            finish_item(tx);
        end

        // flush preempts load-use
        repeat (10) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 1;
                pc_src == `PC_NEXT_IN; md_busy == 0;
                mem_r == 1; reg_wr == 1;
                rd_ie inside {[5'd1:5'd15]};
                use_rs1 == 1; inst_19_15 == rd_ie;
                stall_i == 0; stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("BCOV02","flush+loaduse fail")
            tx.trans_id = tx_id_counter++; tx.trans_type = "BCOV02_FLUSH_PREEMPTS_LU";
            finish_item(tx);
        end

        // flush preempts stall_i
        repeat (10) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 1; stall_i == 1;
                pc_src == `PC_NEXT_IN; md_busy == 0;
                mem_r == 0; reg_wr == 0;
                stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("BCOV02","flush+stalli fail")
            tx.trans_id = tx_id_counter++; tx.trans_type = "BCOV02_FLUSH_PREEMPTS_SI";
            finish_item(tx);
        end

        // flush preempts stall_d
        repeat (10) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 1; stall_d == 1;
                pc_src == `PC_NEXT_IN; md_busy == 0;
                mem_r == 0; reg_wr == 0;
                stall_i == 0; buffer_empty == 0;
            }) `uvm_fatal("BCOV02","flush+stalld fail")
            tx.trans_id = tx_id_counter++; tx.trans_type = "BCOV02_FLUSH_PREEMPTS_SD";
            finish_item(tx);
        end

        // flush preempts buffer_empty
        repeat (10) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 1; buffer_empty == 1;
                pc_src == `PC_NEXT_IN; md_busy == 0;
                mem_r == 0; reg_wr == 0;
                stall_i == 0; stall_d == 0;
            }) `uvm_fatal("BCOV02","flush+bufempty fail")
            tx.trans_id = tx_id_counter++; tx.trans_type = "BCOV02_FLUSH_PREEMPTS_BUF";
            finish_item(tx);
        end

        // md_busy preempts load-use (md_busy is higher priority)
        repeat (10) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN;
                md_busy == 1;
                mem_r == 1; reg_wr == 1;
                rd_ie inside {[5'd1:5'd15]};
                use_rs1 == 1; inst_19_15 == rd_ie;
                stall_i == 0; stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("BCOV02","mdbusy+loaduse fail")
            tx.trans_id = tx_id_counter++; tx.trans_type = "BCOV02_MD_PREEMPTS_LU";
            finish_item(tx);
        end

        // md_busy preempts stall_i
        repeat (10) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN;
                md_busy == 1; stall_i == 1;
                mem_r == 0; reg_wr == 0;
                stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("BCOV02","mdbusy+stalli fail")
            tx.trans_id = tx_id_counter++; tx.trans_type = "BCOV02_MD_PREEMPTS_SI";
            finish_item(tx);
        end

        // md_busy preempts stall_d
        repeat (10) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN;
                md_busy == 1; stall_d == 1;
                mem_r == 0; reg_wr == 0;
                stall_i == 0; buffer_empty == 0;
            }) `uvm_fatal("BCOV02","mdbusy+stalld fail")
            tx.trans_id = tx_id_counter++; tx.trans_type = "BCOV02_MD_PREEMPTS_SD";
            finish_item(tx);
        end

        // md_busy preempts buffer_empty
        repeat (10) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN;
                md_busy == 1; buffer_empty == 1;
                mem_r == 0; reg_wr == 0;
                stall_i == 0; stall_d == 0;
            }) `uvm_fatal("BCOV02","mdbusy+bufempty fail")
            tx.trans_id = tx_id_counter++; tx.trans_type = "BCOV02_MD_PREEMPTS_BUF";
            finish_item(tx);
        end

        // load-use preempts stall_i
        repeat (10) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
                mem_r == 1; reg_wr == 1;
                rd_ie inside {[5'd1:5'd15]};
                use_rs1 == 1; inst_19_15 == rd_ie;
                stall_i == 1;
                stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("BCOV02","loaduse+stalli fail")
            tx.trans_id = tx_id_counter++; tx.trans_type = "BCOV02_LU_PREEMPTS_SI";
            finish_item(tx);
        end

        // load-use preempts stall_d
        repeat (10) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
                mem_r == 1; reg_wr == 1;
                rd_ie inside {[5'd1:5'd15]};
                use_rs1 == 1; inst_19_15 == rd_ie;
                stall_i == 0; stall_d == 1;
                buffer_empty == 0;
            }) `uvm_fatal("BCOV02","loaduse+stalld fail")
            tx.trans_id = tx_id_counter++; tx.trans_type = "BCOV02_LU_PREEMPTS_SD";
            finish_item(tx);
        end

        // load-use preempts buffer_empty
        repeat (10) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
                mem_r == 1; reg_wr == 1;
                rd_ie inside {[5'd1:5'd15]};
                use_rs1 == 1; inst_19_15 == rd_ie;
                stall_i == 0; stall_d == 0; buffer_empty == 1;
            }) `uvm_fatal("BCOV02","loaduse+bufempty fail")
            tx.trans_id = tx_id_counter++; tx.trans_type = "BCOV02_LU_PREEMPTS_BUF";
            finish_item(tx);
        end

        // stall_i preempts stall_d
        repeat (10) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
                mem_r == 0; reg_wr == 0; use_rs1 == 0; use_rs2 == 0;
                stall_i == 1; stall_d == 1;
                buffer_empty == 0;
            }) `uvm_fatal("BCOV02","stalli+stalld fail")
            tx.trans_id = tx_id_counter++; tx.trans_type = "BCOV02_SI_PREEMPTS_SD";
            finish_item(tx);
        end

        // stall_i preempts buffer_empty
        repeat (10) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
                mem_r == 0; reg_wr == 0; use_rs1 == 0; use_rs2 == 0;
                stall_i == 1; stall_d == 0; buffer_empty == 1;
            }) `uvm_fatal("BCOV02","stalli+bufempty fail")
            tx.trans_id = tx_id_counter++; tx.trans_type = "BCOV02_SI_PREEMPTS_BUF";
            finish_item(tx);
        end

        // stall_d preempts buffer_empty
        repeat (10) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
                mem_r == 0; reg_wr == 0; use_rs1 == 0; use_rs2 == 0;
                stall_i == 0; stall_d == 1; buffer_empty == 1;
            }) `uvm_fatal("BCOV02","stalld+bufempty fail")
            tx.trans_id = tx_id_counter++; tx.trans_type = "BCOV02_SD_PREEMPTS_BUF";
            finish_item(tx);
        end

        `uvm_info("BCOV02","Preemption sequence done", UVM_LOW)
    endtask
endclass

// ------------------------------------------------------------
// BCov-03 — Load-use sub-expression arms
//           The || inside the load-use condition has two arms:
//           (use_rs1 && inst_19_15==rd_ie) and
//           (use_rs2 && inst_24_20==rd_ie)
//           VCS tracks each side of || as a branch point.
//           Force each arm independently and both together.
// ------------------------------------------------------------
class hazard_bcov03_loaduse_subexpr_seq extends hazard_base_seq;
    `uvm_object_utils(hazard_bcov03_loaduse_subexpr_seq)
    function new(string name = "hazard_bcov03_loaduse_subexpr_seq");
        super.new(name);
    endfunction

    task body();
        hazard_seq_item tx;

        // RS1 arm true, RS2 arm explicitly false (address mismatch)
        repeat (20) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
                mem_r == 1; reg_wr == 1;
                rd_ie inside {[5'd1:5'd15]};
                use_rs1 == 1; inst_19_15 == rd_ie;
                use_rs2 == 1; inst_24_20 != rd_ie; // RS2 explicitly NOT matching
                stall_i == 0; stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("BCOV03","RS1-only fail")
            tx.trans_id = tx_id_counter++; tx.trans_type = "BCOV03_LU_RS1_ONLY";
            finish_item(tx);
        end

        // RS2 arm true, RS1 arm explicitly false (address mismatch)
        repeat (20) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
                mem_r == 1; reg_wr == 1;
                rd_ie inside {[5'd16:5'd31]};
                use_rs2 == 1; inst_24_20 == rd_ie;
                use_rs1 == 1; inst_19_15 != rd_ie; // RS1 explicitly NOT matching
                stall_i == 0; stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("BCOV03","RS2-only fail")
            tx.trans_id = tx_id_counter++; tx.trans_type = "BCOV03_LU_RS2_ONLY";
            finish_item(tx);
        end

        // Both arms true (both sources match rd_ie)
        repeat (20) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
                mem_r == 1; reg_wr == 1;
                rd_ie inside {[5'd1:5'd15]};
                use_rs1 == 1; use_rs2 == 1;
                inst_19_15 == rd_ie; inst_24_20 == rd_ie;
                stall_i == 0; stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("BCOV03","both RS fail")
            tx.trans_id = tx_id_counter++; tx.trans_type = "BCOV03_LU_BOTH_RS";
            finish_item(tx);
        end

        // Neither arm true (use_rs1=1 but addresses don't match — no hazard)
        repeat (20) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
                mem_r == 1; reg_wr == 1;
                rd_ie inside {[5'd1:5'd15]};
                use_rs1 == 1; inst_19_15 != rd_ie;
                use_rs2 == 1; inst_24_20 != rd_ie;
                stall_i == 0; stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("BCOV03","no-match fail")
            tx.trans_id = tx_id_counter++; tx.trans_type = "BCOV03_LU_NO_MATCH";
            finish_item(tx);
        end

        // use_rs1=0 and use_rs2=0 — rs guard prevents hazard
        repeat (10) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
                mem_r == 1; reg_wr == 1;
                rd_ie inside {[5'd1:5'd15]};
                use_rs1 == 0; use_rs2 == 0;
                stall_i == 0; stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("BCOV03","use=0 fail")
            tx.trans_id = tx_id_counter++; tx.trans_type = "BCOV03_LU_USE_ZERO";
            finish_item(tx);
        end

        // rd_ie==0 guard: address match but rd_ie=0 blocks hazard
        repeat (10) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
                mem_r == 1; reg_wr == 1;
                rd_ie == 5'd0;
                use_rs1 == 1; inst_19_15 == 5'd0;
                stall_i == 0; stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("BCOV03","rd_ie=0 fail")
            tx.trans_id = tx_id_counter++; tx.trans_type = "BCOV03_LU_X0_GUARD";
            finish_item(tx);
        end

        `uvm_info("BCOV03","Load-use sub-expression done", UVM_LOW)
    endtask
endclass

// ------------------------------------------------------------
// BCov-04 — Forwarding sub-expression arms
//           The forwarding if-conditions also have || and &&
//           sub-branches. Target each independently.
// ------------------------------------------------------------
class hazard_bcov04_forwarding_subexpr_seq extends hazard_base_seq;
    `uvm_object_utils(hazard_bcov04_forwarding_subexpr_seq)
    function new(string name = "hazard_bcov04_forwarding_subexpr_seq");
        super.new(name);
    endfunction

    task body();
        hazard_seq_item tx;

        // fw_1 fires, fw_2 does NOT (RS2 address mismatch)
        repeat (30) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
                mem_r == 0; reg_wr == 1;
                rd_ie inside {[5'd1:5'd15]};
                use_rs1 == 1; inst_19_15 == rd_ie;
                use_rs2 == 1; inst_24_20 != rd_ie; // fw_2 NOT firing
                stall_i == 0; stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("BCOV04","fw1-only fail")
            tx.trans_id = tx_id_counter++; tx.trans_type = "BCOV04_FW1_ONLY";
            finish_item(tx);
        end

        // fw_2 fires, fw_1 does NOT (RS1 address mismatch)
        repeat (30) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
                mem_r == 0; reg_wr == 1;
                rd_ie inside {[5'd16:5'd31]};
                use_rs2 == 1; inst_24_20 == rd_ie;
                use_rs1 == 1; inst_19_15 != rd_ie; // fw_1 NOT firing
                stall_i == 0; stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("BCOV04","fw2-only fail")
            tx.trans_id = tx_id_counter++; tx.trans_type = "BCOV04_FW2_ONLY";
            finish_item(tx);
        end

        // Neither fw fires: use_rs1=1, use_rs2=1 but addresses don't match
        repeat (20) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
                mem_r == 0; reg_wr == 1;
                rd_ie inside {[5'd1:5'd15]};
                use_rs1 == 1; inst_19_15 != rd_ie;
                use_rs2 == 1; inst_24_20 != rd_ie;
                stall_i == 0; stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("BCOV04","no-fw fail")
            tx.trans_id = tx_id_counter++; tx.trans_type = "BCOV04_FW_NEITHER";
            finish_item(tx);
        end

        // fw blocked because mem_r=1 (load in ID/IE blocks forwarding)
        repeat (20) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
                mem_r == 1; reg_wr == 1;   // mem_r=1 blocks fw
                rd_ie inside {[5'd1:5'd15]};
                use_rs1 == 1; inst_19_15 == rd_ie;
                use_rs2 == 1; inst_24_20 == rd_ie;
                stall_i == 0; stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("BCOV04","fw-blocked fail")
            tx.trans_id = tx_id_counter++; tx.trans_type = "BCOV04_FW_BLOCKED_MEM";
            finish_item(tx);
        end

        // fw blocked because rd_ie==0
        repeat (10) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
                mem_r == 0; reg_wr == 1;
                rd_ie == 5'd0;
                use_rs1 == 1; inst_19_15 == 5'd0;
                use_rs2 == 1; inst_24_20 == 5'd0;
                stall_i == 0; stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("BCOV04","fw-x0 fail")
            tx.trans_id = tx_id_counter++; tx.trans_type = "BCOV04_FW_BLOCKED_X0";
            finish_item(tx);
        end

        // fw fires concurrently with flush (forwarding is independent)
        repeat (20) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 1;  // flush fires
                pc_src == `PC_NEXT_IN; md_busy == 0;
                mem_r == 0; reg_wr == 1;
                rd_ie inside {[5'd1:5'd15]};
                use_rs1 == 1; inst_19_15 == rd_ie;
                stall_i == 0; stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("BCOV04","fw+flush fail")
            tx.trans_id = tx_id_counter++; tx.trans_type = "BCOV04_FW_WITH_FLUSH";
            finish_item(tx);
        end

        `uvm_info("BCOV04","Forwarding sub-expression done", UVM_LOW)
    endtask
endclass

// ------------------------------------------------------------
// BCov-05 — branch_taken and pc_src branch arms
//           branch_taken now drives the flush condition;
//           pc_src only drives the forwarding gate.
//           Cover both independently.
// ------------------------------------------------------------
class hazard_bcov05_pcsrc_branch_seq extends hazard_base_seq;
    `uvm_object_utils(hazard_bcov05_pcsrc_branch_seq)
    function new(string name = "hazard_bcov05_pcsrc_branch_seq");
        super.new(name);
    endfunction

    task body();
        hazard_seq_item tx;

        // branch_taken=1 × 20 reps — taken arm of the flush OR
        repeat (20) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; branch_taken == 1;
                md_busy == 0; stall_i == 0; stall_d == 0;
                buffer_empty == 0; mem_r == 0; reg_wr == 0;
            }) `uvm_fatal("BCOV05","branch_taken=1 fail")
            tx.trans_id = tx_id_counter++;
            tx.trans_type = "BCOV05_BRANCH_TAKEN_1";
            finish_item(tx);
        end

        // branch_taken=0 × 20 reps — not-taken arm of the flush OR
        repeat (20) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; branch_taken == 0;
                md_busy == 0; stall_i == 0; stall_d == 0;
                buffer_empty == 0; mem_r == 0; reg_wr == 0;
            }) `uvm_fatal("BCOV05","branch_taken=0 fail")
            tx.trans_id = tx_id_counter++;
            tx.trans_type = "BCOV05_BRANCH_TAKEN_0";
            finish_item(tx);
        end

        // pc_src sweep for forwarding-gate coverage (all 8 values)
        for (int pcs = 0; pcs <= 7; pcs++) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            tx.c_pc_src_valid.constraint_mode(0);
            if (!tx.randomize() with {
                trap_flush == 0; branch_taken == 0;
                pc_src == pcs[2:0];
                md_busy == 0; stall_i == 0; stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("BCOV05","pcsrc fwd-gate fail")
            tx.trans_id = tx_id_counter++;
            tx.trans_type = $sformatf("BCOV05_PCSRC_FWDGATE_%0b", pcs[2:0]);
            finish_item(tx);
        end

        `uvm_info("BCOV05","branch_taken + pc_src forwarding-gate sweep done", UVM_LOW)
    endtask
endclass

// ------------------------------------------------------------
// BCov-06 — Short-circuit sub-expression closure
//
// VCS records each side of || and each factor of && as its own
// branch arc.  The missing arcs are:
//
//  Load-use  || :
//    L1: left==false (use_rs1=0 OR addr mismatch) AND right==true
//    L2: left==true  — already covered by BCov03
//    L3: both false  — already covered
//
//  fw_1 && chain:
//    F1a: addr match && use_rs1==0  → && false because use_rs1 fails
//    F1b: use_rs1==1 && addr mismatch → && false because addr fails
//
//  fw_2 && chain:
//    F2a: addr match && use_rs2==0  → && false because use_rs2 fails
//    F2b: use_rs2==1 && addr mismatch → && false because addr fails
// ------------------------------------------------------------
class hazard_bcov06_shortcircuit_seq extends hazard_base_seq;
    `uvm_object_utils(hazard_bcov06_shortcircuit_seq)
    function new(string name = "hazard_bcov06_shortcircuit_seq");
        super.new(name);
    endfunction

    task body();
        hazard_seq_item tx;

        // ── Load-use || right-arm only ─────────────────────────────
        // use_rs1=0 (left arm false), use_rs2=1 + match (right arm true)
        // Forces VCS to evaluate the right operand of ||
        repeat (30) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
                mem_r == 1; reg_wr == 1;
                rd_ie inside {[5'd1:5'd31]};
                use_rs1 == 0;                  // left || arm is false
                use_rs2 == 1;
                inst_24_20 == rd_ie;           // right || arm is true
                stall_i == 0; stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("BCOV06","LU right-arm fail")
            tx.trans_id = tx_id_counter++;
            tx.trans_type = "BCOV06_LU_RIGHT_ARM";
            finish_item(tx);
        end

        // use_rs1=1 + addr mismatch (left && fails), use_rs2=1 + match
        repeat (30) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
                mem_r == 1; reg_wr == 1;
                rd_ie inside {[5'd1:5'd15]};
                use_rs1 == 1;
                inst_19_15 != rd_ie;           // left && addr factor false
                use_rs2 == 1;
                inst_24_20 == rd_ie;           // right || arm true
                stall_i == 0; stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("BCOV06","LU rs1-miss rs2-hit fail")
            tx.trans_id = tx_id_counter++;
            tx.trans_type = "BCOV06_LU_RS1MISS_RS2HIT";
            finish_item(tx);
        end

        // ── fw_1 && individual factors ─────────────────────────────
        // addr matches but use_rs1=0 → first && factor that fails
        repeat (20) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
                mem_r == 0; reg_wr == 1;
                rd_ie inside {[5'd1:5'd31]};
                inst_19_15 == rd_ie;           // addr match
                use_rs1 == 0;                  // but use_rs1 false → fw_1 blocked
                stall_i == 0; stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("BCOV06","fw1-nomatch-use fail")
            tx.trans_id = tx_id_counter++;
            tx.trans_type = "BCOV06_FW1_ADDR_MATCH_USE0";
            finish_item(tx);
        end

        // use_rs1=1 but addr mismatch → addr factor fails in fw_1 &&
        repeat (20) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
                mem_r == 0; reg_wr == 1;
                rd_ie inside {[5'd1:5'd15]};
                inst_19_15 != rd_ie;           // addr mismatch → fw_1 off
                use_rs1 == 1;
                stall_i == 0; stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("BCOV06","fw1-use1-addrmiss fail")
            tx.trans_id = tx_id_counter++;
            tx.trans_type = "BCOV06_FW1_USE1_ADDRMISS";
            finish_item(tx);
        end

        // reg_wr=0 with address match and use_rs1=1 → reg_wr factor fails
        repeat (10) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
                mem_r == 0; reg_wr == 0;       // reg_wr false → fw_1 off
                rd_ie inside {[5'd1:5'd31]};
                inst_19_15 == rd_ie;
                use_rs1 == 1;
                stall_i == 0; stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("BCOV06","fw1-regwr0 fail")
            tx.trans_id = tx_id_counter++;
            tx.trans_type = "BCOV06_FW1_REGWR0";
            finish_item(tx);
        end

        // ── fw_2 && individual factors ─────────────────────────────
        // addr matches but use_rs2=0 → fw_2 blocked at use_rs2 factor
        repeat (20) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
                mem_r == 0; reg_wr == 1;
                rd_ie inside {[5'd1:5'd31]};
                inst_24_20 == rd_ie;           // addr match
                use_rs2 == 0;                  // use_rs2 false → fw_2 off
                stall_i == 0; stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("BCOV06","fw2-addrmatch-use0 fail")
            tx.trans_id = tx_id_counter++;
            tx.trans_type = "BCOV06_FW2_ADDR_MATCH_USE0";
            finish_item(tx);
        end

        // use_rs2=1 but addr mismatch → addr factor fails in fw_2 &&
        repeat (20) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
                mem_r == 0; reg_wr == 1;
                rd_ie inside {[5'd1:5'd31]};
                inst_24_20 != rd_ie;           // addr mismatch → fw_2 off
                use_rs2 == 1;
                stall_i == 0; stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("BCOV06","fw2-use1-addrmiss fail")
            tx.trans_id = tx_id_counter++;
            tx.trans_type = "BCOV06_FW2_USE1_ADDRMISS";
            finish_item(tx);
        end

        // reg_wr=0 with address match and use_rs2=1 → reg_wr factor fails
        repeat (10) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
                mem_r == 0; reg_wr == 0;
                rd_ie inside {[5'd1:5'd31]};
                inst_24_20 == rd_ie;
                use_rs2 == 1;
                stall_i == 0; stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("BCOV06","fw2-regwr0 fail")
            tx.trans_id = tx_id_counter++;
            tx.trans_type = "BCOV06_FW2_REGWR0";
            finish_item(tx);
        end

        // ── mem_r=1 blocks forwarding — !mem_r factor false ───────
        // Both fw_1 and fw_2 conditions include !mem_r.
        // Force mem_r=1 with addr match + use — so the !mem_r factor
        // itself is the one that kills forwarding.
        repeat (20) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            if (!tx.randomize() with {
                trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0;
                mem_r == 1;                    // !mem_r = false → fw off
                reg_wr == 1;
                rd_ie inside {[5'd1:5'd15]};
                inst_19_15 == rd_ie; use_rs1 == 1;
                inst_24_20 == rd_ie; use_rs2 == 1;
                stall_i == 0; stall_d == 0; buffer_empty == 0;
            }) `uvm_fatal("BCOV06","fw-memr-block fail")
            tx.trans_id = tx_id_counter++;
            tx.trans_type = "BCOV06_FW_MEM_R_BLOCK";
            finish_item(tx);
        end

        `uvm_info("BCOV06",
            "Short-circuit sub-expression closure done", UVM_LOW)
    endtask
endclass

// TC-D16 / BCov-07 — trap_flush asserted while pc_src sweeps all values
// Closes cg_pc_src_trap cross bins (pc_branch/pc_jump/pc_trap/pc_other × flush)
class hazard_bcov07_trap_pcsrc_cross_seq extends hazard_base_seq;
    `uvm_object_utils(hazard_bcov07_trap_pcsrc_cross_seq)
    function new(string name = "hazard_bcov07_trap_pcsrc_cross_seq");
        super.new(name);
    endfunction

    task body();
        hazard_seq_item tx;
        for (int pcs = 0; pcs <= 7; pcs++) begin
            tx = hazard_seq_item::type_id::create("tx");
            start_item(tx);
            tx.c_pc_src_valid.constraint_mode(0);   // allow all 8 pc_src values
            if (!tx.randomize() with {
                trap_flush == 1;
                pc_src == pcs[2:0];
                branch_taken == 0;
                md_busy == 0; stall_i == 0; stall_d == 0; buffer_empty == 0;
                mem_r == 0; reg_wr == 0;
            }) `uvm_fatal("BCOV07","trap+pcsrc cross fail")
            tx.trans_id = tx_id_counter++;
            tx.trans_type = $sformatf("BCOV07_TRAP_PCSRC_%0d", pcs);
            finish_item(tx);
        end
        `uvm_info("BCOV07","trap_flush x pc_src cross closure done", UVM_LOW)
    endtask
endclass

class hazard_regression_seq extends hazard_base_seq;

    `uvm_object_utils(hazard_regression_seq)
    function new(string name = "hazard_regression_seq"); super.new(name); endfunction

    `define RUN_SEQ(SEQ_T, NAME) \
        begin \
            SEQ_T s; \
            s = SEQ_T::type_id::create(NAME); \
            s.start(m_sequencer); \
        end

    task body();

        `uvm_info("HAZARD_REGR","═══ SANITY ═══", UVM_LOW)
        `RUN_SEQ(hazard_sanity_seq, "sanity")

        `uvm_info("HAZARD_REGR","═══ DIRECTED ═══", UVM_LOW)
        `RUN_SEQ(hazard_tcd01_no_hazard_seq,    "td01")
        `RUN_SEQ(hazard_tcd02_trap_flush_seq,   "td02")
        `RUN_SEQ(hazard_tcd03_branch_flush_seq, "td03")
        `RUN_SEQ(hazard_tcd04_mdbusy_seq,       "td04")
        `RUN_SEQ(hazard_tcd05_loaduse_rs1_seq,  "td05")
        `RUN_SEQ(hazard_tcd06_loaduse_rs2_seq,  "td06")
        `RUN_SEQ(hazard_tcd07_stalli_seq,       "td07")
        `RUN_SEQ(hazard_tcd08_stalld_seq,       "td08")
        `RUN_SEQ(hazard_tcd09_buffer_seq,       "td09")
        `RUN_SEQ(hazard_tcd10_fw1_seq,          "td10")
        `RUN_SEQ(hazard_tcd11_fw2_seq,          "td11")
        `RUN_SEQ(hazard_tcd12_fw_both_seq,      "td12")
        `RUN_SEQ(hazard_tcd13_x0_no_hazard_seq, "td13")
        `RUN_SEQ(hazard_tcd14_x0_no_fwd_seq,    "td14")
        `RUN_SEQ(hazard_tcd15_no_fwd_load_seq,  "td15")
        `uvm_info("HAZARD_REGR","Directed DONE", UVM_LOW)

        `uvm_info("HAZARD_REGR","═══ RANDOM ═══", UVM_LOW)
        begin
            hazard_tcr01_full_random_seq s;
            s = hazard_tcr01_full_random_seq::type_id::create("tr01");
            s.num_tx = 5000; s.start(m_sequencer);
        end
        begin
            hazard_tcr02_pcsrc_sweep_seq s;
            s = hazard_tcr02_pcsrc_sweep_seq::type_id::create("tr02");
            s.num_tx = 500; s.start(m_sequencer);
        end
        `uvm_info("HAZARD_REGR","Random DONE", UVM_LOW)

        `uvm_info("HAZARD_REGR","═══ CONSTRAINED RANDOM ═══", UVM_LOW)
        begin
            hazard_tccr01_weighted_flush_seq s;
            s = hazard_tccr01_weighted_flush_seq::type_id::create("tcr01");
            s.num_tx = 500; s.start(m_sequencer);
        end
        begin
            hazard_tccr02_loaduse_stress_seq s;
            s = hazard_tccr02_loaduse_stress_seq::type_id::create("tcr02");
            s.num_tx = 200; s.start(m_sequencer);
        end
        begin
            hazard_tccr03_fwd_no_load_seq s;
            s = hazard_tccr03_fwd_no_load_seq::type_id::create("tcr03");
            s.num_tx = 200; s.start(m_sequencer);
        end
        begin
            hazard_tccr04_sim_stalls_seq s;
            s = hazard_tccr04_sim_stalls_seq::type_id::create("tcr04");
            s.num_tx = 200; s.start(m_sequencer);
        end
        begin
            hazard_tccr05_mdbusy_loaduse_seq s;
            s = hazard_tccr05_mdbusy_loaduse_seq::type_id::create("tcr05");
            s.num_tx = 100; s.start(m_sequencer);
        end
        `uvm_info("HAZARD_REGR","Constrained Random DONE", UVM_LOW)

        `uvm_info("HAZARD_REGR","═══ CORNER CASES ═══", UVM_LOW)
        `RUN_SEQ(hazard_tccc01_allzero_seq,       "tcc01")
        `RUN_SEQ(hazard_tccc02_allctrl_one_seq,   "tcc02")
        `RUN_SEQ(hazard_tccc03_rd_ie_max_seq,     "tcc03")
        `RUN_SEQ(hazard_tccc04_both_rs_match_seq, "tcc04")
        `RUN_SEQ(hazard_tccc05_trap_mdbusy_seq,   "tcc05")
        `RUN_SEQ(hazard_tccc06_buf_stalld_seq,    "tcc06")
        `RUN_SEQ(hazard_tccc07_pcsrc_sweep_seq,   "tcc07")
        `uvm_info("HAZARD_REGR","Corner Cases DONE", UVM_LOW)

        `uvm_info("HAZARD_REGR","═══ ERROR / ILLEGAL ═══", UVM_LOW)
        `RUN_SEQ(hazard_tce01_undef_pcsrc_seq,   "te01")
        `RUN_SEQ(hazard_tce02_x_rd_ie_seq,       "te02")
        `RUN_SEQ(hazard_tce03_regwr0_no_fwd_seq, "te03")
        `uvm_info("HAZARD_REGR","Error/Illegal DONE", UVM_LOW)

        `uvm_info("HAZARD_REGR","═══ BRANCH COVERAGE CLOSURE ═══", UVM_LOW)
        `RUN_SEQ(hazard_bcov01_priority_isolation_seq, "bcov01")
        `RUN_SEQ(hazard_bcov02_preemption_seq,         "bcov02")
        `RUN_SEQ(hazard_bcov03_loaduse_subexpr_seq,    "bcov03")
        `RUN_SEQ(hazard_bcov04_forwarding_subexpr_seq, "bcov04")
	`RUN_SEQ(hazard_bcov05_pcsrc_branch_seq,       "bcov05")
	`RUN_SEQ(hazard_bcov06_shortcircuit_seq,       "bcov06")
	`RUN_SEQ(hazard_bcov07_trap_pcsrc_cross_seq,   "bcov07")
	`uvm_info("HAZARD_REGR","Branch Coverage Closure DONE", UVM_LOW)

        `uvm_info("HAZARD_REGR","═══ STRESS ═══", UVM_LOW)
        begin
            hazard_tcst01_b2b_loaduse_seq s;
            s = hazard_tcst01_b2b_loaduse_seq::type_id::create("tst01");
            s.num_cycles = 200; s.start(m_sequencer);
        end
        begin
            hazard_tcst02_rapid_flush_seq s;
            s = hazard_tcst02_rapid_flush_seq::type_id::create("tst02");
            s.num_cycles = 100; s.start(m_sequencer);
        end
        begin
            hazard_tcst03_fwd_every_cycle_seq s;
            s = hazard_tcst03_fwd_every_cycle_seq::type_id::create("tst03");
            s.num_cycles = 100; s.start(m_sequencer);
        end
        begin
            hazard_tcst04_max_random_seq s;
            s = hazard_tcst04_max_random_seq::type_id::create("tst04");
            s.num_tx = 1000; s.start(m_sequencer);
        end
        `uvm_info("HAZARD_REGR","Stress DONE", UVM_LOW)

        `uvm_info("HAZARD_REGR",
            "═══════════════════════════════════\n  REGRESSION COMPLETE\n═══════════════════════════════════",
            UVM_LOW)
    endtask

    `undef RUN_SEQ

endclass : hazard_regression_seq

`endif // HAZARD_SEQ_SV
