#!/usr/bin/env python3
"""
Patch ExecuteStage_scoreboard.sv:
  ex_ref_model::predict()'s MulDiv block was feeding md_shortcut() and
  md_pending_a/md_pending_b the RAW in_txn.rd_1_ie/in_txn.rd_2_ie instead
  of the already-computed FORWARDED operands data_1/data_2_fw2. The RTL
  (ExecuteStage.sv) wires MulDivUnit's rd_1/rd_2 to data_1/data_2_fw2
  (forwarded), so the model must match.

Usage:
    python3 patch_ex_scoreboard_muldiv_fw.py <path_to_ExecuteStage_scoreboard.sv>

Fails loudly (no changes written) if the target text isn't found exactly
once, so it's safe to re-run / won't silently no-op or double-patch.
"""

import sys
import shutil
import re


OLD_BLOCK = """        if (is_muldiv_ctrl(in_txn.alu_ctrl_ie) && !md_busy_snapshot) begin
            bit [31:0] shortcut_result;
            if (md_shortcut(in_txn.alu_ctrl_ie, in_txn.rd_1_ie, in_txn.rd_2_ie, shortcut_result)) begin
                md_result_model     = shortcut_result;
                md_busy_model       = 1'b1;
                md_shortcut_pending = 1'b1;
            end else begin
                md_pending_ctrl     = in_txn.alu_ctrl_ie;
                md_pending_a        = in_txn.rd_1_ie;
                md_pending_b        = in_txn.rd_2_ie;
                md_cycles_remaining = 32;
                md_busy_model       = 1'b1;
                md_shortcut_pending = 1'b0;
            end
        end else if (md_busy_snapshot) begin"""

NEW_BLOCK = """        if (is_muldiv_ctrl(in_txn.alu_ctrl_ie) && !md_busy_snapshot) begin
            bit [31:0] shortcut_result;
            // FIX: use the forwarded operands (data_1/data_2_fw2), not
            // the raw in_txn.rd_1_ie/rd_2_ie. ExecuteStage.sv wires
            // MulDivUnit's rd_1/rd_2 to the forwarded signals -- the
            // model must mirror that or it silently diverges on every
            // muldiv instruction with fw_1/fw_2 asserted.
            if (md_shortcut(in_txn.alu_ctrl_ie, data_1, data_2_fw2, shortcut_result)) begin
                md_result_model     = shortcut_result;
                md_busy_model       = 1'b1;
                md_shortcut_pending = 1'b1;
            end else begin
                md_pending_ctrl     = in_txn.alu_ctrl_ie;
                md_pending_a        = data_1;
                md_pending_b        = data_2_fw2;
                md_cycles_remaining = 32;
                md_busy_model       = 1'b1;
                md_shortcut_pending = 1'b0;
            end
        end else if (md_busy_snapshot) begin"""


def main():
    if len(sys.argv) != 2:
        print(f"Usage: {sys.argv[0]} <path_to_ExecuteStage_scoreboard.sv>")
        sys.exit(1)

    target_path = sys.argv[1]

    with open(target_path, "r") as f:
        content = f.read()

    count = content.count(OLD_BLOCK)

    if count == 0:
        print("ERROR: target block not found. File may already be patched, "
              "or has diverged from the expected text. No changes made.")
        print("Searching for a looser match to help debug...")
        loose = re.search(r"if \(is_muldiv_ctrl.*?end else if \(md_busy_snapshot\) begin",
                           content, re.DOTALL)
        if loose:
            print("----- Current block in file -----")
            print(loose.group(0))
            print("----------------------------------")
        sys.exit(1)

    if count > 1:
        print(f"ERROR: target block found {count} times (expected exactly 1). "
              "Refusing to patch ambiguously. No changes made.")
        sys.exit(1)

    backup_path = target_path + ".bak"
    shutil.copy2(target_path, backup_path)
    print(f"Backup written to: {backup_path}")

    patched = content.replace(OLD_BLOCK, NEW_BLOCK)

    with open(target_path, "w") as f:
        f.write(patched)

    print(f"Patched: {target_path}")
    print("Change: md_shortcut()/md_pending_a/md_pending_b now use "
          "data_1/data_2_fw2 (forwarded) instead of in_txn.rd_1_ie/rd_2_ie (raw).")


if __name__ == "__main__":
    main()
