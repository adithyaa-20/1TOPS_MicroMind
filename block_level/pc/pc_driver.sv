`ifndef PC_DRIVER_SV
`define PC_DRIVER_SV

// ============================================================
// FILE    : pc_driver.sv
// PURPOSE : PC block driver — extends riscv_base_driver
//           FIX: Removed output sampling from drive_tx().
//                Monitor owns all output sampling.
// ============================================================

class pc_driver extends riscv_base_driver #(pc_seq_item);

    virtual pc_if vif;

    `uvm_component_utils(pc_driver)

    function new(string name="pc_driver", uvm_component parent=null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db #(virtual pc_if)::get(this,"","vif",vif))
            `uvm_fatal("PC_DRV","Cannot get virtual interface from config_db")
    endfunction

    // ── INIT SIGNALS — Drive reset immediately at time 0 ────
    virtual task init_signals();
        vif.rst           <= 1'b1;
        vif.pc_freeze     <= 1'b0;
        vif.buffer_full   <= 1'b0;
        vif.pc_src        <= 3'b000;
        vif.mret_pc       <= 32'h0;
        vif.trap_pc       <= 32'h0;
        vif.pc_target     <= 32'h0;
        vif.jalr_pc       <= 32'h0;
        repeat(5) @(vif.drv_cb);         // Let RTL settle
        vif.drv_cb.rst    <= 1'b0;       // De-assert reset
        `uvm_info("PC_DRV","Interface initialised-reset complete",UVM_LOW)
    endtask

    // ── DRIVE_TX — Drive inputs only; monitor owns sampling ─
    virtual task drive_tx(pc_seq_item tx);
        @(vif.drv_cb);                          // Sync to clock edge
        vif.drv_cb.rst         <= tx.rst_in;
        vif.drv_cb.pc_freeze   <= tx.pc_freeze_in;
        vif.drv_cb.buffer_full <= tx.buf_full_in;
        vif.drv_cb.pc_src      <= tx.pc_src_in;
        vif.drv_cb.mret_pc     <= tx.mret_pc_in;
        vif.drv_cb.trap_pc     <= tx.trap_pc_in;
        vif.drv_cb.pc_target   <= tx.pc_target_in;
        vif.drv_cb.jalr_pc     <= tx.jalr_pc_in;
        // FIX: Output sampling removed from here.
        // The monitor's sample_signals() waits a second clock
        // edge to capture the DUT's registered response.
    endtask

endclass

`endif
