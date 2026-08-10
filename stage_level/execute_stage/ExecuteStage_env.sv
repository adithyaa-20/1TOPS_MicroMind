//=====================================================================
// ExecuteStage_env -- virtual sequencer (Section 3.1) + top-level
// environment (Agent 1 + Agent 2 + scoreboard + coverage).
//=====================================================================
class ex_vseqr extends uvm_sequencer;

    `uvm_component_utils(ex_vseqr)

    ex_sequencer     ex_sqr;
    ex_axi_sequencer axi_sqr;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

endclass : ex_vseqr


//=====================================================================
// ex_vseq -- base class for virtual sequences that drive both Agent 1
// and Agent 2 concurrently (e.g. sanity, and any test that needs the
// AXI responder running as a background process).
//=====================================================================
class ex_vseq_base extends uvm_sequence;

    `uvm_object_utils(ex_vseq_base)
    `uvm_declare_p_sequencer(ex_vseqr)

    function new(string name = "ex_vseq_base");
        super.new(name);
    endfunction

    // convenience: fire-and-forget the AXI background responder, then
    // run the given Agent-1 sequence to completion.
    task run_with_axi_bg(uvm_sequence axi_bg_seq, uvm_sequence ex_seq);
        fork
            axi_bg_seq.start(p_sequencer.axi_sqr);
        join_none
        ex_seq.start(p_sequencer.ex_sqr);
    endtask

endclass : ex_vseq_base

class ex_env extends uvm_env;

    `uvm_component_utils(ex_env)

    ex_agent      ex_agt;
    ex_axi_agent  axi_agt;
    ex_scoreboard sb;
    ex_coverage   cov;
    ex_vseqr      vseqr;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        ex_agt  = ex_agent::type_id::create("ex_agt", this);
        axi_agt = ex_axi_agent::type_id::create("axi_agt", this);
        sb      = ex_scoreboard::type_id::create("sb", this);
        cov     = ex_coverage::type_id::create("cov", this);
        vseqr   = ex_vseqr::type_id::create("vseqr", this);

        uvm_config_db#(uvm_active_passive_enum)::set(this, "ex_agt",  "is_active", UVM_ACTIVE);
        uvm_config_db#(uvm_active_passive_enum)::set(this, "axi_agt", "is_active", UVM_ACTIVE);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);

        ex_agt.mon.ap.connect(sb.in_export);
        ex_agt.mon.ap.connect(cov.analysis_export);

        axi_agt.drv.ap.connect(sb.axi_fifo.analysis_export);
        axi_agt.mon.ap.connect(sb.axi_cycle_fifo.analysis_export);

        vseqr.ex_sqr  = ex_agt.sqr;
        vseqr.axi_sqr = axi_agt.sqr;
    endfunction

endclass : ex_env

