`ifndef PC_MONITOR_SV
`define PC_MONITOR_SV

class Pc_monitor extends uvm_monitor;

    `uvm_component_utils(Pc_monitor)

    virtual Pc_if.MONITOR vif;
    uvm_analysis_port #(Pc_seq_item) ap;

    function new(string name = "Pc_monitor", uvm_component parent = null);
        super.new(name, parent);
        ap = new("ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual Pc_if.MONITOR)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "Virtual interface not set for monitor")
    endfunction

    task run_phase(uvm_phase phase);
        forever begin
            Pc_seq_item item;
            @(vif.mon_cb);
            item = Pc_seq_item::type_id::create("item");

            item.rst_n       = vif.mon_cb.rst_n;
            item.pc_src      = vif.mon_cb.pc_src;
            item.pc_freeze   = vif.mon_cb.pc_freeze;
            item.buffer_full = vif.mon_cb.buffer_full;
            item.pc_target   = vif.mon_cb.pc_target;
            item.jalr_pc     = vif.mon_cb.jalr_pc;
            item.mret_pc     = vif.mon_cb.mret_pc;
            item.trap_pc     = vif.mon_cb.trap_pc;
            item.pc_current  = vif.mon_cb.pc_current;
            item.pc_next_in  = vif.mon_cb.pc_next_in;

            ap.write(item);
        end
    endtask

endclass

`endif
