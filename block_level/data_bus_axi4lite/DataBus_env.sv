//=============================================================
// DataBus_env.sv
//=============================================================

`ifndef DATABUS_ENV_SV
`define DATABUS_ENV_SV

class DataBus_env extends uvm_env;

    `uvm_component_utils(DataBus_env)

    DataBus_agent      agent;
    DataBus_scoreboard scoreboard;
    DataBus_coverage   coverage;

    function new(string name = "DataBus_env", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agent      = DataBus_agent::type_id::create("agent", this);
        scoreboard = DataBus_scoreboard::type_id::create("scoreboard", this);
        coverage   = DataBus_coverage::type_id::create("coverage", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        agent.monitor.ap.connect(scoreboard.item_export);
        agent.monitor.ap.connect(coverage.analysis_export);
    endfunction

endclass

`endif // DATABUS_ENV_SV
