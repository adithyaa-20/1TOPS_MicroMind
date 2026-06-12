# ── Read RTL files ─────────────────────────────────────────
read_file -type verilog header.vh
read_file -type verilog pc.v
read_file -type sgdc    pc.sgdc


# ── Set top module ─────────────────────────────────────────
set_option top program_counter

# ── Set lint goal ──────────────────────────────────────────
current_goal lint/lint_rtl

# ── Run ────────────────────────────────────────────────────
run_goal

# ── Save reports ───────────────────────────────────────────
write_report -type violations pc_lint_violations.rpt


exit
