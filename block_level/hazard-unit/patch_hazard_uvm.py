#!/usr/bin/env python3
"""
patch_hazard_uvm.py
====================
Patches the HazardUnit UVM environment to match the RTL diff:
  1. New `md_req` input, OR'd with md_busy for the mult/div stall.
  2. Load-use hazard branch now drives id_ie_stall = stall_d
     (bubble-insertion on the stall_d drop-edge) instead of a flat
     unconditional flush.

Usage:
    python3 patch_hazard_uvm.py [directory]

Defaults to the current directory. Expects the standard file names:
    HazardUnit_if.sv, HazardUnit_seq_item.sv, HazardUnit_driver.sv,
    HazardUnit_monitor.sv, HazardUnit_scoreboard.sv,
    HazardUnit_coverage.sv, HazardUnit_seq.sv, HazardUnit_test.sv,
    HazardUnit_assertion.sv, HazardUnit_tb_top.sv

Each patch is a (old_str -> new_str) replacement. Every old_str is
asserted to occur exactly once in the file before patching (same
convention as the project's existing str_replace patching workflow),
so this script fails loudly instead of silently mismatching if a
file has already been hand-edited or doesn't match what's expected.
"""

import sys
import os

PATCHES = {

# ------------------------------------------------------------------
# HazardUnit_if.sv
# ------------------------------------------------------------------
"HazardUnit_if.sv": [
    (
        "    logic        md_busy;       // Multiply/Divide unit busy\n",
        "    logic        md_busy;       // Multiply/Divide unit busy\n"
        "    logic        md_req;        // NEW: combinational MUL/DIV op starting in IE\n",
    ),
    (
        "        output md_busy;\n",
        "        output md_busy;\n"
        "        output md_req;    // NEW\n",
    ),
    (
        "        input  md_busy;\n",
        "        input  md_busy;\n"
        "        input  md_req;    // NEW\n",
    ),
    (
        "        input  inst_19_15, inst_24_20, rd_ie,\n"
        "               stall_i, stall_d, reg_wr, mem_r, buffer_empty,\n"
        "               use_rs1, use_rs2, md_busy, trap_flush, pc_src,branch_taken,\n",
        "        input  inst_19_15, inst_24_20, rd_ie,\n"
        "               stall_i, stall_d, reg_wr, mem_r, buffer_empty,\n"
        "               use_rs1, use_rs2, md_busy, md_req, trap_flush, pc_src,branch_taken,\n",
    ),
],

# ------------------------------------------------------------------
# HazardUnit_seq_item.sv
# ------------------------------------------------------------------
"HazardUnit_seq_item.sv": [
    (
        "    rand logic        md_busy;      // MUL/DIV busy\n",
        "    rand logic        md_busy;      // MUL/DIV busy\n"
        "    rand logic        md_req;       // NEW: MUL/DIV request (combinational, precedes md_busy)\n",
    ),
    (
        "        `uvm_field_int(md_busy,       UVM_ALL_ON)\n",
        "        `uvm_field_int(md_busy,       UVM_ALL_ON)\n"
        "        `uvm_field_int(md_req,        UVM_ALL_ON)\n",
    ),
    (
        "        no_higher_prio_than_mdbusy  = !flush_cond;\n"
        "        no_higher_prio_than_csr     = !flush_cond && !md_busy && !load_use;\n"
        "        // stall_d (level 5): only flush/md_busy/load_use/csr_raw are higher\n"
        "        no_higher_prio_than_stalld  = !flush_cond && !md_busy && !load_use && !csr_raw;\n",
        "        no_higher_prio_than_mdbusy  = !flush_cond;\n"
        "        no_higher_prio_than_csr     = !flush_cond && !(md_busy || md_req) && !load_use;\n"
        "        // stall_d (level 5): only flush/md_busy/md_req/load_use/csr_raw are higher\n"
        "        no_higher_prio_than_stalld  = !flush_cond && !(md_busy || md_req) && !load_use && !csr_raw;\n",
    ),
    (
        "        no_any_condition = !flush_cond && !md_busy && !load_use && !csr_raw &&\n"
        "                            !stall_d && !stall_i && !buffer_empty;\n",
        "        no_any_condition = !flush_cond && !(md_busy || md_req) && !load_use && !csr_raw &&\n"
        "                            !stall_d && !stall_i && !buffer_empty;\n",
    ),
    (
        "        // A05: md_busy (no flush) -> pc_freeze && if_id_stall\n"
        "        a05_mdbusy_stall =\n"
        "            !(md_busy && no_higher_prio_than_mdbusy) ||\n"
        "            (dut_pc_freeze && dut_if_id_stall);\n"
        "\n"
        "        // A06: md_busy (no flush) -> id_ie_stall must NOT assert\n"
        "        // FIX: was incorrectly checking (dut_id_ie_stall); must check (!dut_id_ie_stall)\n"
        "        a06_mdbusy_id_ie_stall =\n"
        "            !(md_busy && no_higher_prio_than_mdbusy) || (dut_id_ie_stall);\n"
        "\n"
        "        // A07: load-use (no higher prio) -> pc_freeze && if_id_stall && id_ie_flush\n"
        "        a07_loaduse_all_three =\n"
        "            !(load_use && !flush_cond && !md_busy) ||\n"
        "            (dut_pc_freeze && dut_if_id_stall && dut_id_ie_flush);\n",
        "        // A05: md_busy||md_req (no flush) -> pc_freeze && if_id_stall\n"
        "        a05_mdbusy_stall =\n"
        "            !((md_busy || md_req) && no_higher_prio_than_mdbusy) ||\n"
        "            (dut_pc_freeze && dut_if_id_stall);\n"
        "\n"
        "        // A06: md_busy||md_req (no flush) -> id_ie_stall must NOT assert\n"
        "        // FIX: was incorrectly checking (dut_id_ie_stall); must check (!dut_id_ie_stall)\n"
        "        a06_mdbusy_id_ie_stall =\n"
        "            !((md_busy || md_req) && no_higher_prio_than_mdbusy) || (dut_id_ie_stall);\n"
        "\n"
        "        // A07: load-use (no higher prio) -> pc_freeze && if_id_stall && id_ie_flush,\n"
        "        // AND id_ie_stall must track stall_d (bubble-insertion split)\n"
        "        a07_loaduse_all_three =\n"
        "            !(load_use && !flush_cond && !(md_busy || md_req)) ||\n"
        "            (dut_pc_freeze && dut_if_id_stall && dut_id_ie_flush &&\n"
        "             (dut_id_ie_stall == stall_d));\n",
    ),
],

# ------------------------------------------------------------------
# HazardUnit_driver.sv
# ------------------------------------------------------------------
"HazardUnit_driver.sv": [
    (
        "        vif.drv_cb.md_busy     <= 1'b0;\n",
        "        vif.drv_cb.md_busy     <= 1'b0;\n"
        "        vif.drv_cb.md_req      <= 1'b0;   // NEW\n",
    ),
    (
        "        vif.drv_cb.md_busy      <= tx.md_busy;\n",
        "        vif.drv_cb.md_busy      <= tx.md_busy;\n"
        "        vif.drv_cb.md_req       <= tx.md_req;    // NEW\n",
    ),
],

# ------------------------------------------------------------------
# HazardUnit_monitor.sv
# ------------------------------------------------------------------
"HazardUnit_monitor.sv": [
    (
        "        tx.md_busy      = vif.mon_cb.md_busy;\n",
        "        tx.md_busy      = vif.mon_cb.md_busy;\n"
        "        tx.md_req       = vif.mon_cb.md_req;       // NEW\n",
    ),
],

# ------------------------------------------------------------------
# HazardUnit_scoreboard.sv
# ------------------------------------------------------------------
"HazardUnit_scoreboard.sv": [
    (
        "        // Level 2: Mult/Div busy\n"
        "        else if (tx.md_busy) begin\n"
        "            tx.exp_if_id_stall  = 1'b1;\n"
        "            tx.exp_id_ie_stall  = 1'b1;\n"
        "            tx.exp_pc_freeze    = 1'b1;\n"
        "        end\n",
        "        // Level 2: Mult/Div busy or request (md_req catches the load\n"
        "        // cycle before md_busy, which is registered, goes high)\n"
        "        else if (tx.md_busy || tx.md_req) begin\n"
        "            tx.exp_if_id_stall  = 1'b1;\n"
        "            tx.exp_id_ie_stall  = 1'b1;\n"
        "            tx.exp_pc_freeze    = 1'b1;\n"
        "        end\n",
    ),
    (
        "        else if (((tx.use_rs1 && (tx.inst_19_15 == tx.rd_ie)) ||\n"
        "                  (tx.use_rs2 && (tx.inst_24_20 == tx.rd_ie))) &&\n"
        "                 (tx.rd_ie != 5'b00000) &&\n"
        "                 tx.reg_wr && tx.mem_r) begin\n"
        "            tx.exp_if_id_stall  = 1'b1;\n"
        "            tx.exp_pc_freeze    = 1'b1;\n"
        "            tx.exp_id_ie_flush  = 1'b1;\n"
        "        end\n",
        "        else if (((tx.use_rs1 && (tx.inst_19_15 == tx.rd_ie)) ||\n"
        "                  (tx.use_rs2 && (tx.inst_24_20 == tx.rd_ie))) &&\n"
        "                 (tx.rd_ie != 5'b00000) &&\n"
        "                 tx.reg_wr && tx.mem_r) begin\n"
        "            tx.exp_if_id_stall  = 1'b1;\n"
        "            tx.exp_pc_freeze    = 1'b1;\n"
        "            tx.exp_id_ie_flush  = 1'b1;\n"
        "            // NEW: if stall_d has already dropped (load data valid\n"
        "            // this edge), let IE retire (id_ie_stall=0) and flush a\n"
        "            // bubble instead of stalling the waiting consumer.\n"
        "            tx.exp_id_ie_stall  = tx.stall_d;\n"
        "        end\n",
    ),
],

# ------------------------------------------------------------------
# HazardUnit_coverage.sv
# ------------------------------------------------------------------
"HazardUnit_coverage.sv": [
    (
        "        cx_mdbusy_loaduse: cross cp_mdbusy, cp_loaduse;\n"
        "    endgroup\n",
        "        cx_mdbusy_loaduse: cross cp_mdbusy, cp_loaduse;\n"
        "\n"
        "        // NEW: md_req independent of md_busy (the early-request cycle)\n"
        "        cp_mdreq: coverpoint tx.md_req {\n"
        "            bins idle = {1'b0};\n"
        "            bins req  = {1'b1};\n"
        "        }\n"
        "        cx_mdreq_mdbusy: cross cp_mdreq, cp_mdbusy;\n"
        "    endgroup\n",
    ),
    (
        "    // ─────────────────────────────────────────────────────────\n"
        "    // CG10 — fw_1 × fw_2 × flush_active cross\n"
        "    // ─────────────────────────────────────────────────────────\n",
        "    // ─────────────────────────────────────────────────────────\n"
        "    // CG11 (NEW) — load-use hazard x stall_d cross\n"
        "    // Closes the new id_ie_stall=stall_d bubble-insertion split\n"
        "    // ─────────────────────────────────────────────────────────\n"
        "    covergroup cg_loaduse_stalld;\n"
        "        cp_loaduse: coverpoint (tx.mem_r && tx.reg_wr &&\n"
        "                                (tx.rd_ie != 5'b00000) &&\n"
        "                                ((tx.use_rs1 && (tx.inst_19_15 == tx.rd_ie)) ||\n"
        "                                 (tx.use_rs2 && (tx.inst_24_20 == tx.rd_ie)))) {\n"
        "            bins no_hazard = {1'b0};\n"
        "            bins hazard    = {1'b1};\n"
        "        }\n"
        "        cp_stall_d: coverpoint tx.stall_d {\n"
        "            bins no_stall = {1'b0};\n"
        "            bins stall    = {1'b1};\n"
        "        }\n"
        "        cx_loaduse_stalld: cross cp_loaduse, cp_stall_d;\n"
        "    endgroup\n"
        "\n"
        "    // ─────────────────────────────────────────────────────────\n"
        "    // CG10 — fw_1 × fw_2 × flush_active cross\n"
        "    // ─────────────────────────────────────────────────────────\n",
    ),
    (
        "        cg_priority_chain = new();\n"
        "        cg_forwarding     = new();\n"
        "        sample_count      = 0;\n",
        "        cg_priority_chain = new();\n"
        "        cg_forwarding     = new();\n"
        "        cg_loaduse_stalld = new();\n"
        "        sample_count      = 0;\n",
    ),
    (
        "        cg_priority_chain.sample();\n"
        "        cg_forwarding.sample();\n"
        "    endfunction\n",
        "        cg_priority_chain.sample();\n"
        "        cg_forwarding.sample();\n"
        "        cg_loaduse_stalld.sample();\n"
        "    endfunction\n",
    ),
],

# ------------------------------------------------------------------
# HazardUnit_seq.sv
# ------------------------------------------------------------------
"HazardUnit_seq.sv": [
    (
        "// ============================================================\n"
        "// ══ REGRESSION SEQUENCE ══════════════════════════════════════\n",
        "// TC-D16 (NEW): md_req asserted, md_busy NOT yet asserted\n"
        "// Isolates the early-request cycle from the registered-busy cycle.\n"
        "class hazard_tcd16_mdreq_seq extends hazard_base_seq;\n"
        "    `uvm_object_utils(hazard_tcd16_mdreq_seq)\n"
        "    function new(string name = \"hazard_tcd16_mdreq_seq\"); super.new(name); endfunction\n"
        "    task body();\n"
        "        hazard_seq_item tx = hazard_seq_item::type_id::create(\"tx\");\n"
        "        start_item(tx);\n"
        "        if (!tx.randomize() with {\n"
        "            md_req == 1; md_busy == 0;\n"
        "            trap_flush == 0; pc_src == `PC_NEXT_IN;\n"
        "            stall_i == 0; stall_d == 0; buffer_empty == 0;\n"
        "            mem_r == 0; reg_wr == 0;\n"
        "        }) `uvm_fatal(\"TD16\",\"Randomize failed\")\n"
        "        tx.trans_id = tx_id_counter++; tx.trans_type = \"TD16_MDREQ_ONLY\";\n"
        "        finish_item(tx);\n"
        "    endtask\n"
        "endclass\n"
        "\n"
        "// TC-D17 (NEW): load-use hazard WITH stall_d still asserted\n"
        "// -> id_ie_stall must assert (waiting consumer held in ID)\n"
        "class hazard_tcd17_loaduse_stalld_seq extends hazard_base_seq;\n"
        "    `uvm_object_utils(hazard_tcd17_loaduse_stalld_seq)\n"
        "    function new(string name = \"hazard_tcd17_loaduse_stalld_seq\"); super.new(name); endfunction\n"
        "    task body();\n"
        "        hazard_seq_item tx = hazard_seq_item::type_id::create(\"tx\");\n"
        "        start_item(tx);\n"
        "        if (!tx.randomize() with {\n"
        "            mem_r == 1; reg_wr == 1;\n"
        "            rd_ie inside {[5'd1 : 5'd31]};\n"
        "            use_rs1 == 1; inst_19_15 == rd_ie;\n"
        "            use_rs2 == 0;\n"
        "            stall_d == 1;\n"
        "            trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0; md_req == 0;\n"
        "            stall_i == 0; buffer_empty == 0;\n"
        "        }) `uvm_fatal(\"TD17\",\"Randomize failed\")\n"
        "        tx.trans_id = tx_id_counter++; tx.trans_type = \"TD17_LOADUSE_STALLD_HELD\";\n"
        "        finish_item(tx);\n"
        "    endtask\n"
        "endclass\n"
        "\n"
        "// TC-D18 (NEW): load-use hazard with stall_d DROPPED (data valid this\n"
        "// edge) -> id_ie_stall must be 0 (retire into bubble), id_ie_flush=1\n"
        "class hazard_tcd18_loaduse_stalld_drop_seq extends hazard_base_seq;\n"
        "    `uvm_object_utils(hazard_tcd18_loaduse_stalld_drop_seq)\n"
        "    function new(string name = \"hazard_tcd18_loaduse_stalld_drop_seq\"); super.new(name); endfunction\n"
        "    task body();\n"
        "        hazard_seq_item tx = hazard_seq_item::type_id::create(\"tx\");\n"
        "        start_item(tx);\n"
        "        if (!tx.randomize() with {\n"
        "            mem_r == 1; reg_wr == 1;\n"
        "            rd_ie inside {[5'd1 : 5'd31]};\n"
        "            use_rs1 == 1; inst_19_15 == rd_ie;\n"
        "            use_rs2 == 0;\n"
        "            stall_d == 0;\n"
        "            trap_flush == 0; pc_src == `PC_NEXT_IN; md_busy == 0; md_req == 0;\n"
        "            stall_i == 0; buffer_empty == 0;\n"
        "        }) `uvm_fatal(\"TD18\",\"Randomize failed\")\n"
        "        tx.trans_id = tx_id_counter++; tx.trans_type = \"TD18_LOADUSE_STALLD_DROP\";\n"
        "        finish_item(tx);\n"
        "    endtask\n"
        "endclass\n"
        "\n"
        "// ============================================================\n"
        "// ══ REGRESSION SEQUENCE ══════════════════════════════════════\n",
    ),
    (
        "        `RUN_SEQ(hazard_tcd15_no_fwd_load_seq,  \"td15\")\n"
        "        `uvm_info(\"HAZARD_REGR\",\"Directed DONE\", UVM_LOW)\n",
        "        `RUN_SEQ(hazard_tcd15_no_fwd_load_seq,  \"td15\")\n"
        "        `RUN_SEQ(hazard_tcd16_mdreq_seq,             \"td16\")\n"
        "        `RUN_SEQ(hazard_tcd17_loaduse_stalld_seq,    \"td17\")\n"
        "        `RUN_SEQ(hazard_tcd18_loaduse_stalld_drop_seq, \"td18\")\n"
        "        `uvm_info(\"HAZARD_REGR\",\"Directed DONE\", UVM_LOW)\n",
    ),
],

# ------------------------------------------------------------------
# HazardUnit_test.sv
# ------------------------------------------------------------------
"HazardUnit_test.sv": [
    (
        "        hazard_tcd15_no_fwd_load_seq::type_id::create(\"td15\").start(env.agt.sqr);\n"
        "        `uvm_info(\"DIR_TEST\",\"Directed DONE\", UVM_LOW)\n",
        "        hazard_tcd15_no_fwd_load_seq::type_id::create(\"td15\").start(env.agt.sqr);\n"
        "        hazard_tcd16_mdreq_seq::type_id::create(\"td16\").start(env.agt.sqr);\n"
        "        hazard_tcd17_loaduse_stalld_seq::type_id::create(\"td17\").start(env.agt.sqr);\n"
        "        hazard_tcd18_loaduse_stalld_drop_seq::type_id::create(\"td18\").start(env.agt.sqr);\n"
        "        `uvm_info(\"DIR_TEST\",\"Directed DONE\", UVM_LOW)\n",
    ),
],

# ------------------------------------------------------------------
# HazardUnit_assertion.sv
# ------------------------------------------------------------------
"HazardUnit_assertion.sv": [
    (
        "    input logic        md_busy,\n",
        "    input logic        md_busy,\n"
        "    input logic        md_req,      // NEW\n",
    ),
    (
        "    wire no_flush    = !flush_cond;\n"
        "    wire no_f_md     = !flush_cond && !md_busy;\n"
        "    wire no_f_md_lu  = !flush_cond && !md_busy && !load_use;\n",
        "    wire no_flush    = !flush_cond;\n"
        "    // NEW: md_req joins md_busy at level 2 (md_req catches the load\n"
        "    // cycle before md_busy, which is registered, goes high)\n"
        "    wire no_f_md     = !flush_cond && !(md_busy || md_req);\n"
        "    wire no_f_md_lu  = !flush_cond && !(md_busy || md_req) && !load_use;\n",
    ),
    (
        "    property p_a05_mdbusy_stall;\n"
        "        @(posedge clk) (md_busy && no_flush) |-> (pc_freeze && if_id_stall);\n"
        "    endproperty\n",
        "    property p_a05_mdbusy_stall;\n"
        "        @(posedge clk) ((md_busy || md_req) && no_flush) |-> (pc_freeze && if_id_stall);\n"
        "    endproperty\n",
    ),
    (
        "    property p_a06_mdbusy_id_ie_stall;\n"
        "        @(posedge clk)\n"
        "                (md_busy && no_flush) |-> id_ie_stall;\n"
        "    endproperty\n",
        "    property p_a06_mdbusy_id_ie_stall;\n"
        "        @(posedge clk)\n"
        "                ((md_busy || md_req) && no_flush) |-> id_ie_stall;\n"
        "    endproperty\n",
    ),
    (
        "    property p_a07_loaduse_all_three;\n"
        "        @(posedge clk) (load_use && no_f_md) |->\n"
        "            (pc_freeze && if_id_stall && id_ie_flush);\n"
        "    endproperty\n"
        "    A07_LOADUSE_ALL_THREE:\n"
        "        assert property (p_a07_loaduse_all_three)\n"
        "        else uvm_report_error(\"A07\", $sformatf(\n"
        "            \"A07 FAIL: load-use pc_freeze=%0b if_id_stall=%0b id_ie_flush=%0b\",\n"
        "            pc_freeze, if_id_stall, id_ie_flush));\n",
        "    property p_a07_loaduse_all_three;\n"
        "        @(posedge clk) (load_use && no_f_md) |->\n"
        "            (pc_freeze && if_id_stall && id_ie_flush);\n"
        "    endproperty\n"
        "    A07_LOADUSE_ALL_THREE:\n"
        "        assert property (p_a07_loaduse_all_three)\n"
        "        else uvm_report_error(\"A07\", $sformatf(\n"
        "            \"A07 FAIL: load-use pc_freeze=%0b if_id_stall=%0b id_ie_flush=%0b\",\n"
        "            pc_freeze, if_id_stall, id_ie_flush));\n"
        "\n"
        "    // ────────────────────────────────────────────────────────────────\n"
        "    // A07b (NEW): load-use id_ie_stall must track stall_d exactly —\n"
        "    // the bubble-insertion split. When stall_d is still asserted, hold\n"
        "    // id_ie_stall high (waiting consumer parked in ID); when stall_d\n"
        "    // has dropped this edge, id_ie_stall must be LOW so the load can\n"
        "    // retire into a bubble instead.\n"
        "    // ────────────────────────────────────────────────────────────────\n"
        "    property p_a07b_loaduse_id_ie_stall_tracks_stalld;\n"
        "        @(posedge clk) (load_use && no_f_md) |-> (id_ie_stall == stall_d);\n"
        "    endproperty\n"
        "    A07B_LOADUSE_ID_IE_STALL_TRACKS_STALLD:\n"
        "        assert property (p_a07b_loaduse_id_ie_stall_tracks_stalld)\n"
        "        else uvm_report_error(\"A07B\", $sformatf(\n"
        "            \"A07B FAIL: load-use id_ie_stall=%0b expected stall_d=%0b\",\n"
        "            id_ie_stall, stall_d));\n",
    ),
    (
        "    C17_STALLD_PREEMPTS_STALLI: cover property (@(posedge clk)\n"
        "        stall_d && stall_i && no_f_md_lu_csr && id_ie_stall);\n",
        "    C17_STALLD_PREEMPTS_STALLI: cover property (@(posedge clk)\n"
        "        stall_d && stall_i && no_f_md_lu_csr && id_ie_stall);\n"
        "    // NEW: md_req fires ahead of md_busy (the early-request cycle)\n"
        "    C18_MDREQ_BEFORE_MDBUSY: cover property (@(posedge clk)\n"
        "        md_req && !md_busy && no_flush);\n"
        "    // NEW: load-use hazard co-occurring with stall_d (held branch)\n"
        "    C19_LOADUSE_WITH_STALLD: cover property (@(posedge clk)\n"
        "        load_use && no_f_md && stall_d);\n"
        "    // NEW: load-use hazard with stall_d dropped (bubble-retire branch)\n"
        "    C20_LOADUSE_STALLD_DROP: cover property (@(posedge clk)\n"
        "        load_use && no_f_md && !stall_d);\n",
    ),
],

# ------------------------------------------------------------------
# HazardUnit_tb_top.sv
# ------------------------------------------------------------------
"HazardUnit_tb_top.sv": [
    (
        "        .md_busy      (hazard_vif.md_busy),\n"
        "        .trap_flush   (hazard_vif.trap_flush),\n"
        "        .pc_src       (hazard_vif.pc_src),\n"
        "        .branch_taken (hazard_vif.branch_taken),\n"
        "        .csr_enable   (hazard_vif.csr_enable),     // NEW\n"
        "        .csr_imm_sel  (hazard_vif.csr_imm_sel),    // NEW\n"
        "        // Outputs\n",
        "        .md_busy      (hazard_vif.md_busy),\n"
        "        .md_req       (hazard_vif.md_req),        // NEW\n"
        "        .trap_flush   (hazard_vif.trap_flush),\n"
        "        .pc_src       (hazard_vif.pc_src),\n"
        "        .branch_taken (hazard_vif.branch_taken),\n"
        "        .csr_enable   (hazard_vif.csr_enable),     // NEW\n"
        "        .csr_imm_sel  (hazard_vif.csr_imm_sel),    // NEW\n"
        "        // Outputs\n",
    ),
    (
        "        .md_busy      (md_busy),\n"
        "        .trap_flush   (trap_flush),\n"
        "        .pc_src       (pc_src),\n"
        "        .branch_taken (branch_taken),\n"
        "        .csr_enable   (csr_enable),     // NEW — already an internal DUT port, just wasn't wired at tb_top\n",
        "        .md_busy      (md_busy),\n"
        "        .md_req       (md_req),         // NEW\n"
        "        .trap_flush   (trap_flush),\n"
        "        .pc_src       (pc_src),\n"
        "        .branch_taken (branch_taken),\n"
        "        .csr_enable   (csr_enable),     // NEW — already an internal DUT port, just wasn't wired at tb_top\n",
    ),
],

}


def apply_patches(root_dir):
    total_files = 0
    total_patches = 0
    missing_files = []

    for filename, patches in PATCHES.items():
        path = os.path.join(root_dir, filename)
        if not os.path.isfile(path):
            missing_files.append(filename)
            continue

        with open(path, "r") as f:
            content = f.read()

        applied = 0
        for old_str, new_str in patches:
            count = content.count(old_str)
            if count == 0:
                raise RuntimeError(
                    f"[{filename}] old_str not found (0 matches) — file may "
                    f"already be patched or differs from the expected "
                    f"source. Aborting before any write to this file.\n"
                    f"--- old_str ---\n{old_str}"
                )
            if count > 1:
                raise RuntimeError(
                    f"[{filename}] old_str matched {count} times, expected "
                    f"exactly 1 — widen the context in the patch script. "
                    f"Aborting before any write to this file.\n"
                    f"--- old_str ---\n{old_str}"
                )
            content = content.replace(old_str, new_str, 1)
            applied += 1

        with open(path, "w") as f:
            f.write(content)

        print(f"[OK] {filename}: applied {applied} patch(es)")
        total_files += 1
        total_patches += applied

    print(f"\nDone. {total_patches} patch(es) applied across {total_files} file(s).")
    if missing_files:
        print("\nSkipped (not found in target directory):")
        for f in missing_files:
            print(f"  - {f}")


if __name__ == "__main__":
    target_dir = sys.argv[1] if len(sys.argv) > 1 else "."
    apply_patches(target_dir)
