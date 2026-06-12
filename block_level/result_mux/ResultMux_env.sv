`ifndef RESULTMUX_ENV_SV
`define RESULTMUX_ENV_SV

class ResultMux_env extends uvm_env;
    `uvm_component_utils(ResultMux_env)

    ResultMux_agent      agent;
    ResultMux_scoreboard scoreboard;
    ResultMux_coverage   coverage;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agent      = ResultMux_agent::type_id::create("agent", this);
        scoreboard = ResultMux_scoreboard::type_id::create("scoreboard", this);
        coverage   = ResultMux_coverage::type_id::create("coverage", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        agent.monitor.ap.connect(scoreboard.analysis_export);
        agent.monitor.ap.connect(coverage.analysis_export);
    endfunction
endclass

`endif
