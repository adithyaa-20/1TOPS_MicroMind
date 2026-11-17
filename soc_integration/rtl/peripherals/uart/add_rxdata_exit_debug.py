#!/usr/bin/env python3
"""
add_rxdata_exit_debug.py

Diagnoses why UartStickParityTest's forcedParityMarkTest (LCR=0x3B, par_en=1)
never causes obi_uart_rx to enter RXPAR, even though forcedParitySpaceTest
(run right after it, LCR=0x2B, also par_en=1) does. Confirmed via prior trace:
RXPAR was never entered until well after forcedParityMarkTest had already
finished and reported (falsely) "no parity error" -- the parity check never
ran for that test at all.

Inserts one $display in the RXDATA case arm, at the exact cycle rsr_finish
fires (the frame-complete decision point), printing par_en and the chosen
next state. This lets us see, frame by frade, what par_en actually reads at
the moment each of the four sub-tests' byte finishes -- to find whether the
LCR write from forcedParityMarkTest simply hasn't propagated/settled into
reg_read_i.lcr by the time the very next byte (written immediately after,
with no delay) completes.

Usage:
  python3 add_rxdata_exit_debug.py                     (searches under .)
  python3 add_rxdata_exit_debug.py /path/to/obi_uart_rx.sv
  python3 add_rxdata_exit_debug.py --dry-run
  python3 add_rxdata_exit_debug.py --revert
"""

import argparse
import datetime
import glob
import os
import sys

ANCHOR = (
    "      RXDATA: begin // Stays in this state for \"word_len_bits\" baud_cycles\n"
    "        if (rsr_finish) begin\n"
    "          if (reg_read_i.lcr.par_en) begin\n"
    "            state_d = RXPAR;\n"
    "          end else begin\n"
    "            state_d = RXSTOP;\n"
    "          end\n"
    "        end\n"
    "      end\n"
)

REPLACEMENT = (
    "      RXDATA: begin // Stays in this state for \"word_len_bits\" baud_cycles\n"
    "        if (rsr_finish) begin\n"
    "          $display(\"[DBG_RXDATA_EXIT] t=%0t par_en=%b lcr=%b -> next=%s\", "
    "$time, reg_read_i.lcr.par_en, reg_read_i.lcr, "
    "reg_read_i.lcr.par_en ? \"RXPAR\" : \"RXSTOP\");\n"
    "          if (reg_read_i.lcr.par_en) begin\n"
    "            state_d = RXPAR;\n"
    "          end else begin\n"
    "            state_d = RXSTOP;\n"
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

    if "DBG_RXDATA_EXIT" in text:
        print(f"No change needed: {path} already has the debug print.")
        return

    count = text.count(ANCHOR)
    if count == 0:
        sys.exit(
            "Could not find the expected RXDATA case arm (exact match) in " + path + ".\n"
            "Paste the current content around 'RXDATA: begin' (under the State Transformation "
            "case statement) and I will adjust the anchor. Note: if add_framing_debug.py or "
            "fix_rxstop_transition.py changed nearby formatting, that's fine -- this anchor is "
            "for a different block -- but whitespace must match exactly."
        )
    if count > 1:
        sys.exit(f"Found {count} matches, expected exactly 1 -- refusing to guess. Paste the file.")

    new_text = text.replace(ANCHOR, REPLACEMENT, 1)

    print("=== Change to apply ===")
    print("File:", path)
    print("  In the RXDATA: case arm, after 'if (rsr_finish) begin':")
    print('  + $display("[DBG_RXDATA_EXIT] ...")')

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
    print("\nNext: recompile (check simv timestamp > this file's timestamp), then rerun")
    print("UartStickParityTest, then:")
    print('  grep "DBG_RXDATA_EXIT" UartStickParityTest/UartStickParityTest.log')


if __name__ == "__main__":
    main()
