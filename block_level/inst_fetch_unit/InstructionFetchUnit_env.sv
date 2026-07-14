//=============================================================================
// InstructionFetchUnit_env.sv
//=============================================================================
`ifndef INSTRUCTIONFETCHUNIT_ENV_SV
`define INSTRUCTIONFETCHUNIT_ENV_SV

class InstructionFetchUnit_env extends uvm_env;

  `uvm_component_utils(InstructionFetchUnit_env)

  InstructionFetchUnit_agent      agent;
  InstructionFetchUnit_scoreboard scoreboard;
  InstructionFetchUnit_coverage   coverage;

  function new(string name = "InstructionFetchUnit_env", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    agent      = InstructionFetchUnit_agent::type_id::create("agent", this);
    scoreboard = InstructionFetchUnit_scoreboard::type_id::create("scoreboard", this);
    coverage   = InstructionFetchUnit_coverage::type_id::create("coverage", this);
    agent.set_report_id_action_hier("ALL", UVM_DISPLAY | UVM_LOG);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    agent.monitor.ap.connect(scoreboard.analysis_export);
    agent.monitor.ap.connect(coverage.analysis_export);
  endfunction

endclass

`endif
