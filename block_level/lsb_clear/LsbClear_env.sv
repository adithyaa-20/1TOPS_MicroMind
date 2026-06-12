`ifndef LSBCLEAR_ENV_SV
`define LSBCLEAR_ENV_SV

class LsbClear_env #(parameter WIDTH = 32) extends uvm_env;
    `uvm_component_param_utils(LsbClear_env #(WIDTH))

    LsbClear_agent      #(WIDTH) agent;
    LsbClear_scoreboard #(WIDTH) sb;
    LsbClear_coverage   #(WIDTH) cov;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agent = LsbClear_agent      #(WIDTH)::type_id::create("agent", this);
        sb    = LsbClear_scoreboard #(WIDTH)::type_id::create("sb",    this);
        cov   = LsbClear_coverage   #(WIDTH)::type_id::create("cov",   this);
    endfunction

    function void connect_phase(uvm_phase phase);
        agent.ap.connect(sb.analysis_export);
        agent.ap.connect(cov.analysis_export);
    endfunction
endclass

`endif
