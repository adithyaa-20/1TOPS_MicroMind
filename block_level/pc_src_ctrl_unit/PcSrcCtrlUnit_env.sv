`ifndef PCSRCCTRLUNIT_ENV_SV
`define PCSRCCTRLUNIT_ENV_SV

class PcSrcCtrlUnit_env extends uvm_env;
    `uvm_component_utils(PcSrcCtrlUnit_env)

    PcSrcCtrlUnit_agent      agent;
    PcSrcCtrlUnit_scoreboard scoreboard;
    PcSrcCtrlUnit_coverage   coverage;

    function new(string name = "PcSrcCtrlUnit_env", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agent      = PcSrcCtrlUnit_agent::type_id::create("agent", this);
        scoreboard = PcSrcCtrlUnit_scoreboard::type_id::create("scoreboard", this);
        coverage   = PcSrcCtrlUnit_coverage::type_id::create("coverage", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        agent.ap.connect(scoreboard.analysis_export);
        agent.ap.connect(coverage.analysis_export);
    endfunction

endclass

`endif
