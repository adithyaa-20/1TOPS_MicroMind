`ifndef PC_DRIVER_SV
`define PC_DRIVER_SV

class Pc_driver extends uvm_driver #(Pc_seq_item);

    `uvm_component_utils(Pc_driver)

    virtual Pc_if.DRIVER vif;

    function new(string name = "Pc_driver", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual Pc_if.DRIVER)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "Virtual interface not set for driver")
    endfunction

    task run_phase(uvm_phase phase);
        // Hold reset for a couple of cycles before the sequencer starts driving
        reset_dut();
        forever begin
            Pc_seq_item req;
            seq_item_port.get_next_item(req);
            drive_item(req);
            seq_item_port.item_done();
        end
    endtask

    task reset_dut();
        vif.drv_cb.rst_n       <= 1'b0;
        vif.drv_cb.pc_src      <= `PC_NEXT_IN;
        vif.drv_cb.pc_freeze   <= 1'b0;
        vif.drv_cb.buffer_full <= 1'b0;
        vif.drv_cb.pc_target   <= '0;
        vif.drv_cb.jalr_pc     <= '0;
        vif.drv_cb.mret_pc     <= '0;
        vif.drv_cb.trap_pc     <= '0;
        repeat (3) @(vif.drv_cb);
        vif.drv_cb.rst_n <= 1'b1;
        @(vif.drv_cb);
    endtask

    task drive_item(Pc_seq_item req);
        vif.drv_cb.rst_n       <= req.rst_n;
        vif.drv_cb.pc_src      <= req.pc_src;
        vif.drv_cb.pc_freeze   <= req.pc_freeze;
        vif.drv_cb.buffer_full <= req.buffer_full;
        vif.drv_cb.pc_target   <= req.pc_target;
        vif.drv_cb.jalr_pc     <= req.jalr_pc;
        vif.drv_cb.mret_pc     <= req.mret_pc;
        vif.drv_cb.trap_pc     <= req.trap_pc;
        @(vif.drv_cb);
    endtask

endclass

`endif
