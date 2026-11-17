#!/usr/bin/env python3
"""
reapply_pcnext_fix.py

For use AFTER revert_ifid_changes.py (or on a TB that never had the
instr_tag patches). Re-applies just the pc_next-source fix, because
this RTL revision still computes:

    pc_next <= pc_next_in;      // dead — immediately overwritten below
    pc_next <= pc_out_in + 4;   // last NBA write wins, this is the real value

pc_next_in is an unused input in this RTL. The plain-reverted TB
still expects pc_next == pc_next_in (from A-05 and the scoreboard's
NORMAL golden model) — that's now wrong and needs this patch on top.

Run from the directory containing the .sv files:
    python3 reapply_pcnext_fix.py /path/to/tb/dir

Same exact-match safety as the other scripts: skips (doesn't guess)
if the anchor isn't found exactly once.
"""

import sys
import pathlib

PATCHES = []

# ============================================================
# IfIdRegister_assertions.sv — A-05
# ============================================================
PATCHES.append((
    "IfIdRegister_assertions.sv",
    """    // ─── A-05 : Normal capture — pc_next latency (buffer HAS data) ─────
    property p_a05_pcnext_normal;
        @(posedge clk) disable iff (!rst_n)
        (!if_id_flush_mux && !if_id_stall && !buffer_empty_in)
        |=> (pc_next == $past(pc_next_in));
    endproperty
    A_05: assert property (p_a05_pcnext_normal)
        else `uvm_error("ASSERT","A-05: pc_next mismatch (normal capture)")
    COV_A05: cover property (p_a05_pcnext_normal);""",
    """    // ─── A-05 : Normal capture — pc_next latency (buffer HAS data) ─────
    // RTL note: pc_next <= pc_next_in is dead code in this revision — a
    // second NBA assign to pc_next (pc_out_in+4) in the same branch
    // overwrites it. pc_next_in is effectively unused.
    property p_a05_pcnext_normal;
        @(posedge clk) disable iff (!rst_n)
        (!if_id_flush_mux && !if_id_stall && !buffer_empty_in)
        |=> (pc_next == ($past(pc_out_in) + 32'd4));
    endproperty
    A_05: assert property (p_a05_pcnext_normal)
        else `uvm_error("ASSERT","A-05: pc_next != pc_out_in+4 (normal capture)")
    COV_A05: cover property (p_a05_pcnext_normal);""",
    "assertions: A-05 — pc_next from pc_out_in+4, not pc_next_in",
))

# ============================================================
# IfIdRegister_scoreboard.sv — NORMAL golden model
# ============================================================
PATCHES.append((
    "IfIdRegister_scoreboard.sv",
    """                    exp_pc_out  = prev_buffer_empty_in ? sh_pc_out  : prev_pc_out_in;
                    exp_pc_next = prev_buffer_empty_in ? sh_pc_next : prev_pc_next_in;""",
    """                    exp_pc_out  = prev_buffer_empty_in ? sh_pc_out  : prev_pc_out_in;
                    // RTL note: pc_next <= pc_next_in is dead code (overwritten
                    // by a second NBA assign to pc_out_in+4 in the same branch).
                    // prev_pc_next_in is still snapshotted elsewhere but unused here.
                    exp_pc_next = prev_buffer_empty_in ? sh_pc_next
                                                        : (prev_pc_out_in + 32'd4);""",
    "scoreboard: NORMAL — exp_pc_next from pc_out_in+4, not pc_next_in",
))


def main():
    root = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else pathlib.Path(".")
    applied, skipped = 0, 0

    for fname, old, new, label in PATCHES:
        fpath = root / fname
        if not fpath.exists():
            print(f"[SKIP] {fname}: file not found in {root}  ({label})")
            skipped += 1
            continue

        text = fpath.read_text()
        count = text.count(old)

        if count == 0:
            # Check if the fix is already applied (idempotent re-run)
            if text.count(new) == 1:
                print(f"[SKIP] {fname}: fix already applied  ({label})")
            else:
                print(f"[WARN] {fname}: anchor not found, skipped  ({label})")
            skipped += 1
            continue
        if count > 1:
            print(f"[WARN] {fname}: anchor matched {count} times (expected 1), "
                  f"skipped  ({label})")
            skipped += 1
            continue

        fpath.write_text(text.replace(old, new, 1))
        print(f"[OK]   {fname}: {label}")
        applied += 1

    print(f"\n{applied} patches applied, {skipped} skipped.")


if __name__ == "__main__":
    main()
