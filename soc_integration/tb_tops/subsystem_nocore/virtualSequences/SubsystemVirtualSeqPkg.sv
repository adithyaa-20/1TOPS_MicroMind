`ifndef SUBSYSTEMVIRTUALSEQPKG_INCLUDED_
`define SUBSYSTEMVIRTUALSEQPKG_INCLUDED_
package SubsystemVirtualSeqPkg;
  `include "uvm_macros.svh"
  import uvm_pkg::*;
  import Axi4LiteMasterWriteSeqPkg::*;
  import Axi4LiteMasterReadSeqPkg::*;
  import MasterVIPSlaveIPEnvPkg::*;
  import subsystem_addr_map_pkg::*;

  `include "SubsystemSmokeSeq.sv"
  `include "SubsystemRegBaseSeq.sv"
  `include "SubsystemRegisterAccessSeq.sv"
  `include "SubsystemFieldSweepSeq.sv"
  `include "SubsystemUseCaseSeq.sv"
  `include "SubsystemSocBaseSeq.sv"
  `include "SubsystemInterruptSeq.sv"
  `include "SubsystemMultiInterruptSeq.sv"
  `include "SubsystemPeripheralIsolationSeq.sv"
  `include "SubsystemStressSeq.sv"
  `include "SubsystemIrqNativeSeq.sv"
  `include "SubsystemMemDecodeSeq.sv"
  `include "SubsystemStressSeq.sv"
  `include "SubsystemIrqNativeSeq.sv"
`include "SubsystemBridgeSeq.sv"
endpackage : SubsystemVirtualSeqPkg
`endif
