`ifndef EXTEND_UNIT_ENV_SV
`define EXTEND_UNIT_ENV_SV
 
// ============================================================
// FILE    : extend_unit_env.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// PURPOSE : Block-level environment for the extend_unit
//           Extends riscv_base_env — all build and connect
//           logic is inherited.
//
//   Parameters instantiate the correct block-level types:
//     REQ = extend_unit_seq_item
//     AGT = extend_unit_agent
//     SBD = extend_unit_scoreboard
//     COV = extend_unit_coverage
//
//   Inherited connections from riscv_base_env:
//     agt.mon.ap_port ──► sbd.ap_imp
//     agt.mon.ap_port ──► cov.analysis_export
// ============================================================
 
`include "riscv_pkg.sv"
import riscv_pkg::*;
 
class extend_unit_env extends riscv_base_env #(
    extend_unit_seq_item,    // REQ
    extend_unit_agent,       // AGT
    extend_unit_scoreboard,  // SBD
    extend_unit_coverage     // COV
);
 
    `uvm_component_utils(extend_unit_env)
 
    function new(string name = "extend_unit_env",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction
 
endclass : extend_unit_env
 
`endif // EXTEND_UNIT_ENV_SV
