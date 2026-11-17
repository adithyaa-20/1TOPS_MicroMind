set TOP_DESIGN RiscvTop

set RTL_DIR [file normalize "./inputs/Sanity_tb"]
set LIB_DIR [file normalize "./inputs/saed32/lib/stdcell_rvt/db_nldm"]
set OUT_DIR [file normalize "./outputs"]
set RPT_DIR [file normalize "./reports"]

file mkdir $OUT_DIR
file mkdir $RPT_DIR

set TARGET_LIB "$LIB_DIR/saed32rvt_tt0p85v125c.db"

# ----------------------------------------------------------------
# Wire-load model used for the WHOLE design.
# Default flow gave RiscvTop "70000" and ExecuteStage "16000", which
# differ, so compile_ultra could not ungroup the stage boundaries
# (OPT-779). Using one model lets it optimise across them.
# NOTE: this is a pre-layout estimate. Confirm timing after P&R.
# Try "16000" first; if you want a more conservative number, set "70000".
# ----------------------------------------------------------------
set WLM_LIB  "saed32rvt_tt0p85v125c"
set WLM_NAME "16000"

set_app_var target_library "$TARGET_LIB"
set_app_var link_library "* $TARGET_LIB"

set_app_var search_path [list "." "$RTL_DIR" "$LIB_DIR"]

puts ""
puts "======================================================"
puts "ANALYZING RTL"
puts "======================================================"

analyze -format sverilog -define PC_WIDTH=32 "$RTL_DIR/core_memory_pkg.sv"
analyze -format verilog  -define PC_WIDTH=32 "$RTL_DIR/PcSrcCtrlUnit.v"
analyze -format verilog  -define PC_WIDTH=32 "$RTL_DIR/AluUnit.v"
analyze -format verilog  -define PC_WIDTH=32 "$RTL_DIR/LsbClear.v"
analyze -format verilog  -define PC_WIDTH=32 "$RTL_DIR/DataBus_AXI4Lite.v"
analyze -format verilog  -define PC_WIDTH=32 "$RTL_DIR/MulDivUnit.v"
analyze -format verilog  -define PC_WIDTH=32 "$RTL_DIR/ResultMux.v"
analyze -format sverilog -define PC_WIDTH=32 "$RTL_DIR/RiscvTop.sv"

puts ""
puts "======================================================"
puts "ELABORATING $TOP_DESIGN"
puts "======================================================"

elaborate $TOP_DESIGN -architecture verilog -library WORK

current_design $TOP_DESIGN

link

puts ""
puts "======================================================"
puts "READING SDC CONSTRAINTS"
puts "======================================================"

# -echo -verbose prints each command, so any error shows right under
# the line that caused it.
source -echo -verbose "./inputs/sample.sdc"

puts ""
puts "======================================================"
puts "WIRE LOAD AND OPTIMIZATION SETTINGS"
puts "======================================================"

set_wire_load_mode top
set_wire_load_model -name $WLM_NAME -library $WLM_LIB [current_design]

# Optimise all paths within 1.5 ns of the worst one, not just the worst
set_critical_range 1.5 [current_design]

puts ""
puts "======================================================"
puts "STARTING SYNTHESIS"
puts "======================================================"

compile_ultra
compile_ultra -incremental

puts ""
puts "======================================================"
puts "GENERATING REPORTS"
puts "======================================================"

report_area > "$RPT_DIR/area.rpt"

report_power > "$RPT_DIR/power.rpt"

report_timing -max_paths 10 > "$RPT_DIR/timing.rpt"

report_timing -path full -max_paths 3 -input_pins -nets -significant_digits 3 > "$RPT_DIR/timing_full.rpt"

report_qor > "$RPT_DIR/qor.rpt"

report_constraint -all_violators > "$RPT_DIR/constraints.rpt"

report_clock > "$RPT_DIR/clock.rpt"

report_resources > "$RPT_DIR/resources.rpt"

report_reference > "$RPT_DIR/reference.rpt"

check_timing > "$RPT_DIR/check_timing.rpt"

# Print worst setup slack to the screen
set worst_path [get_timing_paths -max_paths 1]
if {[sizeof_collection $worst_path] > 0} {
    set wns [get_attribute $worst_path slack]
    puts "Worst setup slack (WNS): $wns ns   (wire load model: $WLM_NAME)"
}

puts ""
puts "======================================================"
puts "WRITING OUTPUTS"
puts "======================================================"

write -format verilog -hierarchy -output "$OUT_DIR/RiscvTop_synth.v"

write -format ddc -hierarchy -output "$OUT_DIR/RiscvTop_synth.ddc"

write_sdc "$OUT_DIR/RiscvTop_synth.sdc"

puts ""
puts "======================================================"
puts "FINAL DESIGN CHECK"
puts "======================================================"

check_design

puts ""
puts "======================================================"
puts "SYNTHESIS COMPLETED"
puts "======================================================"

puts "Top module : $TOP_DESIGN"
puts "Clock      : sys_clk"
puts "Period     : 5.0 ns"
puts "Netlist    : $OUT_DIR/RiscvTop_synth.v"
puts "DDC        : $OUT_DIR/RiscvTop_synth.ddc"
puts "SDC        : $OUT_DIR/RiscvTop_synth.sdc"
puts "Reports    : $RPT_DIR"
puts ""
