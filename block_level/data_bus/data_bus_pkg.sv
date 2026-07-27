package data_bus_pkg;
 
  import uvm_pkg::*;
  `include "uvm_macros.svh"
 
  // ---- Include order matters: base items before the classes that use them ----
  `include "DataBus_AXI4Lite_seq_item.sv"     // transaction class - no deps
  `include "DataBus_AXI4Lite_sequencer.sv"    // typedef'd on seq_item
  `include "DataBus_AXI4Lite_driver.sv"       // drives seq_item via sequencer
  `include "DataBus_AXI4Lite_monitor.sv"      // samples bus, builds seq_item
  `include "DataBus_AXI4Lite_coverage.sv"     // subscriber, consumes monitor analysis port
  `include "DataBus_AXI4Lite_scoreboard.sv"   // subscriber/comparator
  `include "DataBus_AXI4Lite_agent.sv"        // composes sequencer+driver+monitor
  `include "DataBus_AXI4Lite_env.sv"          // composes agent+coverage+scoreboard
  `include "DataBus_AXI4Lite_seq.sv"          // sequence library built on seq_item
 
  // Uncomment if you want the test class compiled inside the package too
  // (common alternative: keep it out and compile DataBus_AXI4Lite_test.sv
  // directly at the stage/top level after importing this package).
  // `include "DataBus_AXI4Lite_test.sv"
 
endpackage : data_bus_pkg
