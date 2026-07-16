#!/usr/bin/env python3
"""
apply_coverage_fix.py

Applies the fix for cg01_fsm_state 'illegal' bin never being sampled.
Root cause: coverage inferred FSM state from instruction_access_fault
(wrong proxy) instead of reading the DUT's real `state` register.

This script wires vif.dut_state <- dut.state, threads it through the
monitor into mon_txn, and fixes InstructionFetchUnit_coverage.sv to use
the real signal.

Run this from the same directory as the .sv files (inst_fetch_unit/).
Each file is backed up to <file>.bak before being modified.
Re-running is safe: each edit checks whether it was already applied
and skips it if so.
"""

import re
import shutil
import sys
from pathlib import Path

FILES = {
    "if": "InstructionFetchUnit_if.sv",
    "tbtop": "InstructionFetchUnit_tb_top.sv",
    "mon": "InstructionFetchUnit_monitor.sv",
    "cov": "InstructionFetchUnit_coverage.sv",
}


def backup(path: Path):
    bak = path.with_suffix(path.suffix + ".bak")
    if not bak.exists():
        shutil.copy2(path, bak)
        print(f"  backed up -> {bak.name}")
    else:
        print(f"  backup already exists ({bak.name}), not overwriting")


def load(path: Path) -> str:
    if not path.exists():
        print(f"ERROR: {path} not found. Run this script from inst_fetch_unit/.")
        sys.exit(1)
    return path.read_text()


def save(path: Path, text: str):
    path.write_text(text)
    print(f"  wrote {path.name}")


def apply_replacement(path: Path, text: str, old: str, new: str, label: str) -> str:
    if new.strip() in text:
        print(f"  [skip] {label}: already applied")
        return text
    if old not in text:
        print(f"  [WARN] {label}: expected old text not found — check manually")
        return text
    count = text.count(old)
    if count != 1:
        print(f"  [WARN] {label}: old text found {count} times (expected 1) — check manually")
        return text
    text = text.replace(old, new)
    print(f"  [ok]   {label}")
    return text


def fix_if(path: Path):
    print(f"\n== {path.name} ==")
    backup(path)
    text = load(path)

    text = apply_replacement(
        path, text,
        old=(
            "interface InstructionFetchUnit_if #(\n"
            "    parameter integer ADDR_WIDTH = 32,\n"
            "    parameter integer DATA_WIDTH = 32\n"
            ")(\n"
        ),
        new=(
            "interface InstructionFetchUnit_if #(\n"
            "    parameter integer ADDR_WIDTH = 32,\n"
            "    parameter integer DATA_WIDTH = 32,\n"
            "    parameter integer STATE_WIDTH = 2\n"
            ")(\n"
        ),
        label="add STATE_WIDTH parameter",
    )

    text = apply_replacement(
        path, text,
        old="    logic illegal_state_req;\n",
        new=(
            "    logic illegal_state_req;\n"
            "    // ---------------- DUT internal FSM state (coverage visibility) ----------------\n"
            "    // Driven by tb_top from dut.state, mirroring how the illegal-state-force\n"
            "    // watcher already reaches into the DUT hierarchically. Needed because\n"
            "    // coverage previously inferred FSM state from instruction_access_fault,\n"
            "    // which is unrelated to the ILLEGAL (2'b11) encoding and never fires\n"
            "    // during it -- see InstructionFetchUnit_coverage.sv history.\n"
            "    logic [STATE_WIDTH-1:0] dut_state;\n"
        ),
        label="add dut_state signal",
    )

    text = apply_replacement(
        path, text,
        old="        input illegal_state_req;\n    endclocking\n",
        new="        input illegal_state_req;\n        input dut_state;\n    endclocking\n",
        label="add dut_state to mon_cb clocking block",
    )

    save(path, text)


def fix_tbtop(path: Path):
    print(f"\n== {path.name} ==")
    backup(path)
    text = load(path)

    text = apply_replacement(
        path, text,
        old=(
            "  InstructionFetchUnit_if #(\n"
            "    .ADDR_WIDTH(ADDR_WIDTH),\n"
            "    .DATA_WIDTH(DATA_WIDTH)\n"
            "  ) vif (.clk(clk));\n"
        ),
        new=(
            "  InstructionFetchUnit_if #(\n"
            "    .ADDR_WIDTH(ADDR_WIDTH),\n"
            "    .DATA_WIDTH(DATA_WIDTH),\n"
            "    .STATE_WIDTH(STATE_WIDTH)\n"
            "  ) vif (.clk(clk));\n"
        ),
        label="pass STATE_WIDTH into vif instantiation",
    )

    text = apply_replacement(
        path, text,
        old=(
            "  always @(posedge vif.illegal_state_req) begin\n"
            "    force dut.state = 2'b11;\n"
            "    @(posedge clk);\n"
            "    release dut.state;\n"
            "  end\n"
        ),
        new=(
            "  always @(posedge vif.illegal_state_req) begin\n"
            "    force dut.state = 2'b11;\n"
            "    @(posedge clk);\n"
            "    release dut.state;\n"
            "  end\n"
            "\n"
            "  //---------------------------------------------------------\n"
            "  // Coverage visibility into dut.state (see InstructionFetchUnit_if.sv)\n"
            "  //---------------------------------------------------------\n"
            "  assign vif.dut_state = dut.state;\n"
        ),
        label="add assign vif.dut_state = dut.state after illegal-state watcher",
    )

    save(path, text)


def fix_monitor(path: Path):
    print(f"\n== {path.name} ==")
    backup(path)
    text = load(path)

    text = apply_replacement(
        path, text,
        old="  bit                illegal_state_req;\n  `uvm_object_utils(InstructionFetchUnit_mon_txn)",
        new=(
            "  bit                illegal_state_req;\n"
            "  bit [1:0]          dut_state;\n"
            "  `uvm_object_utils(InstructionFetchUnit_mon_txn)"
        ),
        label="add dut_state field to mon_txn class",
    )

    text = apply_replacement(
        path, text,
        old="    t.illegal_state_req          = vif.mon_cb.illegal_state_req;\n",
        new=(
            "    t.illegal_state_req          = vif.mon_cb.illegal_state_req;\n"
            "    t.dut_state                  = vif.mon_cb.dut_state;\n"
        ),
        label="populate t.dut_state from vif.mon_cb.dut_state",
    )

    save(path, text)


def fix_coverage(path: Path):
    print(f"\n== {path.name} ==")
    backup(path)
    text = load(path)

    # Comment block above the shadow-FSM logic
    text = apply_replacement(
        path, text,
        old=(
            "  // Shadow FSM state, tracked the same way the scoreboard tracks it, purely\n"
            "  // for sampling CG01/CG02/CG04 crosses (state is not a DUT output, so it is\n"
            "  // inferred from stall_i/axi_rready exactly as the RTL derives them).\n"
        ),
        new=(
            "  // FSM state used for sampling CG01/CG02/CG04 crosses, sourced directly\n"
            "  // from the DUT's internal `state` register via vif.dut_state.\n"
        ),
        label="update stale header comment",
    )

    # The actual heuristic -> direct signal replacement.
    # Matched via regex since indentation/comment wrapping can vary slightly.
    pattern = re.compile(
        r"if \(t\.instruction_access_fault\)\s*\n"
        r"\s*cur_state = ILLEGAL;\s*\n"
        r"\s*else if \(!t\.stall_i\)\s*\n"
        r"\s*cur_state = IDLE;\s*\n"
        r"\s*else if \(t\.axi_rready\)\s*\n"
        r"\s*cur_state = WAIT_R;\s*\n"
        r"\s*else\s*\n"
        r"\s*cur_state = ADDR;\n"
    )

    new_block = (
        "// cur_state now comes directly from the DUT's internal `state` signal\n"
        "    // (routed via vif.dut_state, see InstructionFetchUnit_if.sv), instead of\n"
        "    // being inferred from instruction_access_fault. The old heuristic treated\n"
        "    // instruction_access_fault as a proxy for ILLEGAL, but that signal is only\n"
        "    // set on a bad AXI response during WAIT_R and is structurally unrelated\n"
        "    // to the FSM's default-branch ILLEGAL (2'b11) recovery path -- so the\n"
        "    // illegal bin could never be sampled under the old logic.\n"
        "    cur_state = state_e'(t.dut_state);\n"
    )

    if "cur_state = state_e'(t.dut_state);" in text:
        print("  [skip] replace instruction_access_fault heuristic: already applied")
    elif pattern.search(text):
        text = pattern.sub(new_block, text, count=1)
        print("  [ok]   replace instruction_access_fault heuristic with direct state read")
    else:
        print("  [WARN] could not locate the instruction_access_fault heuristic block — check manually")

    save(path, text)


def main():
    base = Path(".")
    print("Applying FSM coverage fix (cg01_fsm_state 'illegal' bin gap)...")

    fix_if(base / FILES["if"])
    fix_tbtop(base / FILES["tbtop"])
    fix_monitor(base / FILES["mon"])
    fix_coverage(base / FILES["cov"])

    print(
        "\nDone. Review the [WARN] lines above (if any) before recompiling.\n"
        "Backups saved as <file>.bak in this directory.\n"
        "Next steps:\n"
        "  1. Recompile:  ./run.sh   (or your vcs compile step)\n"
        "  2. Rerun regression\n"
        "  3. Check cg01_fsm_state 'illegal' bin in coverage_report/ for hits\n"
    )


if __name__ == "__main__":
    main()
