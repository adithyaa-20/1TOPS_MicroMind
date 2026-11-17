#!/usr/bin/env python3
"""
add_rxstart_debug.py

Adds a $display at the RXIDLE->RXSTART transition (start-bit detection) in
obi_uart_rx.sv, printing $time and the LCR value in effect at that moment.
This counts how many frames the RX side actually starts receiving during
UartStickParityTest, and with what LCR config -- to check whether
noParityTest's and forcedParityMarkTest's bytes are being lost/skipped or
whether their reception overlaps with the next sub-test's LCR write (since
waitTxIdle only checks TX-side completion, not RX-side).

Usage:
  python3 add_rxstart_debug.py                     (searches under .)
  python3 add_rxstart_debug.py /path/to/obi_uart_rx.sv
  python3 add_rxstart_debug.py --dry-run
  python3 add_rxstart_debug.py --revert
"""

import argparse
import datetime
import glob
import os
import sys

ANCHOR = (
    "      RXIDLE: begin\n"
    "        if (filtered_rxd_q & ~sync_rxd) begin // falling edge\n"
    "          state_d = RXSTART;\n"
)

REPLACEMENT = (
    "      RXIDLE: begin\n"
    "        if (filtered_rxd_q & ~sync_rxd) begin // falling edge\n"
    "          $display(\"[DBG_RXSTART] t=%0t frame_start lcr=%b\", $time, reg_read_i.lcr);\n"
    "          state_d = RXSTART;\n"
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

    if "DBG_RXSTART" in text:
        print(f"No change needed: {path} already has the debug print.")
        return

    count = text.count(ANCHOR)
    if count == 0:
        sys.exit(
            "Could not find the expected RXIDLE case arm (exact match) in " + path + ".\n"
            "Paste the current content around 'RXIDLE: begin' (under the State Transformation "
            "case statement) and I will adjust the anchor."
        )
    if count > 1:
        sys.exit(f"Found {count} matches, expected exactly 1 -- refusing to guess. Paste the file.")

    new_text = text.replace(ANCHOR, REPLACEMENT, 1)

    print("=== Change to apply ===")
    print("File:", path)
    print("  In the RXIDLE: case arm, after the falling-edge if:")
    print('  + $display("[DBG_RXSTART] ...")')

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
    print('  grep "DBG_RXSTART\\|DBG_RXDATA_EXIT" UartStickParityTest/UartStickParityTest.log')


if __name__ == "__main__":
    main()
