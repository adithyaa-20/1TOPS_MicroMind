#!/usr/bin/env python3
"""
scan_regression_failures.py

Scans a directory of VCS/UVM regression logs and prints the first
UVM_ERROR or UVM_FATAL line found in each log that has one. Logs with
no UVM_ERROR/UVM_FATAL (i.e. passing tests) are skipped, so the output
only shows the failures you actually need to look at.

USAGE:
    python3 scan_regression_failures.py [path/to/logs]

If no path is given, it looks for a "logs" directory in the current
directory. Matches *.log files only.

WHY THIS EXISTS:
    Regression dashboard showed 18/34 passed. This walks every log in
    the logs/ directory, finds the first REAL UVM_ERROR/UVM_FATAL
    report line (severity anchored at line start, e.g.
    "UVM_ERROR file.sv(123) @ time: scope [ID] message"), and prints
    it next to the filename -- so you can see in one shot whether the
    16 failures share one root cause (same error message repeated) or
    are scattered/distinct bugs.

    NOTE: an earlier version of this script matched "UVM_ERROR" as a
    bare substring, which false-positived on every log's own simv
    invocation echo line (every run passes
    "+uvm_set_action=*,*,UVM_ERROR,UVM_DISPLAY|..." as a plusarg, which
    contains the substring UVM_ERROR without being an actual error).
    That is why the fix below anchors the match to the start of the
    line and explicitly skips lines containing "uvm_set_action" or
    "Command:".

OPTIONS:
    --all         also print PASS for logs with no error/fatal found
    --context N   print N lines of context around the matched line
                  (default 0, i.e. just the matching line itself)
"""

import re
import sys
import argparse
from pathlib import Path

# Matches real UVM report lines, e.g.:
#   UVM_ERROR /path/to/file.sv(123) @ 45000: uvm_test_top... [EX_SB] MISMATCH ...
#   UVM_FATAL @ 0: reporter [ID] message
# Anchored so it does NOT match the simv invocation echo line, which
# contains "UVM_ERROR" only as a substring inside
# "+uvm_set_action=*,*,UVM_ERROR,UVM_DISPLAY|..." -- that line is
# plusarg configuration, not an actual error report.
REPORT_RE = re.compile(r"^\s*UVM_(FATAL|ERROR)\b")

# Lines that are known false-positive carriers (belt-and-suspenders,
# in case UVM_ERROR/UVM_FATAL ever appears in some other echoed
# command line in the future).
SKIP_SUBSTRINGS = ("uvm_set_action", "Command:")


def first_match(lines, pattern):
    """Return (line_no, line_text) for the first line that is an actual
    UVM_ERROR/UVM_FATAL report line, or None if no match."""
    for i, line in enumerate(lines):
        if any(s in line for s in SKIP_SUBSTRINGS):
            continue
        if pattern.match(line):
            return i, line.rstrip("\n")
    return None


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("logdir", nargs="?", default="logs",
                     help="directory containing *.log files (default: logs)")
    ap.add_argument("--all", action="store_true",
                     help="also print PASS entries for clean logs")
    ap.add_argument("--context", type=int, default=0,
                     help="lines of context to print around the match")
    args = ap.parse_args()

    logdir = Path(args.logdir)
    if not logdir.is_dir():
        print(f"ERROR: directory not found: {logdir}")
        sys.exit(1)

    log_files = sorted(logdir.glob("*.log"))
    if not log_files:
        print(f"ERROR: no *.log files found in {logdir}")
        sys.exit(1)

    fail_count = 0
    pass_count = 0

    for f in log_files:
        try:
            text = f.read_text(errors="replace")
        except Exception as e:
            print(f"=== {f.name} ===")
            print(f"  [could not read file: {e}]")
            continue

        lines = text.splitlines(keepends=True)
        match = first_match(lines, REPORT_RE)

        if match is None:
            pass_count += 1
            if args.all:
                print(f"=== {f.name} ===")
                print("  PASS (no UVM_ERROR/UVM_FATAL found)")
            continue

        fail_count += 1
        line_no, line_text = match
        print(f"=== {f.name} ===")
        if args.context > 0:
            start = max(0, line_no - args.context)
            end = min(len(lines), line_no + args.context + 1)
            for j in range(start, end):
                marker = ">> " if j == line_no else "   "
                print(f"{marker}{lines[j].rstrip(chr(10))}")
        else:
            print(f"  {line_text}")
        print()

    print("-" * 60)
    print(f"Logs scanned : {len(log_files)}")
    print(f"With errors  : {fail_count}")
    print(f"Clean        : {pass_count}")


if __name__ == "__main__":
    main()
