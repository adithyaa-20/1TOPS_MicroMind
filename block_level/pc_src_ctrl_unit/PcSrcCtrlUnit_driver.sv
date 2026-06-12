`ifndef PCSRCCTRLUNIT_DRIVER_SV
`define PCSRCCTRLUNIT_DRIVER_SV

class PcSrcCtrlUnit_driver extends uvm_driver #(PcSrcCtrlUnit_seq_item);
    `uvm_component_utils(PcSrcCtrlUnit_driver)

    virtual PcSrcCtrlUnit_if vif;

    function new(string name = "PcSrcCtrlUnit_driver", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db #(virtual PcSrcCtrlUnit_if)::get(this, "", "vif", vif))
            `uvm_fatal("NO_VIF", "PcSrcCtrlUnit_driver: virtual interface not found")
    endfunction

    task run_phase(uvm_phase phase);
        PcSrcCtrlUnit_seq_item req;
        vif.driver_cb.op_code_ie        <= 7'b0;
        vif.driver_cb.branch_taken      <= 1'b0;
        vif.driver_cb.trap_taken        <= 1'b0;
        vif.driver_cb.inst_decoder_mret <= 1'b0;

        forever begin
            seq_item_port.get_next_item(req);
            @(vif.driver_cb);
            vif.driver_cb.op_code_ie        <= req.op_code_ie;
            vif.driver_cb.branch_taken      <= req.branch_taken;
            vif.driver_cb.trap_taken        <= req.trap_taken;
            vif.driver_cb.inst_decoder_mret <= req.inst_decoder_mret;
            @(vif.driver_cb);
            seq_item_port.item_done();
        end
    endtask

endclass

`endif
