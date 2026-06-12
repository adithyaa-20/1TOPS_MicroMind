`ifndef HAZARD_ENV_SV
`define HAZARD_ENV_SV

// ============================================================
// FILE    : HazardUnit_env.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// BLOCK   : Hazard Unit
// PURPOSE : Top-level UVM environment for the HazardUnit.
//           Instantiates hazard_agent, hazard_scoreboard,
//           and hazard_coverage. Connects monitor → scoreboard
//           and monitor → coverage via analysis connections.
// ============================================================

`include "uvm_macros.svh"
import uvm_pkg::*;

class hazard_env extends uvm_env;

    `uvm_component_utils(hazard_env)

    hazard_agent       agt;
    hazard_scoreboard  sbd;
    hazard_coverage    cov;

    // ─────────────────────────────────────────────────────────
    // CONSTRUCTOR
    // ─────────────────────────────────────────────────────────
    function new(string name = "hazard_env",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // ─────────────────────────────────────────────────────────
    // BUILD PHASE — create all components
    // ─────────────────────────────────────────────────────────
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agt = hazard_agent::type_id::create("agt",     this);
        sbd = hazard_scoreboard::type_id::create("sbd", this);
        cov = hazard_coverage::type_id::create("cov",  this);
    endfunction

    // ─────────────────────────────────────────────────────────
    // CONNECT PHASE — wire monitor analysis port
    // ─────────────────────────────────────────────────────────
    function void connect_phase(uvm_phase phase);
        // Monitor → Scoreboard
        agt.ap_port.connect(sbd.analysis_export);
        // Monitor → Coverage
        agt.ap_port.connect(cov.analysis_export);
    endfunction

endclass : hazard_env

`endif // HAZARD_ENV_SV
