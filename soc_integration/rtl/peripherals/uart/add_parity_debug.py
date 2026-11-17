#!/usr/bin/env python3
"""
add_parity_debug.py

Inserts temporary $display debug lines into obi_uart_rx.sv's RXPAR
(parity-check) block, to diagnose why UartStickParityTest's
forcedParityMarkTest/forcedParitySpaceTest (which write real LCR values via
loopback APB access -- LCR=0x3B and 0x2B, hitting lcr[5:4]=2'b11 and 2'b10)
still leave obi_uart_rx.sv lines 327/328 ("Forced 1"/"Forced 0" parity cases)
uncovered in the merged coverage report.

Two prints are added:
  DBG_PAR_ENTER -- fires every cycle state_q==RXPAR is entered/active (even
                   before timing_bit_center_edge), so we can confirm the FSM
                   ever reaches RXPAR at all during the loopback parity tests.
                   Prints par_en and lcr[5:4].
  DBG_PAR_CASE  -- fires only when timing_bit_center_edge is true inside
                   RXPAR (the actual sampling cycle), printing lcr[5:4],
                   filtered_rxd_q, data_parity, and the resulting
                   parity_err_d for that cycle.

If DBG_PAR_ENTER never appears in the log for the stick-parity test, the FSM
never reaches RXPAR under loopback -- meaning loopback likely bypasses the
serial RX front-end (obi_uart_rx) entirely, which would explain the gap
without any RTL bug: it would mean these two lines need a REAL serial-path
test (BFM-driven RX with the DUT's own TX driving it, or an external-loop
config), not a loopback-only one.

Usage:
  python3 add_parity_debug.py                     (searches for obi_uart_rx.sv under .)
  python3 add_parity_debug.py /path/to/obi_uart_rx.sv
  python3 add_parity_debug.py --dry-run
  python3 add_parity_debug.py --revert             (restores from the newest .bak_* file)
"""

import argparse
import datetime
import glob
import os
import sys

ANCHOR = (
    "    if (state_q == RXPAR) begin\n"
    "      parity_err_d = 1'b0;\n"
    "      data_parity  = ^rsr_q; // XOR to compute parity of data bits\n"
    "\n"
    "      if (timing_bit_center_edge) begin\n"
    "        case (reg_read_i.lcr[5:4]) // Read Parity Configuration\n"
)

REPLACEMENT = (
    "    if (state_q == RXPAR) begin\n"
    "      $display(\"[DBG_PAR_ENTER] t=%0t state_q=RXPAR par_en=%b lcr54=%b\", "
    "$time, reg_read_i.lcr.par_en, reg_read_i.lcr[5:4]);\n"
    "      parity_err_d = 1'b0;\n"
    "      data_parity  = ^rsr_q; // XOR to compute parity of data bits\n"
    "\n"
    "      if (timing_bit_center_edge) begin\n"
    "        $display(\"[DBG_PAR_CASE] t=%0t lcr54=%b filtered_rxd_q=%b data_parity=%b\", "
    "$time, reg_read_i.lcr[5:4], filtered_rxd_q, data_parity);\n"
    "        case (reg_read_i.lcr[5:4]) // Read Parity Configuration\n"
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

    if "DBG_PAR_ENTER" in text and "DBG_PAR_CASE" in text:
        print(f"No change needed: {path} already has both parity debug prints.")
        return

    count = text.count(ANCHOR)
    if count == 0:
        sys.exit(
            "Could not find the expected RXPAR block (exact match) in " + path + ".\n"
            "The surrounding code may differ slightly (whitespace, or debug prints from a "
            "previous script still present). Paste the current content around "
            "'if (state_q == RXPAR) begin' and I will adjust the anchor."
        )
    if count > 1:
        sys.exit(f"Found {count} matches, expected exactly 1 -- refusing to guess. Paste the file.")

    new_text = text.replace(ANCHOR, REPLACEMENT, 1)

    print("=== Changes to apply ===")
    print("File:", path)
    print("  [1] After 'if (state_q == RXPAR) begin' -> add $display(\"[DBG_PAR_ENTER] ...\")")
    print("  [2] After 'if (timing_bit_center_edge) begin' (inside RXPAR) -> add $display(\"[DBG_PAR_CASE] ...\")")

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
    print('  grep "DBG_PAR" UartStickParityTest/UartStickParityTest.log')


if __name__ == "__main__":
    main()
