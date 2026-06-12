`ifndef PCSRCCTRLUNIT_MONITOR_SV
`define PCSRCCTRLUNIT_MONITOR_SV

class PcSrcCtrlUnit_monitor extends uvm_monitor;
    `uvm_component_utils(PcSrcCtrlUnit_monitor)

    virtual PcSrcCtrlUnit_if vif;
    uvm_analysis_port #(PcSrcCtrlUnit_seq_item) ap;

    function new(string name = "PcSrcCtrlUnit_monitor", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap = new("ap", this);
        if (!uvm_config_db #(virtual PcSrcCtrlUnit_if)::get(this, "", "vif", vif))
            `uvm_fatal("NO_VIF", "PcSrcCtrlUnit_monitor: virtual interface not found")
    endfunction

    task run_phase(uvm_phase phase);
        PcSrcCtrlUnit_seq_item trans;
        forever begin
            @(vif.monitor_cb);
            trans = PcSrcCtrlUnit_seq_item::type_id::create("trans");
            trans.op_code_ie        = vif.monitor_cb.op_code_ie;
            trans.branch_taken      = vif.monitor_cb.branch_taken;
            trans.trap_taken        = vif.monitor_cb.trap_taken;
            trans.inst_decoder_mret = vif.monitor_cb.inst_decoder_mret;
            trans.pc_src            = vif.monitor_cb.pc_src;
            ap.write(trans);
        end
    endtask

endclass

`endif
