#!/usr/bin/env python3
"""
add_framing_debug.py

Inserts two temporary $display debug lines into obi_uart_rx.sv so we can see,
cycle-by-cycle, exactly what the RX FSM samples at the RXSTOP stop-bit-center
edge and what it decides for the next state. This is for one-time debugging
of the RXSTOP->RXRESYNCHRONIZE coverage gap and should be reverted afterward
(a backup is made automatically, and this script is idempotent/safe to rerun).

Insertion point 1 (inside the RXSTOP combinational block, only fires when
state_q==RXSTOP && timing_bit_center_edge -- i.e. exactly the stop-bit sample
cycle):
    after:   stop_finish = 1'b1;
    adds a $display showing filtered_rxd_q, sync_rxd, and what framing_err_d
    is about to become.

Insertion point 2 (inside the RXSTOP: state-transition case arm, only fires
when stop_finish is true -- i.e. the cycle the FSM actually decides the next
state):
    after:   if (stop_finish) begin
    adds a $display showing framing_err_q and which branch will be taken.

Usage:
  python3 add_framing_debug.py                     (searches for obi_uart_rx.sv under .)
  python3 add_framing_debug.py /path/to/obi_uart_rx.sv
  python3 add_framing_debug.py --dry-run
  python3 add_framing_debug.py --revert             (restores from the newest .bak_* file)
"""

import argparse
import datetime
import glob
import os
import sys

ANCHOR1 = "        stop_finish = 1'b1;\n"
INSERT1 = (
    "        stop_finish = 1'b1;\n"
    "        $display(\"[FRAMING_DBG1] t=%0t filtered_rxd_q=%b sync_rxd=%b "
    "timing_count=%0d will_set_framing_err_d=%b\", $time, filtered_rxd_q, "
    "sync_rxd, timing_count, !filtered_rxd_q);\n"
)

ANCHOR2 = "      RXSTOP: begin\n        if (stop_finish) begin\n"
INSERT2 = (
    "      RXSTOP: begin\n"
    "        if (stop_finish) begin\n"
    "          $display(\"[FRAMING_DBG2] t=%0t state_q=RXSTOP framing_err_q=%b "
    "-> state_d will be %s\", $time, framing_err_q, "
    "framing_err_q ? \"RXRESYNCHRONIZE\" : \"RXIDLE\");\n"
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

    already1 = "FRAMING_DBG1" in text
    already2 = "FRAMING_DBG2" in text
    if already1 and already2:
        print(f"No change needed: {path} already has both debug prints.")
        return

    missing = []
    if not already1 and ANCHOR1 not in text:
        missing.append("anchor 1 (stop_finish = 1'b1;)")
    if not already2 and ANCHOR2 not in text:
        missing.append("anchor 2 (RXSTOP: begin / if (stop_finish) begin)")
    if missing:
        sys.exit(
            "Could not find: " + ", ".join(missing) + " in " + path + "\n"
            "The surrounding code may differ slightly from what was pasted earlier. "
            "Paste the current content around those lines and I will adjust the anchors."
        )

    new_text = text
    if not already1:
        new_text = new_text.replace(ANCHOR1, INSERT1, 1)
    if not already2:
        new_text = new_text.replace(ANCHOR2, INSERT2, 1)

    print("=== Changes to apply ===")
    if not already1:
        print(f"[1] After 'stop_finish = 1\\'b1;' -> add $display(\"[FRAMING_DBG1] ...\")")
    if not already2:
        print(f"[2] After 'if (stop_finish) begin' in RXSTOP arm -> add $display(\"[FRAMING_DBG2] ...\")")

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
    print("\nNext: recompile (vcs), rerun UartBaudRate9600WithFramingErrorTest, then:")
    print(f'  grep "FRAMING_DBG" {path.rsplit("/",1)[0] or "."}/../../../../../tb/sim/'
          f'UartBaudRate9600WithFramingErrorTest/UartBaudRate9600WithFramingErrorTest.log')
    print("(adjust the log path to wherever your run writes it)")


if __name__ == "__main__":
    main()
