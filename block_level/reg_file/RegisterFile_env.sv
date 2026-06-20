//-----------------------------------------------------------------------
// RegisterFile_env.sv
//-----------------------------------------------------------------------
class RegisterFile_env extends uvm_env;
    `uvm_component_utils(RegisterFile_env)

    RegisterFile_agent      agent;
    RegisterFile_scoreboard scoreboard;
    RegisterFile_coverage   coverage;

    function new(string name = "RegisterFile_env", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agent      = RegisterFile_agent::type_id::create("agent", this);
        scoreboard = RegisterFile_scoreboard::type_id::create("scoreboard", this);
        coverage   = RegisterFile_coverage::type_id::create("coverage", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        agent.monitor.ap.connect(scoreboard.ap_imp);
        agent.monitor.ap.connect(coverage.analysis_export);
    endfunction

endclass
