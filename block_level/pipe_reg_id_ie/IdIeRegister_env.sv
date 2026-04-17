`ifndef IDIEREGSITER_ENV_SV
`define IDIEREGSITER_ENV_SV

// ============================================================
// FILE    : IdIeRegister_env.sv
// DUT     : IdIeRegister
// PURPOSE : UVM environment — instantiates agent, scoreboard,
//           and coverage; wires monitor ap_port to both.
//
// Connections made here:
//   agent.mon.ap_port  →  scoreboard.ap_imp
//   agent.mon.ap_port  →  coverage.analysis_export
// ============================================================

class IdIeRegister_env extends uvm_env;

    `uvm_component_utils(IdIeRegister_env)

    IdIeRegister_agent       agt;
    IdIeRegister_scoreboard  sbd;
    IdIeRegister_coverage    cov;

    function new(string name = "IdIeRegister_env",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // ─────────────────────────────────────────────────────────
    // BUILD PHASE
    // ─────────────────────────────────────────────────────────
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agt = IdIeRegister_agent      ::type_id::create("agt", this);
        sbd = IdIeRegister_scoreboard ::type_id::create("sbd", this);
        cov = IdIeRegister_coverage   ::type_id::create("cov", this);
        `uvm_info("IDIE_ENV",
            "Env: agent + scoreboard + coverage created", UVM_HIGH)
    endfunction

    // ─────────────────────────────────────────────────────────
    // CONNECT PHASE
    // ─────────────────────────────────────────────────────────
    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        // Monitor → Scoreboard
        agt.mon.ap_port.connect(sbd.ap_imp);
        // Monitor → Coverage (uvm_subscriber has analysis_export)
        agt.mon.ap_port.connect(cov.analysis_export);
        `uvm_info("IDIE_ENV",
            "Env: mon.ap_port → sbd and → cov connected", UVM_HIGH)
    endfunction

endclass : IdIeRegister_env

`endif // IDIEREGSITER_ENV_SV
