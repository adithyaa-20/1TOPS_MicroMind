// ============================================================
// muldiv_env.sv — UVM Environment for MulDivUnit
// ============================================================
`ifndef MULDIV_ENV_SV
`define MULDIV_ENV_SV

class muldiv_env extends uvm_env;

    `uvm_component_utils(muldiv_env)

    muldiv_agent      agent;
    muldiv_scoreboard sbd;
    muldiv_coverage   cov;

    function new(string name = "muldiv_env", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agent = muldiv_agent::type_id::create("agent", this);
        sbd   = muldiv_scoreboard::type_id::create("sbd",   this);
        cov   = muldiv_coverage::type_id::create("cov",   this);
    endfunction

    function void connect_phase(uvm_phase phase);
        // Wire monitor output to scoreboard and coverage
        agent.ap_port.connect(sbd.ap_imp);
        agent.ap_port.connect(cov.analysis_export);
    endfunction

endclass : muldiv_env

`endif // MULDIV_ENV_SV
