// =============================================================================
// CsrUnit_env.sv
// csr_env — instantiates all three agents, the monitor, scoreboard, and
// coverage collector; connects analysis ports (Section 3.1).
// =============================================================================

class csr_env extends uvm_env;
    `uvm_component_utils(csr_env)

    decode_agent  decode_agt;
    trap_agent    trap_agt;
    irq_agent     irq_agt;

    csr_monitor    monitor;
    csr_scoreboard scoreboard;
    csr_coverage   coverage;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        decode_agt = decode_agent::type_id::create("decode_agt", this);
        trap_agt   = trap_agent::type_id::create("trap_agt", this);
        irq_agt    = irq_agent::type_id::create("irq_agt", this);
        monitor    = csr_monitor::type_id::create("monitor", this);
        scoreboard = csr_scoreboard::type_id::create("scoreboard", this);
        coverage   = csr_coverage::type_id::create("coverage", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        monitor.sb_ap.connect(scoreboard.analysis_export);
        monitor.cov_ap.connect(coverage.analysis_export);
    endfunction

endclass : csr_env
