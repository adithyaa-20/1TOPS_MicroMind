#!/usr/bin/env python3
"""
apply_cg03_fix.py

Fixes cg03_flush_timing cross-sequence state bleed: cur_flush_class /
flush_pending_cycles are class-scope members in InstructionFetchUnit_coverage
that were only ever reset when a fetch produced fetch_valid/instruction_
access_fault. When a flush episode's own fetch was suppressed by the RTL
(fetch_valid/fault forced to 0 while flush_i/flush_pending is set), the
stale classification silently carried forward and got misattributed to the
next, unrelated sequence's first completing fetch (confirmed via CG03_DEBUG
trace: FLUSH_PENDING_MULTI incorrectly showing up on dir_back_to_back_fetch_seq
and other unrelated PCs).

Fix: add a static self-reference + reset_flush_state() to the coverage
component, and call it from InstructionFetchUnit_base_seq::post_body(),
which UVM invokes automatically after every root-level sequence (all
directed/random seqs here are started via seq.start(m_sequencer) with no
parent, so post_body() fires for each one).

Run this from the inst_fetch_unit/ directory. Backs up both files to
<file>.bak before modifying. Safe to re-run (skips already-applied edits).
"""

import re
import shutil
import sys
from pathlib import Path

COV_FILE = "InstructionFetchUnit_coverage.sv"
SEQ_FILE = "InstructionFetchUnit_seq.sv"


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


def fix_coverage(path: Path):
    print(f"\n== {path.name} ==")
    backup(path)
    text = load(path)

    # --- 1. Add static self-reference + reset_flush_state() after the
    #        `uvm_component_utils line for InstructionFetchUnit_coverage ---
    marker = "`uvm_component_utils(InstructionFetchUnit_coverage)"
    static_block = (
        "\n  // Static self-reference so sequences can reset cross-sequence-carried\n"
        "  // cg03 classification state via post_body(), without needing a config_db\n"
        "  // handle. Fixes: cur_flush_class/flush_pending_cycles previously bled\n"
        "  // across unrelated directed sequences when a flush episode's own fetch\n"
        "  // was suppressed (RTL forces fetch_valid=0 during flush_pending), leaving\n"
        "  // the stale classification to attach to whatever fetch ran next.\n"
        "  static InstructionFetchUnit_coverage m_inst;\n"
        "\n"
        "  static function void reset_flush_state();\n"
        "    if (m_inst != null) begin\n"
        "      m_inst.cur_flush_class      = NO_FLUSH;\n"
        "      m_inst.flush_pending_cycles = 0;\n"
        "    end\n"
        "  endfunction\n"
    )

    if "static function void reset_flush_state();" in text:
        print("  [skip] static reset_flush_state(): already applied")
    elif marker in text:
        text = text.replace(marker, marker + static_block, 1)
        print("  [ok]   added static m_inst + reset_flush_state()")
    else:
        print("  [WARN] could not find `uvm_component_utils(InstructionFetchUnit_coverage) — check manually")

    # --- 2. Ensure build_phase sets m_inst = this ---
    if "m_inst = this;" in text:
        print("  [skip] m_inst = this;: already applied")
    else:
        bp_pattern = re.compile(
            r"(function void build_phase\(uvm_phase phase\);\s*\n"
            r"\s*super\.build_phase\(phase\);\s*\n)"
        )
        if bp_pattern.search(text):
            text = bp_pattern.sub(r"\1    m_inst = this;\n", text, count=1)
            print("  [ok]   added m_inst = this; inside existing build_phase")
        else:
            # No build_phase found at all -- add one right after the class
            # declaration / static block.
            class_decl_pattern = re.compile(
                r"(class InstructionFetchUnit_coverage extends uvm_subscriber #\(InstructionFetchUnit_mon_txn\);\n)"
            )
            new_build_phase = (
                "\n"
                "  function void build_phase(uvm_phase phase);\n"
                "    super.build_phase(phase);\n"
                "    m_inst = this;\n"
                "  endfunction\n"
            )
            if class_decl_pattern.search(text):
                text = class_decl_pattern.sub(r"\1" + new_build_phase, text, count=1)
                print("  [ok]   no build_phase found -- added new build_phase with m_inst = this;")
            else:
                print("  [WARN] could not find class declaration line to insert build_phase — check manually")

    save(path, text)


def fix_seq(path: Path):
    print(f"\n== {path.name} ==")
    backup(path)
    text = load(path)

    if "InstructionFetchUnit_coverage::reset_flush_state();" in text:
        print("  [skip] post_body() reset call: already applied")
        save(path, text)
        return

    post_body_block = (
        "\n"
        "  task post_body();\n"
        "    // Resets cg03 flush-classification state after every root-level\n"
        "    // sequence, preventing a stale cur_flush_class from a suppressed\n"
        "    // flush-episode fetch (fetch_valid/fault forced 0 by the RTL while\n"
        "    // flush_i/flush_pending is set) from bleeding into the next,\n"
        "    // unrelated sequence's first completing fetch.\n"
        "    InstructionFetchUnit_coverage::reset_flush_state();\n"
        "  endtask\n"
    )

    new_fn_pattern = re.compile(
        r"(function new\(string name = \"InstructionFetchUnit_base_seq\"\);\s*\n"
        r"\s*super\.new\(name\);\s*\n"
        r"\s*endfunction\s*\n)"
    )

    if new_fn_pattern.search(text):
        text = new_fn_pattern.sub(r"\1" + post_body_block, text, count=1)
        print("  [ok]   added post_body() override to InstructionFetchUnit_base_seq")
    else:
        print("  [WARN] could not find base_seq's new() function to insert after — check manually")

    save(path, text)


def main():
    base = Path(".")
    print("Applying cg03_flush_timing cross-sequence state-bleed fix...")

    fix_coverage(base / COV_FILE)
    fix_seq(base / SEQ_FILE)

    print(
        "\nDone. Review any [WARN] lines above before recompiling.\n"
        "Backups saved as <file>.bak in this directory.\n"
        "Next steps:\n"
        "  1. Recompile + rerun:  ./run.sh\n"
        "  2. grep CG03_DEBUG sim.log   (confirm stale classifications no longer leak)\n"
        "  3. grep -n -A20 cg03_flush_timing coverage_report/grpinfo.txt   (confirm gap closes)\n"
    )


if __name__ == "__main__":
    main()
