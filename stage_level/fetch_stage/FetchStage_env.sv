//=============================================================
// FetchStage_env.sv
//=============================================================
`ifndef FETCHSTAGE_ENV_SV
`define FETCHSTAGE_ENV_SV

class FetchStage_env extends uvm_env;

  `uvm_component_utils(FetchStage_env)

  FetchStage_agent      agent;
  FetchStage_scoreboard scoreboard;
  FetchStage_coverage   coverage;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    agent      = FetchStage_agent::type_id::create("agent", this);
    scoreboard = FetchStage_scoreboard::type_id::create("scoreboard", this);
    coverage   = FetchStage_coverage::type_id::create("coverage", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    agent.monitor.ap.connect(scoreboard.ap_imp);
    agent.monitor.ap.connect(coverage.analysis_export);
  endfunction

endclass : FetchStage_env

`endif
