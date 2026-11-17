#!/usr/bin/env python3
"""
fix_rxstop_transition.py

Fixes the confirmed RTL bug in obi_uart_rx.sv: the RXSTOP state-transition
logic checked framing_err_q (registered, one cycle stale) instead of
framing_err_d (combinational, current-cycle) when deciding
RXSTOP->RXRESYNCHRONIZE vs RXSTOP->RXIDLE. Since stop_finish and
framing_err_d are both computed in the same cycle as timing_bit_center_edge,
framing_err_q is always stale at the moment of the transition decision,
making RXSTOP->RXRESYNCHRONIZE structurally unreachable as originally written.

This only touches the framing_err_q inside the RXSTOP: state-transition case
arm (matched via unique surrounding context). It does NOT touch the other,
unrelated use of framing_err_q elsewhere in the file (the interrupt
OR-condition "parity_err_q | framing_err_q | break_interrupt"), which is a
separate signal usage and must be left as-is.

Usage:
  python3 fix_rxstop_transition.py                      (searches for obi_uart_rx.sv under .)
  python3 fix_rxstop_transition.py /path/to/obi_uart_rx.sv
  python3 fix_rxstop_transition.py --dry-run
  python3 fix_rxstop_transition.py --revert              (restores from the newest .bak_* file)
"""

import argparse
import datetime
import glob
import os
import sys

ANCHOR = (
    "      RXSTOP: begin\n"
    "        if (stop_finish) begin\n"
    "          if (framing_err_q) begin\n"
    "            state_d = RXRESYNCHRONIZE;\n"
    "          end else begin\n"
    "            state_d = RXIDLE;\n"
    "          end\n"
    "        end\n"
    "      end\n"
)

FIXED = (
    "      RXSTOP: begin\n"
    "        if (stop_finish) begin\n"
    "          if (framing_err_d) begin  // was framing_err_q (registered/stale) -- fixed to use\n"
    "                                    // the combinational, current-cycle value so this\n"
    "                                    // transition is reachable in the same cycle the\n"
    "                                    // framing error is detected\n"
    "            state_d = RXRESYNCHRONIZE;\n"
    "          end else begin\n"
    "            state_d = RXIDLE;\n"
    "          end\n"
    "        end\n"
    "      end\n"
)


def find_file():
    for root, _dirs, files in os.walk("."):
        for fn in files:
            if fn == "obi_uart_rx.sv":
                return os.path.join(root, fn)
    return None


def revert(path):
    backups = sorted(glob.glob(f"{path}.bak_*"))
    if not backups:
        sys.exit(f"No backup files found for {path} (looked for {path}.bak_*)")
    latest = backups[-1]
    with open(latest) as f:
        content = f.read()
    with open(path, "w") as f:
        f.write(content)
    print(f"Reverted {path} from {latest}")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("path", nargs="?", default=None)
    ap.add_argument("--dry-run", action="store_true")
    ap.add_argument("--revert", action="store_true")
    args = ap.parse_args()

    path = args.path or find_file()
    if not path or not os.path.isfile(path):
        sys.exit("Could not find obi_uart_rx.sv. Pass its path explicitly.")

    if args.revert:
        revert(path)
        return

    with open(path) as f:
        text = f.read()

    if "framing_err_d) begin  // was framing_err_q" in text:
        print(f"No change needed: {path} already has the fix applied.")
        return

    count = text.count(ANCHOR)
    if count == 0:
        sys.exit(
            "Could not find the expected RXSTOP state-transition block (exact match) in "
            + path + ".\n"
            "The surrounding code may differ from what was pasted earlier (e.g. debug prints "
            "still present, or whitespace differs). Paste the current content of the RXSTOP: "
            "case arm (search for 'RXSTOP: begin' under the 'State Transformation' case "
            "statement) and I will adjust the anchor."
        )
    if count > 1:
        sys.exit(f"Found {count} matches for the anchor block, expected exactly 1 -- "
                 "refusing to guess which one. Paste the file and I will adjust.")

    new_text = text.replace(ANCHOR, FIXED, 1)

    print("=== Change to apply ===")
    print("File:", path)
    print("  In the RXSTOP: state-transition arm:")
    print("  - if (framing_err_q) begin")
    print("  + if (framing_err_d) begin  // fixed: use current-cycle value, not stale registered one")

    if args.dry_run:
        print("\n--dry-run given: no file was written.")
        return

    ts = datetime.datetime.now().strftime("%Y%m%d_%H%M%S")
    backup = f"{path}.bak_{ts}"
    with open(backup, "w") as f:
        f.write(text)
    with open(path, "w") as f:
        f.write(new_text)

    print(f"\nBackup saved to: {backup}")
    print(f"Updated file:    {path}")
    print("\nNext: recompile (the simv binary must be rebuilt -- check its timestamp against")
    print("this file's timestamp before trusting any result), then rerun")
    print("UartBaudRate9600WithFramingErrorTest and check FSM coverage for obi_uart_rx.")


if __name__ == "__main__":
    main()
