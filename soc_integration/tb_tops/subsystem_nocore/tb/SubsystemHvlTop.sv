`ifndef SUBSYSTEMHVLTOP_INCLUDED_
`define SUBSYSTEMHVLTOP_INCLUDED_

module SubsystemHvlTop;
  import MasterVIPSlaveIPTestPkg::*;
  import uvm_pkg::*;

  initial begin : START_TEST
    run_test("SubsystemSmokeTest");
  end

endmodule : SubsystemHvlTop

`endif
