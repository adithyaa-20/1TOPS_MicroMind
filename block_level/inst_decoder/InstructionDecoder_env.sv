`ifndef INSTRUCTIONDECODER_ENV_SV
`define INSTRUCTIONDECODER_ENV_SV

class InstructionDecoder_env extends uvm_env;

    `uvm_component_utils(InstructionDecoder_env)

    InstructionDecoder_agent      agent;
    InstructionDecoder_scoreboard scoreboard;
    InstructionDecoder_coverage   coverage;

    function new(string name = "InstructionDecoder_env", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agent      = InstructionDecoder_agent::type_id::create("agent", this);
        scoreboard = InstructionDecoder_scoreboard::type_id::create("scoreboard", this);
        coverage   = InstructionDecoder_coverage::type_id::create("coverage", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        agent.monitor.item_collected_port.connect(scoreboard.item_collected_export);
        agent.monitor.item_collected_port.connect(coverage.analysis_export);
    endfunction

endclass

`endif
