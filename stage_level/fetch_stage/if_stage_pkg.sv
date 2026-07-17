// if_stage_pkg.sv
package if_stage_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  // block-level packages (reused agent/seq_item/interface per test
  // plan Section 3 -- imported here even though only pc_pkg's
  // agent is instantiated active; inst_fetch_pkg / prefetch_buffer_pkg
  // are imported for type visibility only, no agents pulled in from
  // them at this level)
  import pc_pkg::*;
  import inst_fetch_pkg::*;
  import PrefetchBuffer_pkg::*;   // <- confirm exact package name

  // stage-level new files -- order matters (each depends on the
  // previous: seq_item -> sequencer -> driver/monitor -> agent ->
  // seq -> scoreboard/coverage -> env -> test)
  `include "FetchStage_seq_item.sv"
  `include "FetchStage_sequencer.sv"
  `include "FetchStage_driver.sv"
  `include "FetchStage_monitor.sv"
  `include "FetchStage_agent.sv"
  `include "FetchStage_seq.sv"
  `include "FetchStage_scoreboard.sv"
  `include "FetchStage_coverage.sv"
  `include "FetchStage_env.sv"
  `include "FetchStage_test.sv"
endpackage
