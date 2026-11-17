#!/usr/bin/env python3
"""
apply_framing_fix.py

Fixes the UART RX framing-error BFM stimulus so it drives a clean logic-0
stop bit instead of an X, which is why obi_uart_rx never sampled
filtered_rxd_q=0 at the stop-bit center and RXSTOP->RXRESYNCHRONIZE stayed
uncovered.

What it does:
  1. Locates UartRxDriverBfm.sv (pass the path, or let it search under the
     current directory).
  2. Makes a timestamped backup next to the original file.
  3. Replaces the line   rx = 'b x;   with   rx = 1'b0;   inside the framing-
     error injection branch only (it matches on the surrounding context, not
     just any 'rx = 'b x;' in the file).
  4. Prints a diff-style before/after so you can confirm before it's used.

Usage:
  python3 apply_framing_fix.py
      (searches for UartRxDriverBfm.sv under the current directory)

  python3 apply_framing_fix.py /path/to/UartRxDriverBfm.sv
      (edits that exact file)

  python3 apply_framing_fix.py --dry-run
      (shows what would change, writes nothing)
"""

import argparse
import datetime
import os
import re
import sys

OLD_BLOCK_RE = re.compile(
    r"(uartFramingErrorInjection\s*==\s*1\s*&&\s*"
    r"uartConfigStruct\.uartBreakingErrorInjection\s*==\s*0\s*\)\s*begin"
    r".*?)"
    r"rx\s*=\s*'b\s*x\s*;",
    re.S,
)


def find_file():
    for root, _dirs, files in os.walk("."):
        for fn in files:
            if fn == "UartRxDriverBfm.sv":
                return os.path.join(root, fn)
    return None


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("path", nargs="?", default=None,
                    help="path to UartRxDriverBfm.sv (default: search under .)")
    ap.add_argument("--dry-run", action="store_true",
                    help="show the change without writing the file")
    args = ap.parse_args()

    path = args.path or find_file()
    if not path or not os.path.isfile(path):
        sys.exit("Could not find UartRxDriverBfm.sv. Pass its path explicitly, "
                 "e.g. python3 apply_framing_fix.py tb/uart/src/hdlTop/uartRxAgentBfm/UartRxDriverBfm.sv")

    with open(path, "r") as f:
        text = f.read()

    m = OLD_BLOCK_RE.search(text)
    if not m:
        # fall back: maybe already fixed, or the surrounding text differs slightly
        if "rx = 1'b0;" in text and "uartFramingErrorInjection" in text:
            print(f"No change needed: {path} already drives rx = 1'b0; in the framing-error branch.")
            return
        sys.exit(
            "Could not find the expected framing-error block (\"rx = 'b x;\" inside the "
            "uartFramingErrorInjection branch) in " + path + ".\n"
            "Paste the ~15 lines around 'uartFramingErrorInjection' from that file and I will "
            "write an exact patch for it."
        )

    context_before = m.group(1)
    new_text = text[:m.start()] + context_before + "rx = 1'b0;" + text[m.end():]

    print("=== Change to apply ===")
    print(f"File: {path}")
    print("  - rx = 'b x;")
    print("  + rx = 1'b0;   // drive a clean low for a real framing error, not X")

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
    print("\nNext: recompile/rerun UartBaudRate9600WithFramingErrorTest and regenerate the merged URG report.")


if __name__ == "__main__":
    main()
