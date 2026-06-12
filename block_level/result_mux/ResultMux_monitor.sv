`ifndef RESULTMUX_MONITOR_SV
`define RESULTMUX_MONITOR_SV

class ResultMux_monitor extends uvm_monitor;
    `uvm_component_utils(ResultMux_monitor)

    virtual ResultMux_if vif;
    uvm_analysis_port #(ResultMux_seq_item) ap;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap = new("ap", this);
        if (!uvm_config_db #(virtual ResultMux_if)::get(this, "", "vif", vif))
            `uvm_fatal("NO_VIF", "ResultMux_monitor: no virtual interface found")
    endfunction

    task run_phase(uvm_phase phase);
        ResultMux_seq_item item;
        forever begin
            @(posedge vif.clk);
            #1; // sample after combinational settle
            item = ResultMux_seq_item::type_id::create("item");
            // Capture inputs
            item.alu_result    = vif.alu_result;
            item.rd_mem        = vif.rd_mem;
            item.pc_next       = vif.pc_next;
            item.pc_target     = vif.pc_target;
            item.imm_ex        = vif.imm_ex;
            item.md_result     = vif.md_result;
            item.csr_rdata     = vif.csr_rdata;
            item.result_src_ie = vif.result_src_ie;
            // Capture output
            item.result        = vif.result;
            ap.write(item);
        end
    endtask
endclass

`endif
