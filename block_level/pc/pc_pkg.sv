// pc_pkg.sv  (NEW)
package pc_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  `include "Pc_seq_item.sv"
  `include "Pc_sequencer.sv"
  `include "Pc_driver.sv"
   `include "Pc_monitor.sv"
   `include "Pc_seq.sv"
   `include "Pc_agent.sv"
   `include "Pc_scoreboard.sv"
  `include "Pc_coverage.sv"
 
  `include "Pc_env.sv"
  `include "Pc_test.sv"
  // intentionally NOT included here
endpackage
