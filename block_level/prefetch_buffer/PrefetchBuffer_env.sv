//------------------------------------------------------------------------
// PrefetchBuffer_env.sv
// UVM environment: instantiates both agents, the monitor, the scoreboard,
// the coverage collector, and the virtual sequencer.
//------------------------------------------------------------------------
class PrefetchBuffer_env extends uvm_env;

    `uvm_component_utils(PrefetchBuffer_env)

    PrefetchBuffer_fetch_agent   fetch_agent;
    PrefetchBuffer_decode_agent  decode_agent;
    PrefetchBuffer_monitor       monitor;
    PrefetchBuffer_scoreboard    scoreboard;
    PrefetchBuffer_coverage      coverage;
    PrefetchBuffer_vseqr         vseqr;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        fetch_agent  = PrefetchBuffer_fetch_agent::type_id::create("fetch_agent", this);
        decode_agent = PrefetchBuffer_decode_agent::type_id::create("decode_agent", this);
        monitor      = PrefetchBuffer_monitor::type_id::create("monitor", this);
        scoreboard   = PrefetchBuffer_scoreboard::type_id::create("scoreboard", this);
        coverage     = PrefetchBuffer_coverage::type_id::create("coverage", this);
        vseqr        = PrefetchBuffer_vseqr::type_id::create("vseqr", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        monitor.sb_ap.connect(scoreboard.sb_imp);
        monitor.cov_ap.connect(coverage.analysis_export);
        vseqr.fetch_sqr  = fetch_agent.sqr;
        vseqr.decode_sqr = decode_agent.sqr;
    endfunction

endclass : PrefetchBuffer_env
