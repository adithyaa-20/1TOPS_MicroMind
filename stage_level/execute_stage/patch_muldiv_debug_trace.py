#!/usr/bin/env python3
"""
Adds a TEMPORARY debug $display trace to MulDivUnit.v, printing
op_issued/md_busy/shortcut_pending/mul_active/div_active/alu_ctrl/
rd_1/rd_2/md_result every clock cycle while rst_n is high. This is for
one-shot triage of ex_test_str_muldiv_saturation -- specifically to see
whether md_result ever actually changes after the first op, or freezes
(pointing at an op_issued livelock), directly in the compiled log
instead of requiring a waveform viewer.

Insert point: immediately after the module's port list / parameter
declarations, before the internal signal declarations begin -- i.e.
right after the line:
    output wire                    md_req        // combinational "op wants to start"
);

Usage:
    python3 patch_muldiv_debug_trace.py <path_to_MulDivUnit.v> [--remove]

Default (no flag): inserts the debug block. Fails loudly if the debug
block is already present (won't double-insert) or if the anchor text
isn't found exactly once.

--remove: strips the debug block back out once triage is done, so this
same script also serves as the cleanup step -- no need to hand-restore
from a .bak or track a second script.
"""

import sys
import shutil


ANCHOR = """    output wire                    md_req        // combinational "op wants to start"
);"""

DEBUG_BLOCK = """    output wire                    md_req        // combinational "op wants to start"
);

    // ================================================================
    // TEMP DEBUG -- one-shot triage trace for ex_test_str_muldiv_saturation.
    // Remove once done (see patch_muldiv_debug_trace.py --remove).
    // ================================================================
    always @(posedge clk) begin
        if (rst_n)
            $display("[MD_DBG] t=%0t op_issued=%0b md_busy=%0b shortcut_pending=%0b mul_active=%0b div_active=%0b alu_ctrl_ie=0x%0h rd_1=0x%0h rd_2=0x%0h md_result=0x%0h",
                      $time, op_issued, md_busy, shortcut_pending, mul_active, div_active, alu_ctrl, rd_1, rd_2, md_result);
    end
    // ================================================================
    // END TEMP DEBUG
    // ================================================================"""


def insert(target_path):
    with open(target_path, "r") as f:
        content = f.read()

    if "TEMP DEBUG -- one-shot triage trace" in content:
        print("ERROR: debug block already present in this file. "
              "Run with --remove first if you want to re-insert. No changes made.")
        sys.exit(1)

    count = content.count(ANCHOR)
    if count == 0:
        print("ERROR: anchor (module port list closing) not found. "
              "File may have diverged from the expected text. No changes made.")
        sys.exit(1)
    if count > 1:
        print(f"ERROR: anchor found {count} times (expected exactly 1). "
              "Refusing to patch ambiguously. No changes made.")
        sys.exit(1)

    backup_path = target_path + ".predebug.bak"
    shutil.copy2(target_path, backup_path)
    print(f"Backup written to: {backup_path}")

    patched = content.replace(ANCHOR, DEBUG_BLOCK)

    with open(target_path, "w") as f:
        f.write(patched)

    print(f"Inserted debug trace into: {target_path}")
    print("Recompile and rerun, then: grep \"MD_DBG\" logs/ex_test_str_muldiv_saturation.log | head -40")


def remove(target_path):
    with open(target_path, "r") as f:
        content = f.read()

    if "TEMP DEBUG -- one-shot triage trace" not in content:
        print("ERROR: no debug block found in this file. Nothing to remove.")
        sys.exit(1)

    count = content.count(DEBUG_BLOCK)
    if count == 0:
        print("ERROR: debug block present but text doesn't match exactly "
              "(may have been hand-edited). Refusing to auto-remove -- "
              "restore from the .predebug.bak backup instead.")
        sys.exit(1)
    if count > 1:
        print(f"ERROR: debug block found {count} times (expected exactly 1). "
              "Refusing to remove ambiguously.")
        sys.exit(1)

    backup_path = target_path + ".withdebug.bak"
    shutil.copy2(target_path, backup_path)
    print(f"Backup (with debug still in) written to: {backup_path}")

    cleaned = content.replace(DEBUG_BLOCK, ANCHOR)

    with open(target_path, "w") as f:
        f.write(cleaned)

    print(f"Removed debug trace from: {target_path}")


def main():
    if len(sys.argv) not in (2, 3):
        print(f"Usage: {sys.argv[0]} <path_to_MulDivUnit.v> [--remove]")
        sys.exit(1)

    target_path = sys.argv[1]
    remove_mode = len(sys.argv) == 3 and sys.argv[2] == "--remove"

    if remove_mode:
        remove(target_path)
    else:
        insert(target_path)


if __name__ == "__main__":
    main()
