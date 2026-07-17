//==========================================================================
// decode_stage_env.sv
// Instantiates: 1 new active decode_stage_agent (stage boundary) +
// 4 reused block agents (all passive, observing internal signals only).
//==========================================================================
class decode_stage_env extends uvm_env;
    `uvm_component_utils(decode_stage_env)

    // new stage-boundary agent - ACTIVE
    decode_stage_agent          ds_agent;

    // reused block-level agents - all PASSIVE
    // NOTE: control_unit uses short-prefixed class names (cu_*), unlike
    // the other 3 blocks where class name == file name. Confirmed via
    // grep against actual source.
    InstructionDecoder_agent    id_agent;
    cu_agent                    cu_agt;
    RegisterFile_agent          rf_agent;
    extend_unit_agent           eu_agent;

    decode_stage_scoreboard     sb;
    decode_stage_coverage       cov;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        uvm_config_db#(uvm_active_passive_enum)::set(this, "ds_agent", "is_active", UVM_ACTIVE);
        uvm_config_db#(uvm_active_passive_enum)::set(this, "id_agent", "is_active", UVM_PASSIVE);
        uvm_config_db#(uvm_active_passive_enum)::set(this, "cu_agt",   "is_active", UVM_PASSIVE);
        uvm_config_db#(uvm_active_passive_enum)::set(this, "rf_agent", "is_active", UVM_PASSIVE);
        uvm_config_db#(uvm_active_passive_enum)::set(this, "eu_agent", "is_active", UVM_PASSIVE);

        ds_agent = decode_stage_agent::type_id::create("ds_agent", this);
        id_agent = InstructionDecoder_agent::type_id::create("id_agent", this);
        cu_agt   = cu_agent::type_id::create("cu_agt", this);
        rf_agent = RegisterFile_agent::type_id::create("rf_agent", this);
        eu_agent = extend_unit_agent::type_id::create("eu_agent", this);

        sb  = decode_stage_scoreboard::type_id::create("sb", this);
        cov = decode_stage_coverage::type_id::create("cov", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);

        // only the stage-boundary monitor feeds the stage scoreboard/coverage -
        // block monitors stay available for block-level covergroups internally,
        // but do not need a connection here unless your reference model needs
        // to cross-check an individual block's internal signal directly.
        ds_agent.mon.ap.connect(sb.item_export);
        ds_agent.mon.ap.connect(cov.analysis_export);
    endfunction

endclass : decode_stage_env
