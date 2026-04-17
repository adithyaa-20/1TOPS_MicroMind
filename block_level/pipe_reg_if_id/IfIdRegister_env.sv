
`ifndef IFIDREGISTER_ENV_SV
`define IFIDREGISTER_ENV_SV

// ============================================================
// FILE    : IfIdRegister_env.sv
// DUT     : IfIdRegister
// PURPOSE : UVM environment — instantiates agent, scoreboard,
//           coverage and wires monitor ap_port to both.
//
// Connections:
//   agt.mon.ap_port → sbd.ap_imp          (scoreboard)
//   agt.mon.ap_port → cov.analysis_export (coverage)
// ============================================================


`include "uvm_macros.svh"
import uvm_pkg::*;

class IfIdRegister_env extends uvm_env;

    `uvm_component_utils(IfIdRegister_env)

    IfIdRegister_agent       agt;
    IfIdRegister_scoreboard  sbd;
    IfIdRegister_coverage    cov;

    function new(string name = "IfIdRegister_env",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agt = IfIdRegister_agent      ::type_id::create("agt", this);
        sbd = IfIdRegister_scoreboard ::type_id::create("sbd", this);
        cov = IfIdRegister_coverage   ::type_id::create("cov", this);
        `uvm_info("IFID_ENV","Env: agt + sbd + cov created",UVM_HIGH)
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        agt.mon.ap_port.connect(sbd.ap_imp);
        agt.mon.ap_port.connect(cov.analysis_export);
        `uvm_info("IFID_ENV",
            "Env: mon.ap_port → sbd and → cov connected",UVM_HIGH)
    endfunction

endclass : IfIdRegister_env

`endif // IFIDREGISTER_ENV_SV
