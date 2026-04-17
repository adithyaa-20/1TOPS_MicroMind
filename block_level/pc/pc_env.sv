`ifndef PC_ENV_SV
`define PC_ENV_SV

// ============================================================
// FILE    : pc_env.sv
// PROJECT : RISC-V RV32IM — PC Block UVM Testbench
// PURPOSE : PC Environment — top-level verification container
//
// HIERARCHY INSIDE ENV:
//   pc_env
//     ├── pc_agent      (agt) ── sqr + drv + mon inside
//     ├── pc_scoreboard (sbd) ── golden model + checker
//     └── pc_coverage   (cov) ── CG01 to CG04
//
// CONNECTIONS MADE HERE:
//   agt.mon.ap_port ──► sbd.ap_imp           (checking)
//   agt.mon.ap_port ──► cov.analysis_export  (coverage)
//
// NOTE:
//   sqr, drv, mon are NOT instantiated here directly
//   They live INSIDE pc_agent and are accessed as:
//   env.agt.sqr   env.agt.drv   env.agt.mon
// ============================================================

class pc_env extends uvm_env;

    // ── Sub-component handles ────────────────────────────────
    pc_agent      agt;   // sqr + drv + mon live inside agent
    pc_scoreboard sbd;   // reference model + pass/fail check
    pc_coverage   cov;   // functional coverage CG01-CG04

    `uvm_component_utils(pc_env)

    // ── Constructor ──────────────────────────────────────────
    function new(string name = "pc_env",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // ── BUILD PHASE ──────────────────────────────────────────
    // Create agent, scoreboard, coverage using factory
    // Order does not matter in build_phase — UVM handles it
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        agt = pc_agent::type_id::create("agt",      this);
        sbd = pc_scoreboard::type_id::create("sbd", this);
        cov = pc_coverage::type_id::create("cov",   this);

        `uvm_info("PC_ENV",
            $sformatf("Env [%s] — agt + sbd + cov created",
            get_full_name()), UVM_HIGH)
    endfunction

    // ── CONNECT PHASE ────────────────────────────────────────
    // Wire monitor analysis port to scoreboard AND coverage
    //
    //  agt.mon.ap_port.write(tx)
    //       │
    //       ├──► sbd.ap_imp           — triggers write() in sbd
    //       └──► cov.analysis_export  — triggers write() in cov
    //
    // Both sbd and cov receive the SAME tx simultaneously
    // uvm_subscriber provides analysis_export automatically
    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);

        // Connection 1 — monitor to scoreboard
        agt.mon.ap_port.connect(sbd.ap_imp);

        // Connection 2 — monitor to coverage
        agt.mon.ap_port.connect(cov.analysis_export);

        `uvm_info("PC_ENV",
            $sformatf("Env [%s] — mon->sbd and mon->cov connected",
            get_full_name()), UVM_HIGH)
    endfunction

endclass

`endif // PC_ENV_SV
