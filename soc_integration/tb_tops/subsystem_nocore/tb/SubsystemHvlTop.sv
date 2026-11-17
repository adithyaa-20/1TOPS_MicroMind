`ifndef SUBSYSTEMHVLTOP_INCLUDED_
`define SUBSYSTEMHVLTOP_INCLUDED_

module SubsystemHvlTop;
  import MasterVIPSlaveIPTestPkg::*;
  import uvm_pkg::*;

  initial begin : START_TEST
    uvm_config_db#(virtual memmap_decode_if)::set(
      null, "*", "memmap_decode_vif", SubsystemHdlTop.memmap_if);
    run_test("SubsystemSmokeTest");
  end

endmodule : SubsystemHvlTop

`endif
