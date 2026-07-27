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

        vsqr.req_sqr = req_agt.sqr;
        vsqr.axi_sqr = axi_agt.sqr;
    endfunction

endclass

`endif
