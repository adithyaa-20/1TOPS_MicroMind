`ifndef DATABUS_AXI4LITE_ENV_SV
`define DATABUS_AXI4LITE_ENV_SV

class databus_env extends uvm_env;

    `uvm_component_utils(databus_env)

    req_agent          req_agt;
    axi_sd_agent       axi_agt;
    databus_scoreboard sb;
    databus_coverage   cov;
    databus_vsequencer vsqr;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        req_agt = req_agent::type_id::create("req_agt", this);
        axi_agt = axi_sd_agent::type_id::create("axi_agt", this);
        sb      = databus_scoreboard::type_id::create("sb", this);
        cov     = databus_coverage::type_id::create("cov", this);
        vsqr    = databus_vsequencer::type_id::create("vsqr", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);

        req_agt.mon.ap.connect(sb.req_export);
        axi_agt.mon.ap.connect(sb.axi_export);

        req_agt.mon.ap.connect(cov.req_imp);
        axi_agt.mon.ap.connect(cov.axi_imp);

        // FIX: axi_sd_agent no longer exposes a single shared "sqr" -
        // it was split into independent r_sqr/w_sqr (see axi_sd_agent
        // and databus_vsequencer for why: a single shared sequencer let
        // either driver channel steal the other's item depending on
        // scheduling order, permanently starving whichever channel lost
        // the race). databus_vsequencer was updated to match
        // (axi_r_sqr/axi_w_sqr) but this connect_phase was never
        // updated alongside it - it still referenced the old
        // "axi_agt.sqr" / "vsqr.axi_sqr" names, which no longer exist.
        // That left one of the two AXI driver channels permanently
        // unfed (whichever channel nothing ever wrote items into),
        // hanging any transaction on that channel forever and
        // preventing run_phase from ever cleanly completing.
        vsqr.req_sqr   = req_agt.sqr;
        vsqr.axi_r_sqr = axi_agt.r_sqr;
        vsqr.axi_w_sqr = axi_agt.w_sqr;
    endfunction

endclass

`endif
