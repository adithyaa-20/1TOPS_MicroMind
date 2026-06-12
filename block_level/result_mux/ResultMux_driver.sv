`ifndef RESULTMUX_DRIVER_SV
`define RESULTMUX_DRIVER_SV

class ResultMux_driver extends uvm_driver #(ResultMux_seq_item);
    `uvm_component_utils(ResultMux_driver)

    virtual ResultMux_if vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db #(virtual ResultMux_if)::get(this, "", "vif", vif))
            `uvm_fatal("NO_VIF", "ResultMux_driver: no virtual interface found")
    endfunction

    task run_phase(uvm_phase phase);
        ResultMux_seq_item req;
        forever begin
            seq_item_port.get_next_item(req);
            drive(req);
            seq_item_port.item_done();
        end
    endtask

    task drive(ResultMux_seq_item req);
        @(posedge vif.clk);
        vif.alu_result    <= req.alu_result;
        vif.rd_mem        <= req.rd_mem;
        vif.pc_next       <= req.pc_next;
        vif.pc_target     <= req.pc_target;
        vif.imm_ex        <= req.imm_ex;
        vif.md_result     <= req.md_result;
        vif.csr_rdata     <= req.csr_rdata;
        vif.result_src_ie <= req.result_src_ie;
        #1; // let combinational output settle
    endtask
endclass

`endif
