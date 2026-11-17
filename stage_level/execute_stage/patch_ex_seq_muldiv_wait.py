#!/usr/bin/env python3
"""
Patch ExecuteStage_seq.sv:
  ex_stress_muldiv_saturation_seq (TC-STR-03, drives
  ex_test_str_muldiv_saturation) paced back-to-back muldiv items with
  `wait (vif.mon_cb.md_busy === 1'b0);` alone. md_busy is a REGISTERED
  MulDivUnit output that only asserts the cycle AFTER an op loads, so
  this wait can be satisfied on the very load cycle of the op just
  issued -- before md_busy ever reflects it -- letting the sequence
  drive the next item into EX during the previous op's load-cycle
  window (md_req=1, md_busy=0). No HazardUnit exists at this stage-level
  scope to catch that window in hardware, so the sequence must enforce
  it itself, mirroring HazardUnit.v's own `md_busy || md_req` stall
  condition.

Usage:
    python3 patch_ex_seq_muldiv_wait.py <path_to_ExecuteStage_seq.sv>

Fails loudly (no changes written) if the target text isn't found exactly
once, so it's safe to re-run / won't silently no-op or double-patch.
"""

import sys
import shutil


OLD_BLOCK = """            finish_item(item);
            if (vif != null)
                wait (vif.mon_cb.md_busy === 1'b0);
            else
                idle_cycles(8); // fallback fixed drain if vif not hooked up
        end
    endtask
endclass : ex_stress_muldiv_saturation_seq"""

NEW_BLOCK = """            finish_item(item);
            if (vif != null)
                // FIX: md_busy alone races the load cycle -- md_busy is a
                // REGISTERED MulDivUnit output that only asserts the cycle
                // AFTER an op loads, so waiting on md_busy===0 alone can be
                // satisfied immediately on the very load cycle of the op
                // just issued (before md_busy has caught up to reflect it),
                // letting the next item drive into EX during that op's
                // load-cycle window (md_req=1, md_busy=0). No HazardUnit
                // exists at this stage-level scope to catch that window in
                // hardware (see HazardUnit.v's own `md_busy || md_req`
                // stall condition, added for exactly this reason), so the
                // sequence must enforce it itself here.
                wait (vif.mon_cb.md_busy === 1'b0 && vif.mon_cb.md_req === 1'b0);
            else
                idle_cycles(8); // fallback fixed drain if vif not hooked up
        end
    endtask
endclass : ex_stress_muldiv_saturation_seq"""


def main():
    if len(sys.argv) != 2:
        print(f"Usage: {sys.argv[0]} <path_to_ExecuteStage_seq.sv>")
        sys.exit(1)

    target_path = sys.argv[1]

    with open(target_path, "r") as f:
        content = f.read()

    count = content.count(OLD_BLOCK)

    if count == 0:
        print("ERROR: target block not found. File may already be patched, "
              "or has diverged from the expected text. No changes made.")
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
    print("Change: ex_stress_muldiv_saturation_seq now waits for "
          "md_busy===0 && md_req===0 before issuing the next muldiv item, "
          "closing the load-cycle race window.")


if __name__ == "__main__":
    main()
