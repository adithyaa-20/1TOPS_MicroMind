#!/usr/bin/env python3
"""
Patch IdIeRegister_monitor.sv to sample fw_1_ie/fw_2_ie from the EX-stage
output side of the interface into the transaction item.

Root cause:
    The monitor's sample() task samples fw_1_id/fw_2_id (ID-side inputs)
    but never copies vif.mon_cb.fw_1_ie / vif.mon_cb.fw_2_ie (EX-side
    outputs) into item.fw_1_ie / item.fw_2_ie. Those fields default to 0
    and stay there every cycle regardless of the DUT's actual output,
    causing the scoreboard to report exp=0x1 act=0x0 on every cycle where
    fw_1_id/fw_2_id propagated through.

This version matches by line content (ignoring leading/trailing
whitespace) rather than an exact indented block, so it's tolerant of
tabs-vs-spaces differences between what was reviewed and what's on disk.

Usage:
    python3 patch_idieregister_monitor_v2.py [path_to_IdIeRegister_monitor.sv]
"""

import sys
import os
import glob

DEFAULT_SEARCH_ROOT = "/home/tops/1TOPS_MicroMind/block_level"
TARGET_FILENAME = "IdIeRegister_monitor.sv"

ANCHOR_SUBSTR = "item.pc_next_ie"      # line to insert after
STOP_SUBSTR = "item.reg_wr_commit"     # line that must still follow (sanity check)

NEW_LINES_TEMPLATE = [
    "item.fw_1_ie       = vif.mon_cb.fw_1_ie;   // <-- added: was missing, caused SB_MISMATCH",
    "item.fw_2_ie       = vif.mon_cb.fw_2_ie;   // <-- added: was missing, caused SB_MISMATCH",
]

ALREADY_PATCHED_SUBSTR = "vif.mon_cb.fw_1_ie"


def find_target_file():
    if not os.path.isdir(DEFAULT_SEARCH_ROOT):
        return None
    matches = glob.glob(
        os.path.join(DEFAULT_SEARCH_ROOT, "**", TARGET_FILENAME), recursive=True
    )
    if not matches:
        return None
    if len(matches) > 1:
        print("Multiple matches found:")
        for m in matches:
            print(f"  {m}")
        print("Pass the exact path explicitly as an argument.")
        sys.exit(1)
    return matches[0]


def detect_indent(line):
    """Return the leading whitespace of a line, to match surrounding style."""
    return line[: len(line) - len(line.lstrip())]


def apply_patch(filepath):
    with open(filepath, "r") as f:
        lines = f.readlines()

    if any(ALREADY_PATCHED_SUBSTR in l for l in lines):
        print(f"Already patched: {filepath}")
        return False

    anchor_idx = None
    for i, l in enumerate(lines):
        if ANCHOR_SUBSTR in l:
            anchor_idx = i
            break

    if anchor_idx is None:
        print(f"ERROR: could not find a line containing '{ANCHOR_SUBSTR}' in {filepath}.")
        print("Nothing was written. Paste the current sample() task so the")
        print("script can be pointed at the right anchor.")
        sys.exit(1)

    # Sanity check: reg_wr_commit should appear shortly after, confirming
    # we're in the right block (EX-side output sampling), not somewhere else.
    lookahead = "".join(lines[anchor_idx : anchor_idx + 5])
    if STOP_SUBSTR not in lookahead:
        print(f"WARNING: found '{ANCHOR_SUBSTR}' but '{STOP_SUBSTR}' isn't nearby.")
        print("This may not be the EX-side sampling block. Aborting to be safe.")
        sys.exit(1)

    indent = detect_indent(lines[anchor_idx])
    new_lines = [f"{indent}{txt}\n" for txt in NEW_LINES_TEMPLATE]

    backup_path = filepath + ".bak"
    with open(backup_path, "w") as f:
        f.writelines(lines)
    print(f"Backup written: {backup_path}")

    patched_lines = lines[: anchor_idx + 1] + new_lines + lines[anchor_idx + 1 :]
    with open(filepath, "w") as f:
        f.writelines(patched_lines)

    print(f"Patched: {filepath}")
    print(f"Inserted after line {anchor_idx + 1}:")
    for l in new_lines:
        print(f"  {l.rstrip()}")
    return True


def main():
    if len(sys.argv) > 1:
        filepath = sys.argv[1]
        if not os.path.isfile(filepath):
            print(f"ERROR: file not found: {filepath}")
            sys.exit(1)
    else:
        filepath = find_target_file()
        if filepath is None:
            print(
                f"ERROR: could not locate {TARGET_FILENAME} under "
                f"{DEFAULT_SEARCH_ROOT}. Pass the path explicitly:\n"
                f"    python3 {sys.argv[0]} /path/to/{TARGET_FILENAME}"
            )
            sys.exit(1)
        print(f"Found: {filepath}")

    changed = apply_patch(filepath)
    if changed:
        print(
            "\nDone. Recompile/rerun IdIeRegister_regression_test and "
            "confirm SB_MISMATCH count drops to 0 and toggle coverage "
            "reaches 100%."
        )


if __name__ == "__main__":
    main()
