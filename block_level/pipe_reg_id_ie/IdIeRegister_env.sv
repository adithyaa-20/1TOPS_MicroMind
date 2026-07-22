`ifndef IDIEREGISTER_ENV_SV
`define IDIEREGISTER_ENV_SV

class IdIeRegister_env extends uvm_env;

    `uvm_component_utils(IdIeRegister_env)

    IdIeRegister_agent      agent;
    IdIeRegister_scoreboard scoreboard;
    IdIeRegister_coverage   coverage;

    function new(string name = "IdIeRegister_env", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agent      = IdIeRegister_agent::type_id::create("agent", this);
        scoreboard = IdIeRegister_scoreboard::type_id::create("scoreboard", this);
        coverage   = IdIeRegister_coverage::type_id::create("coverage", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        agent.monitor.ap.connect(scoreboard.ap_imp);
        agent.monitor.ap.connect(coverage.analysis_export);
    endfunction

endclass

`endif
