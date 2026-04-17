`ifndef RISCV_BASE_ENV_SV
`define RISCV_BASE_ENV_SV

// ============================================================
// FILE    : riscv_base_env.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// PURPOSE : Base environment — contains agent + scoreboard
//           + coverage. Connections identical for ALL blocks
//           Only the component types change via parameters
//
// CONNECTIONS made here:
//   agent.mon.ap_port ──► scoreboard.ap_imp
//   agent.mon.ap_port ──► coverage.analysis_export
// ============================================================

class riscv_base_env #(
    type REQ = riscv_base_seq_item,
    type AGT = riscv_base_agent      #(riscv_base_seq_item),
    type SBD = riscv_base_scoreboard #(riscv_base_seq_item),
    type COV = riscv_base_coverage   #(riscv_base_seq_item)
) extends uvm_env;

    // Sub-component handles
    AGT agt;
    SBD sbd;
    COV cov;

    `uvm_component_param_utils(riscv_base_env #(REQ, AGT, SBD, COV))

    // ─────────────────────────────────────────────────────────
    // CONSTRUCTOR
    // ─────────────────────────────────────────────────────────
    function new(string name = "riscv_base_env",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // ─────────────────────────────────────────────────────────
    // BUILD PHASE — create agent, scoreboard, coverage
    // ─────────────────────────────────────────────────────────
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        agt = AGT::type_id::create("agt", this);
        sbd = SBD::type_id::create("sbd", this);
        cov = COV::type_id::create("cov", this);

        `uvm_info("BASE_ENV",
            $sformatf("Env %s: agt+sbd+cov created",
            get_full_name()), UVM_HIGH)
    endfunction

    // ─────────────────────────────────────────────────────────
    // CONNECT PHASE — wire monitor to scoreboard and coverage
    // Two connections — both identical for ALL 20 envs
    //
    // One monitor write() simultaneously reaches:
    //   → scoreboard for checking
    //   → coverage for sampling
    // ─────────────────────────────────────────────────────────
    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);

        // Connection 1: monitor → scoreboard
        agt.mon.ap_port.connect(sbd.ap_imp);

        // Connection 2: monitor → coverage
        // uvm_subscriber has analysis_export built-in
        agt.mon.ap_port.connect(cov.analysis_export);

        `uvm_info("BASE_ENV",
            $sformatf("Env %s: mon→sbd and mon→cov connected",
            get_full_name()), UVM_HIGH)
    endfunction

endclass

`endif // RISCV_BASE_ENV_SV
