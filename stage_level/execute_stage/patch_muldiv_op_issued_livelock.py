#!/usr/bin/env python3
"""
Patch MulDivUnit.v:
  op_issued's clear logic only re-evaluates ONCE, on the exact
  completion cycle (md_busy && shortcut_pending), by comparing the
  currently-presented alu_ctrl/rd_1/rd_2 against the just-completed
  op's latched alu_ctrl_reg/rd_1_reg/rd_2_reg. If a genuinely NEW
  instruction happens to be presented on some LATER cycle (not that
  exact completion edge -- e.g. because the calling testbench has no
  HazardUnit at this scope and paces new items relative to md_busy/
  md_req rather than op_issued), there is no other path that ever
  re-checks "is a different instruction present now?". The only other
  clearing path, !(mul_en || div_en), requires a non-muldiv
  instruction to appear -- which never happens under sustained
  back-to-back MUL/DIV stimulus (e.g. TC-STR-03 /
  ex_stress_muldiv_saturation_seq). op_issued gets permanently stuck
  at 1, "mul_en && !op_issued" / "div_en && !op_issued" can never fire
  again, and md_result freezes at whatever the last successfully-
  loaded op produced -- a livelock, confirmed via MD_DBG trace showing
  op_issued=1 md_busy=0 shortcut_pending=0 held for hundreds of
  cycles while alu_ctrl_ie keeps changing and md_result stays frozen
  at 0x0.

  Fixed by adding a continuous re-check: on any idle cycle where
  op_issued is stuck set (md_busy and shortcut_pending both low, so
  no operation is in flight or draining) but the currently-presented
  operands no longer match what's latched in alu_ctrl_reg/rd_1_reg/
  rd_2_reg, it's safe to clear op_issued and let the new op load next
  cycle via the existing mul_en/div_en && !op_issued paths.

Usage:
    python3 patch_muldiv_op_issued_livelock.py <path_to_MulDivUnit.v>

Fails loudly (no changes written) if the target text isn't found exactly
once, so it's safe to re-run / won't silently no-op or double-patch.
"""

import sys
import shutil


OLD_BLOCK = """        else if ((mul_en || div_en) && !op_issued)
            op_issued <= 1'b1;
        else if (!(mul_en || div_en))
            op_issued <= 1'b0;
        // else: mul_en/div_en still true, op_issued already 1, and not
        // completing this cycle -> hold (same instruction still
        // in flight in EX)
    end"""

NEW_BLOCK = """        else if ((mul_en || div_en) && !op_issued)
            op_issued <= 1'b1;
        else if (!(mul_en || div_en))
            op_issued <= 1'b0;
        // FIX (livelock): the completion-cycle branch above
        // (md_busy && shortcut_pending) only ever gets ONE chance to
        // compare the currently-presented operands against
        // alu_ctrl_reg/rd_1_reg/rd_2_reg and decide whether a new
        // instruction has arrived. If op_issued is still set on some
        // LATER idle cycle (no op in flight/draining: !md_busy &&
        // !shortcut_pending) and the operands no longer match what's
        // latched, a genuinely new instruction is present and was
        // simply never caught by that single completion-cycle check
        // -- without this, op_issued stays stuck at 1 forever under
        // sustained back-to-back MUL/DIV stimulus (no non-muldiv
        // instruction ever appears to clear it via the branch above),
        // permanently blocking "mul_en/div_en && !op_issued" and
        // freezing md_result at its last value.
        else if (op_issued && !md_busy && !shortcut_pending &&
                 ((alu_ctrl != alu_ctrl_reg) ||
                  (rd_1     != rd_1_reg)     ||
                  (rd_2     != rd_2_reg)))
            op_issued <= 1'b0;
        // else: mul_en/div_en still true, op_issued already 1, and not
        // completing this cycle -> hold (same instruction still
        // in flight in EX)
    end"""


def main():
    if len(sys.argv) != 2:
        print(f"Usage: {sys.argv[0]} <path_to_MulDivUnit.v>")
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

    backup_path = target_path + ".livelock.bak"
    shutil.copy2(target_path, backup_path)
    print(f"Backup written to: {backup_path}")

    patched = content.replace(OLD_BLOCK, NEW_BLOCK)

    with open(target_path, "w") as f:
        f.write(patched)

    print(f"Patched: {target_path}")
    print("Change: op_issued now also clears on any idle cycle "
          "(!md_busy && !shortcut_pending) where the presented operands "
          "no longer match the latched ones -- closing the livelock window "
          "where it could otherwise stay stuck at 1 forever under "
          "back-to-back MUL/DIV stimulus.")


if __name__ == "__main__":
    main()
