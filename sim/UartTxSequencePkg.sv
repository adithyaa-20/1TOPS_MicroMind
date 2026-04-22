`ifndef UARTTXSEQUENCEPKG_INCLUDED_
`define UARTTXSEQUENCEPKG_INCLUDED_

package UartTxSequencePkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"
  import UartGlobalPkg :: *;
  import UartTxPkg ::*;

  `include "/home/tops/1TOPS_MicroMind/soc_integration/tb/uart/src/hvlTop/uartTxAgent/uartTxSequences/UartTxBaseSequence.sv"
  `include "/home/tops/1TOPS_MicroMind/soc_integration/tb/uart/src/hvlTop/uartTxAgent/uartTxSequences/UartTxBaseSequenceWithPattern.sv"
  `include "/home/tops/1TOPS_MicroMind/soc_integration/tb/uart/src/hvlTop/uartTxAgent/uartTxSequences/UartTxTransmitterSequence.sv"

endpackage
`endif

