`ifndef SUBSYSTEMHVLTOP_INCLUDED_
`define SUBSYSTEMHVLTOP_INCLUDED_

module SubsystemHvlTop;
  import MasterVIPSlaveIPTestPkg::*;
  import uvm_pkg::*;

  initial begin : START_TEST
    uvm_config_db#(virtual memmap_decode_if)::set(
      null, "*", "memmap_decode_vif", SubsystemHdlTop.memmap_if);
    uvm_config_db#(virtual irq_if)::set(null, "*", "irq_vif", SubsystemHdlTop.irq_vif);
    uvm_config_db#(virtual pin_if)::set(null, "*", "pin_vif", SubsystemHdlTop.pin_vif);
    run_test("SubsystemSmokeTest");
  end

endmodule : SubsystemHvlTop

`endif
