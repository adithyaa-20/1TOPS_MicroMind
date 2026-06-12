`ifndef LSBCLEAR_AGENT_SV
`define LSBCLEAR_AGENT_SV

class LsbClear_agent #(parameter WIDTH = 32) extends uvm_agent;
    `uvm_component_param_utils(LsbClear_agent #(WIDTH))

    LsbClear_sequencer #(WIDTH) seqr;
    LsbClear_driver    #(WIDTH) drv;
    LsbClear_monitor   #(WIDTH) mon;

    uvm_analysis_port #(LsbClear_seq_item #(WIDTH)) ap;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap   = new("ap", this);
        mon  = LsbClear_monitor   #(WIDTH)::type_id::create("mon",  this);
        if (get_is_active() == UVM_ACTIVE) begin
            seqr = LsbClear_sequencer #(WIDTH)::type_id::create("seqr", this);
            drv  = LsbClear_driver    #(WIDTH)::type_id::create("drv",  this);
        end
    endfunction

    function void connect_phase(uvm_phase phase);
        mon.ap.connect(ap);
        if (get_is_active() == UVM_ACTIVE)
            drv.seq_item_port.connect(seqr.seq_item_export);
    endfunction
endclass

`endif
