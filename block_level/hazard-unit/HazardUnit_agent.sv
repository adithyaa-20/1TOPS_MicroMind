`ifndef HAZARD_AGENT_SV
`define HAZARD_AGENT_SV

// ============================================================
// FILE    : HazardUnit_agent.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// BLOCK   : Hazard Unit
// PURPOSE : UVM agent for the HazardUnit.
//           Active agent — instantiates sequencer, driver, monitor.
//           Monitor's ap_port is exposed at agent level for env
//           to connect to scoreboard and coverage.
// ============================================================

`include "uvm_macros.svh"
import uvm_pkg::*;

class hazard_agent extends uvm_agent;

    `uvm_component_utils(hazard_agent)

    hazard_sequencer sqr;
    hazard_driver    drv;
    hazard_monitor   mon;

    // Analysis port forwarded from monitor
    uvm_analysis_port #(hazard_seq_item) ap_port;

    // ─────────────────────────────────────────────────────────
    // CONSTRUCTOR
    // ─────────────────────────────────────────────────────────
    function new(string name = "hazard_agent",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // ─────────────────────────────────────────────────────────
    // BUILD PHASE — create components
    // ─────────────────────────────────────────────────────────
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        sqr    = hazard_sequencer::type_id::create("sqr",   this);
        drv    = hazard_driver::type_id::create("drv",      this);
        mon    = hazard_monitor::type_id::create("mon",     this);
        ap_port = new("ap_port", this);
    endfunction

    // ─────────────────────────────────────────────────────────
    // CONNECT PHASE — wire driver to sequencer, forward mon port
    // ─────────────────────────────────────────────────────────
    function void connect_phase(uvm_phase phase);
        drv.seq_item_port.connect(sqr.seq_item_export);
        mon.ap_port.connect(ap_port);
    endfunction

endclass : hazard_agent

`endif // HAZARD_AGENT_SV
