//==========================================================================
// decode_stage_driver.sv
//==========================================================================
class decode_stage_driver extends uvm_driver #(decode_stage_seq_item);
    `uvm_component_utils(decode_stage_driver)

    virtual decode_stage_if.DRIVER vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual decode_stage_if.DRIVER)::get(this, "", "vif", vif))
            `uvm_fatal("DRV", "virtual interface (decode_stage_if.DRIVER) not set")
    endfunction

    task run_phase(uvm_phase phase);
        // hold known state during reset
        vif.drv_cb.instr_out     <= '0;
        vif.drv_cb.result_ex     <= '0;
        vif.drv_cb.reg_wr_ie     <= 1'b0;
        vif.drv_cb.reg_wr_commit <= 1'b0;
        vif.drv_cb.rd_ie         <= '0;
        wait (vif.rst_n === 1'b1);

        forever begin
            seq_item_port.get_next_item(req);
            drive_transaction(req);
            seq_item_port.item_done();
        end
    endtask

    task drive_transaction(decode_stage_seq_item req);
        @(vif.drv_cb);
        vif.drv_cb.instr_out     <= req.instr_out;
        vif.drv_cb.result_ex     <= req.result_ex;
        vif.drv_cb.reg_wr_ie     <= req.reg_wr_ie;
        vif.drv_cb.reg_wr_commit <= req.reg_wr_commit;
        vif.drv_cb.rd_ie         <= req.rd_ie;
    endtask

endclass : decode_stage_driver
