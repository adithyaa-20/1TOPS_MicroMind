`ifndef ALUUNIT_AGENT_SV
`define ALUUNIT_AGENT_SV

class AluUnit_agent extends uvm_agent;
    `uvm_component_utils(AluUnit_agent)

    // ─── Sub-components ──────────────────────────────────────────────────────
    AluUnit_driver     drv;
    AluUnit_monitor    mon;
    AluUnit_sequencer  seqr;

    // ─── Analysis port (forwarded from monitor) ──────────────────────────────
    uvm_analysis_port #(AluUnit_seq_item) ap;

    function new(string name = "AluUnit_agent", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap = new("ap", this);
        mon = AluUnit_monitor::type_id::create("mon", this);

        if (get_is_active() == UVM_ACTIVE) begin
            drv  = AluUnit_driver::type_id::create("drv", this);
            seqr = AluUnit_sequencer::type_id::create("seqr", this);
        end
    endfunction

    function void connect_phase(uvm_phase phase);
        mon.ap.connect(ap);
        if (get_is_active() == UVM_ACTIVE)
            drv.seq_item_port.connect(seqr.seq_item_export);
    endfunction

endclass

`endif // ALUUNIT_AGENT_SV
