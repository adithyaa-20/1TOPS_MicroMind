// inst_fetch_pkg.sv  (NEW)
package inst_fetch_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  `include "InstructionFetchUnit_seq_item.sv"
  `include "InstructionFetchUnit_driver.sv"
  `include "InstructionFetchUnit_monitor.sv"
  `include "InstructionFetchUnit_sequencer.sv"
  `include "InstructionFetchUnit_agent.sv"
  `include "InstructionFetchUnit_coverage.sv"
  `include "InstructionFetchUnit_seq.sv"
  `include "InstructionFetchUnit_scoreboard.sv"

  `include "InstructionFetchUnit_env.sv"
  `include "InstructionFetchUnit_test.sv"
  // only - intentionally NOT included here
endpackage
