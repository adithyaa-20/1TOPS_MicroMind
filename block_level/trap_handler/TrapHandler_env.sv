// ============================================================
// TrapHandler_env.sv — UVM Environment
// ============================================================

class TrapHandler_env extends uvm_env;

    `uvm_component_utils(TrapHandler_env)

    TrapHandler_agent      agent;
    TrapHandler_scoreboard scoreboard;
    TrapHandler_coverage   coverage;

    function new(string name = "TrapHandler_env", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agent      = TrapHandler_agent::type_id::create("agent", this);
        scoreboard = TrapHandler_scoreboard::type_id::create("scoreboard", this);
        coverage   = TrapHandler_coverage::type_id::create("coverage", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        agent.ap.connect(scoreboard.analysis_export);
        agent.ap.connect(coverage.analysis_export);
    endfunction

endclass : TrapHandler_env
