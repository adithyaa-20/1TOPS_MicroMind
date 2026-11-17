#!/usr/bin/env python3
"""
Adds md_req visibility end-to-end through the ExecuteStage scoreboard
pipeline. md_req is already sampled into ExecuteStage_if.sv's mon_cb
clocking block, but was never copied into ex_out_txn by the monitor --
so ex_scoreboard::write() and ex_ref_model::predict() could only ever
see md_busy (a REGISTERED signal that lags one cycle behind the real
load-cycle window), never md_req (the combinational "load cycle right
now" signal). This patches three files:

  1. ExecuteStage_seq_item.sv -- add `bit md_req;` to ex_out_txn
  2. ExecuteStage_monitor.sv  -- capture vif.mon_cb.md_req into t.md_req
  3. ExecuteStage_scoreboard.sv -- gate alu_result_fw_reg_model's update
     on !in_txn.md_req (alongside the existing !in_txn.stall_d &&
     !in_txn.md_busy), and widen check_valid's exclusion window the
     same way, mirroring HazardUnit.v's own `md_busy || md_req` pairing.

Usage:
    python3 patch_md_req_scoreboard_visibility.py <dir_containing_the_3_files>

Each file is patched independently; if a given file's target text isn't
found exactly once in that file, that file is skipped with a clear
message and the others are still attempted. A .bak backup is written
for every file actually modified.
"""

import sys
import shutil
import os


def patch_file(path, description, old_new_pairs):
    """old_new_pairs: list of (old_str, new_str) applied in order."""
    if not os.path.isfile(path):
        print(f"SKIP [{description}]: file not found: {path}")
        return False

    with open(path, "r") as f:
        content = f.read()

    original = content
    for old, new in old_new_pairs:
        count = content.count(old)
        if count == 0:
            print(f"ERROR [{description}]: target block not found in {path}. "
                  "File may already be patched or has diverged. Skipping this file.")
            return False
        if count > 1:
            print(f"ERROR [{description}]: target block found {count} times in {path} "
                  "(expected exactly 1). Refusing to patch ambiguously. Skipping this file.")
            return False
        content = content.replace(old, new)

    if content == original:
        print(f"SKIP [{description}]: no change produced for {path}")
        return False

    backup_path = path + ".bak"
    shutil.copy2(path, backup_path)
    print(f"Backup written to: {backup_path}")

    with open(path, "w") as f:
        f.write(content)

    print(f"Patched [{description}]: {path}")
    return True


def main():
    if len(sys.argv) != 2:
        print(f"Usage: {sys.argv[0]} <dir_containing_the_3_files>")
        sys.exit(1)

    d = sys.argv[1]
    seq_item_path   = os.path.join(d, "ExecuteStage_seq_item.sv")
    monitor_path    = os.path.join(d, "ExecuteStage_monitor.sv")
    scoreboard_path = os.path.join(d, "ExecuteStage_scoreboard.sv")

    results = []

    # ---- 1. ExecuteStage_seq_item.sv: add md_req field to ex_out_txn ----
    results.append(patch_file(
        seq_item_path,
        "ex_out_txn.md_req field",
        [(
            """    bit                        md_busy;
    bit                        branch_taken_o;   // NEW: ExecuteStage's new output""",
            """    bit                        md_busy;
    bit                        md_req;            // NEW: ExecuteStage's md_req output
                                                    // (combinational load-cycle indicator,
                                                    // was sampled into mon_cb but never
                                                    // copied into this transaction object)
    bit                        branch_taken_o;   // NEW: ExecuteStage's new output"""
        )]
    ))

    # ---- 2. ExecuteStage_monitor.sv: capture md_req into t.md_req ----
    results.append(patch_file(
        monitor_path,
        "ex_monitor md_req capture",
        [(
            """                t.md_busy               = vif.mon_cb.md_busy;
                t.branch_taken_o        = vif.mon_cb.branch_taken_o;   // NEW""",
            """                t.md_busy               = vif.mon_cb.md_busy;
                t.md_req                = vif.mon_cb.md_req;           // NEW
                t.branch_taken_o        = vif.mon_cb.branch_taken_o;   // NEW"""
        )]
    ))

    # ---- 3. ExecuteStage_scoreboard.sv: use md_req in predict() + check_valid ----
    results.append(patch_file(
        scoreboard_path,
        "ex_ref_model.predict() forwarding gate + check_valid",
        [
            (
                """        if (!in_txn.stall_d && !in_txn.md_busy)
            alu_result_fw_reg_model = p.result;
        return p;""",
                """        // FIX: also exclude the load cycle (md_req=1, md_busy still 0 --
        // md_busy is registered and hasn't caught up yet). Without this,
        // this register could latch p.result on the exact cycle a new
        // MUL/DIV op is loading, before that op's real md_result is
        // valid -- mirroring the same md_req/md_busy pairing
        // HazardUnit.v's stall logic already uses for this reason.
        if (!in_txn.stall_d && !in_txn.md_busy && !in_txn.md_req)
            alu_result_fw_reg_model = p.result;
        return p;"""
            ),
            (
                """        check_valid = !t.stall_d && !((t.mem_r_ie || t.mem_wr_ie) && !axi_have_resp)
                      && !t.md_busy && !p.md_busy
                      && !(t.result_src_ie == `RESULT_MEM && !t.mem_r_ie);""",
                """        check_valid = !t.stall_d && !((t.mem_r_ie || t.mem_wr_ie) && !axi_have_resp)
                      && !t.md_busy && !p.md_busy && !t.md_req
                      && !(t.result_src_ie == `RESULT_MEM && !t.mem_r_ie);"""
            ),
        ]
    ))

    if not any(results):
        print("\nNo files were changed.")
        sys.exit(1)

    print(f"\n{sum(results)}/3 files patched successfully.")


if __name__ == "__main__":
    main()
