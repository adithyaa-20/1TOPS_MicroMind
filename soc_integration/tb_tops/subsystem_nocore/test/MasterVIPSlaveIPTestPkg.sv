`ifndef MASTERVIPSLAVEIPTESTPKG_INCLUDED_
`define MASTERVIPSLAVEIPTESTPKG_INCLUDED_

package MasterVIPSlaveIPTestPkg;
  
  `include "uvm_macros.svh"
  import uvm_pkg::*;
  import Axi4LiteWriteMasterGlobalPkg::*;
  import Axi4LiteReadMasterGlobalPkg::*;
  import Axi4LiteWriteSlaveGlobalPkg::*;
  import Axi4LiteReadSlaveGlobalPkg::*;
  import Axi4LiteMasterWriteSeqPkg::*;
  import Axi4LiteMasterReadSeqPkg::*;
  import Axi4LiteMasterWritePkg::*;
  import Axi4LiteMasterReadPkg::*;
  import Axi4LiteSlaveWritePkg::*;
  import Axi4LiteSlaveReadPkg::*;
  import Axi4LiteWriteMasterEnvPkg::*;
  import Axi4LiteReadMasterEnvPkg::*;
  import Axi4LiteWriteSlaveEnvPkg::*;
  import Axi4LiteReadSlaveEnvPkg::*;
  import Axi4LiteMasterEnvPkg::*;
  import Axi4LiteSlaveEnvPkg::*;
  import MasterVIPSlaveIPEnvPkg::*;
  import SubsystemVirtualSeqPkg::*;
  import MasterVIPSlaveIPVirtualSeqPkg::*;

  //including base_test for testing
  `include "MasterVIPSlaveIPBaseTest.sv"
  `include "SubsystemSmokeTest.sv"
  `include "SubsystemRegTests.sv"
  `include "SubsystemInterruptTest.sv"
  `include "SubsystemMultiInterruptTest.sv"
  `include "SubsystemPeripheralIsolationTest.sv"
  `include "SubsystemStressTest.sv"
  `include "SubsystemIrqNativeTest.sv"
  `include "SubsystemMemDecodeTest.sv"
  `include "SubsystemStressTest.sv"
  `include "SubsystemIrqNativeTest.sv"
  `include "MasterVIPSlaveIPWriteTest.sv"
  `include "MasterVIPSlaveIPReadTest.sv"
  // DEFERRED per runbook Step 5/7-12 — re-enable when test file is written
  // `include "MasterVIPSlaveIPWriteFollowedByReadTest.sv"
  // DEFERRED per runbook Step 5/7-12 — re-enable when test file is written
  // `include "MasterVIPSlaveIPOutstandingTransactionTest.sv"



`include "SubsystemBridgeTest.sv"
  `include "BridgeBackpressureTest.sv"
  `include "SubsystemRandomDelayTest.sv"
  `include "SubsystemConcurrentCheckTest.sv"
endpackage : MasterVIPSlaveIPTestPkg

`endif
