package mul_div_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"
// ------------------- MulDivUnit -------------------
  `include "MulDivUnit_seq_item.sv"
  `include "MulDivUnit_sequencer.sv"
  `include "MulDivUnit_driver.sv"
  `include "MulDivUnit_monitor.sv"
  `include "MulDivUnit_coverage.sv"

  `include "MulDivUnit_scoreboard.sv"
  `include "MulDivUnit_agent.sv"
  `include "MulDivUnit_seq.sv"
  `include "MulDivUnit_coverage_fix_seq.sv"
  `include "MulDivUnit_new_seq.sv"      // NEW
  `include "MulDivUnit_env.sv"
endpackage : mul_div_pkg
