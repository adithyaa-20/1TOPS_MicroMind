`ifndef PC_ENV_SV
`define PC_ENV_SV

class Pc_env extends uvm_env;

    `uvm_component_utils(Pc_env)

    Pc_agent      agent;
    Pc_scoreboard scoreboard;
    Pc_coverage   coverage;

    function new(string name = "Pc_env", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agent      = Pc_agent::type_id::create("agent", this);
        scoreboard = Pc_scoreboard::type_id::create("scoreboard", this);
        coverage   = Pc_coverage::type_id::create("coverage", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        agent.monitor.ap.connect(scoreboard.ap_imp);
        agent.monitor.ap.connect(coverage.analysis_export);
    endfunction

endclass

`endif
