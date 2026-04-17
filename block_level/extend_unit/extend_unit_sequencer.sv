`ifndef EXTEND_UNIT_SEQUENCER_SV
`define EXTEND_UNIT_SEQUENCER_SV
 
// ============================================================
// FILE    : extend_unit_sequencer.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// PURPOSE : Block-level sequencer for the extend_unit
//           Extends riscv_base_sequencer — no customization
//           needed for this block, but kept as a dedicated
//           file for consistency across all 20 blocks.
//
// ROLE IN UVM:
//   Sequence ──[push]──► Sequencer ──[pull]──► Driver
//
// USAGE (in agent):
//   class extend_unit_agent extends riscv_base_agent #(
//       extend_unit_seq_item,
//       extend_unit_sequencer,   ← this class
//       extend_unit_driver,
//       extend_unit_monitor
//   );
// ============================================================
 
`include "riscv_pkg.sv"
import riscv_pkg::*;
 
class extend_unit_sequencer extends riscv_base_sequencer #(extend_unit_seq_item);
 
    `uvm_component_utils(extend_unit_sequencer)
 
    function new(string name = "extend_unit_sequencer",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction
 
endclass : extend_unit_sequencer
`endif // EXTEND_UNIT_SEQUENCER_SV
