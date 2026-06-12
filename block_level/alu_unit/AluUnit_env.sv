`ifndef ALUUNIT_ENV_SV
`define ALUUNIT_ENV_SV

class AluUnit_env extends uvm_env;
    `uvm_component_utils(AluUnit_env)

    AluUnit_agent      agent;
    AluUnit_scoreboard scoreboard;
    AluUnit_coverage   coverage;

    function new(string name = "AluUnit_env", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agent      = AluUnit_agent::type_id::create("agent", this);
        scoreboard = AluUnit_scoreboard::type_id::create("scoreboard", this);
        coverage   = AluUnit_coverage::type_id::create("coverage", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        agent.ap.connect(scoreboard.analysis_export);
        agent.ap.connect(coverage.analysis_export);
    endfunction

endclass

`endif // ALUUNIT_ENV_SV
