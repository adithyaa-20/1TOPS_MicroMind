//==========================================================================
// decode_stage_agent.sv
// Only agent that is UVM_ACTIVE at stage level - drives DecodeStage's
// own primary inputs (instr_out/result_ex/reg_wr_ie/rd_ie) and observes
// its own primary outputs. All 4 block agents (id/cu/rf/eu) stay PASSIVE,
// configured in decode_stage_env.sv.
//==========================================================================
class decode_stage_agent extends uvm_agent;
    `uvm_component_utils(decode_stage_agent)

    decode_stage_driver    drv;
    decode_stage_sequencer sqr;
    decode_stage_monitor   mon;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        mon = decode_stage_monitor::type_id::create("mon", this);
        if (is_active == UVM_ACTIVE) begin
            drv = decode_stage_driver::type_id::create("drv", this);
            sqr = decode_stage_sequencer::type_id::create("sqr", this);
        end
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        if (is_active == UVM_ACTIVE)
            drv.seq_item_port.connect(sqr.seq_item_export);
    endfunction

endclass : decode_stage_agent
