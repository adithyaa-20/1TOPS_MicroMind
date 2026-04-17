`ifndef EXTEND_UNIT_AGENT_SV
`define EXTEND_UNIT_AGENT_SV
 
// ============================================================
// FILE    : extend_unit_agent.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// PURPOSE : Block-level agent for the extend_unit
//           Extends riscv_base_agent — all build and connect
//           logic is inherited.
//
//   Parameters instantiate the correct block-level types:
//     REQ = extend_unit_seq_item
//     SQR = extend_unit_sequencer
//     DRV = extend_unit_driver
//     MON = extend_unit_monitor
//
//   Inherited from riscv_base_agent:
//     sqr, drv, mon handles
//     build_phase  — type_id::create for all 3
//     connect_phase — drv.seq_item_port → sqr.seq_item_export
//
//   mon.ap_port is connected in env (not here),
//   matching the project-wide convention.
// ============================================================
 
`include "riscv_pkg.sv"
import riscv_pkg::*;
 
class extend_unit_agent extends riscv_base_agent #(
    extend_unit_seq_item,    // REQ
    extend_unit_sequencer,   // SQR ← dedicated block sequencer
    extend_unit_driver,      // DRV
    extend_unit_monitor      // MON
);
 
    `uvm_component_utils(extend_unit_agent)
 
    function new(string name = "extend_unit_agent",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction
 
endclass : extend_unit_agent
 
`endif // EXTEND_UNIT_AGENT_SV
