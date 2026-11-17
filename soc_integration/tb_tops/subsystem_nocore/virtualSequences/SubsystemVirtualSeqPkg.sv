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
endpackage : SubsystemVirtualSeqPkg
`endif
