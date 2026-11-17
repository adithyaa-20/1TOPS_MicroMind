#!/usr/bin/env python3
"""
dedupe_fw_seq.py — removes a duplicated IdIeRegister_fw_seq class block
from IdIeRegister_sequences.sv, keeping only the first occurrence.

Usage:
    python3 dedupe_fw_seq.py IdIeRegister_sequences.sv
"""
import sys
import shutil
import datetime
from pathlib import Path

MARKER_START = "class IdIeRegister_fw_seq extends"
MARKER_END = "endclass"

def main():
    if len(sys.argv) != 2:
        print("Usage: python3 dedupe_fw_seq.py IdIeRegister_sequences.sv")
        sys.exit(1)

    path = Path(sys.argv[1])
    text = path.read_text()

    occurrences = text.count(MARKER_START)
    if occurrences <= 1:
        print(f"Found {occurrences} occurrence(s) of '{MARKER_START}' -- nothing to dedupe.")
        return

    print(f"Found {occurrences} occurrences of the fw_seq class -- removing extras, keeping the first.")

    ts = datetime.datetime.now().strftime("%Y%m%d_%H%M%S")
    bak = path.with_suffix(path.suffix + f".bak_dedupe_{ts}")
    shutil.copy2(path, bak)
    print(f"[backup] {path.name} -> {bak.name}")

    # Find the start index of each occurrence
    starts = []
    idx = 0
    while True:
        idx = text.find(MARKER_START, idx)
        if idx == -1:
            break
        starts.append(idx)
        idx += 1

    # For every occurrence after the first, cut only from "class ... extends"
    # through its matching "endclass" (inclusive). Any preceding divider
    # comment is left in place -- a leftover duplicate comment is harmless
    # for compilation, whereas mis-trimming it is not.
    # Process from the LAST duplicate backwards so earlier indices stay valid.
    for start in reversed(starts[1:]):
        end = text.find(MARKER_END, start)
        if end == -1:
            print(f"  [WARN] Could not find matching 'endclass' for duplicate at offset {start}; skipping.")
            continue
        end += len(MARKER_END)
        # Eat one trailing blank line, if present, to avoid leaving a
        # double-blank gap.
        if text[end:end + 2] == "\n\n":
            end += 1

        text = text[:start] + text[end:]
        print(f"  Removed duplicate class body (original offset ~{start})")

    path.write_text(text)
    remaining = text.count(MARKER_START)
    print(f"Done. '{MARKER_START}' now occurs {remaining} time(s) in the file.")

if __name__ == "__main__":
    main()
