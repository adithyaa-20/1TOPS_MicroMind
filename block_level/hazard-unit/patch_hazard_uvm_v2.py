#!/usr/bin/env python3
"""
patch_hazard_uvm_v2.py
========================
Fixes a bug introduced by patch_hazard_uvm.py (v1): id_ie_flush in the
load-use hazard branch was modeled/asserted as UNCONDITIONAL, but per
the RTL it is only driven in the stall_d==0 (bubble-retire) sub-branch:

    if (stall_d) begin
        if_id_stall=1; pc_freeze=1; id_ie_stall=1;
        // id_ie_flush stays at its default 0 here
    end else begin
        if_id_stall=1; pc_freeze=1;
        id_ie_stall=0; id_ie_flush=1;
    end

v1 set exp_id_ie_flush=1 (scoreboard) and required id_ie_flush (SVA A07)
regardless of stall_d, causing false mismatches/failures on every
load-use-hazard-while-stall_d==1 cycle. This corrects the scoreboard
golden model, the seq_item's A07 self-check, and the A07/A07B SVA
properties so id_ie_stall and id_ie_flush are properly complementary,
tied to stall_d.

Run this AFTER patch_hazard_uvm.py (v1) has already been applied.

Usage:
    python3 patch_hazard_uvm_v2.py [directory]
"""

import sys
import os

PATCHES = {

# ------------------------------------------------------------------
# HazardUnit_scoreboard.sv — split exp_id_ie_flush on stall_d too
# ------------------------------------------------------------------
"HazardUnit_scoreboard.sv": [
    (
        "            tx.exp_if_id_stall  = 1'b1;\n"
        "            tx.exp_pc_freeze    = 1'b1;\n"
        "            tx.exp_id_ie_flush  = 1'b1;\n"
        "            // NEW: if stall_d has already dropped (load data valid\n"
        "            // this edge), let IE retire (id_ie_stall=0) and flush a\n"
        "            // bubble instead of stalling the waiting consumer.\n"
        "            tx.exp_id_ie_stall  = tx.stall_d;\n"
        "        end\n",
        "            tx.exp_if_id_stall  = 1'b1;\n"
        "            tx.exp_pc_freeze    = 1'b1;\n"
        "            if (tx.stall_d) begin\n"
        "                // AXI read still in flight -- hold everything, as before.\n"
        "                // id_ie_flush stays at its default 0 in this sub-branch.\n"
        "                tx.exp_id_ie_stall  = 1'b1;\n"
        "            end else begin\n"
        "                // load_data just became valid this edge -- let IE retire\n"
        "                // (reg_wr_commit fires) into a bubble, not the consumer.\n"
        "                tx.exp_id_ie_stall  = 1'b0;\n"
        "                tx.exp_id_ie_flush  = 1'b1;\n"
        "            end\n"
        "        end\n",
    ),
],

# ------------------------------------------------------------------
# HazardUnit_seq_item.sv — A07 must check id_ie_flush/id_ie_stall as
# complementary, both tied to stall_d, not require id_ie_flush always
# ------------------------------------------------------------------
"HazardUnit_seq_item.sv": [
    (
        "        // A07: load-use (no higher prio) -> pc_freeze && if_id_stall && id_ie_flush,\n"
        "        // AND id_ie_stall must track stall_d (bubble-insertion split)\n"
        "        a07_loaduse_all_three =\n"
        "            !(load_use && !flush_cond && !(md_busy || md_req)) ||\n"
        "            (dut_pc_freeze && dut_if_id_stall && dut_id_ie_flush &&\n"
        "             (dut_id_ie_stall == stall_d));\n",
        "        // A07: load-use (no higher prio) -> pc_freeze && if_id_stall assert\n"
        "        // unconditionally; id_ie_stall and id_ie_flush are complementary,\n"
        "        // both tied to stall_d (bubble-insertion split) -- id_ie_flush is\n"
        "        // NOT unconditional, it only fires when stall_d has dropped.\n"
        "        a07_loaduse_all_three =\n"
        "            !(load_use && !flush_cond && !(md_busy || md_req)) ||\n"
        "            (dut_pc_freeze && dut_if_id_stall &&\n"
        "             (dut_id_ie_stall == stall_d) &&\n"
        "             (dut_id_ie_flush == !stall_d));\n",
    ),
],

# ------------------------------------------------------------------
# HazardUnit_assertion.sv — A07 must NOT require id_ie_flush
# unconditionally; A07B must check both id_ie_stall AND id_ie_flush
# ------------------------------------------------------------------
"HazardUnit_assertion.sv": [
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
        "        // NOTE: id_ie_flush is intentionally NOT required here -- it is\n"
        "        // only asserted in the stall_d==0 sub-branch. See A07B below.\n"
        "        @(posedge clk) (load_use && no_f_md) |->\n"
        "            (pc_freeze && if_id_stall);\n"
        "    endproperty\n"
        "    A07_LOADUSE_ALL_THREE:\n"
        "        assert property (p_a07_loaduse_all_three)\n"
        "        else uvm_report_error(\"A07\", $sformatf(\n"
        "            \"A07 FAIL: load-use pc_freeze=%0b if_id_stall=%0b\",\n"
        "            pc_freeze, if_id_stall));\n",
    ),
    (
        "    property p_a07b_loaduse_id_ie_stall_tracks_stalld;\n"
        "        @(posedge clk) (load_use && no_f_md) |-> (id_ie_stall == stall_d);\n"
        "    endproperty\n"
        "    A07B_LOADUSE_ID_IE_STALL_TRACKS_STALLD:\n"
        "        assert property (p_a07b_loaduse_id_ie_stall_tracks_stalld)\n"
        "        else uvm_report_error(\"A07B\", $sformatf(\n"
        "            \"A07B FAIL: load-use id_ie_stall=%0b expected stall_d=%0b\",\n"
        "            id_ie_stall, stall_d));\n",
        "    property p_a07b_loaduse_id_ie_stall_tracks_stalld;\n"
        "        // id_ie_stall and id_ie_flush are complementary in the load-use\n"
        "        // branch: held (stall_d=1) -> id_ie_stall=1, id_ie_flush=0;\n"
        "        // retired into bubble (stall_d=0) -> id_ie_stall=0, id_ie_flush=1.\n"
        "        @(posedge clk) (load_use && no_f_md) |->\n"
        "            ((id_ie_stall == stall_d) && (id_ie_flush == !stall_d));\n"
        "    endproperty\n"
        "    A07B_LOADUSE_ID_IE_STALL_TRACKS_STALLD:\n"
        "        assert property (p_a07b_loaduse_id_ie_stall_tracks_stalld)\n"
        "        else uvm_report_error(\"A07B\", $sformatf(\n"
        "            \"A07B FAIL: load-use id_ie_stall=%0b id_ie_flush=%0b expected stall_d=%0b\",\n"
        "            id_ie_stall, id_ie_flush, stall_d));\n",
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
                    f"[{filename}] old_str not found (0 matches) — this file "
                    f"may not have patch_hazard_uvm.py (v1) applied yet, or "
                    f"was hand-edited since. Aborting before any write.\n"
                    f"--- old_str ---\n{old_str}"
                )
            if count > 1:
                raise RuntimeError(
                    f"[{filename}] old_str matched {count} times, expected "
                    f"exactly 1. Aborting before any write.\n"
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
