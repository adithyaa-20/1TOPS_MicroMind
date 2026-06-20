// ============================================================
// muldiv_driver.sv — UVM Driver for MulDivUnit
// ============================================================
`ifndef MULDIV_DRIVER_SV
`define MULDIV_DRIVER_SV

class muldiv_driver extends uvm_driver #(muldiv_seq_item);

    `uvm_component_utils(muldiv_driver)

    // Virtual interface handle
    virtual muldiv_if.DRV_MP vif;

    function new(string name = "muldiv_driver", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db #(virtual muldiv_if)::get(this, "", "muldiv_vif", vif))
            `uvm_fatal("NO_VIF", "muldiv_driver: muldiv_vif not found in config_db")
    endfunction

    task run_phase(uvm_phase phase);
        init_signals();
        forever begin
            muldiv_seq_item tx;
            seq_item_port.get_next_item(tx);
            drive_tx(tx);
            seq_item_port.item_done();
        end
    endtask

    // --------------------------------------------------------
    // init_signals — Assert reset, idle all inputs
    // --------------------------------------------------------
    task init_signals();
        vif.drv_cb.rst_n    <= 1'b1;   // Assert active-high reset
        vif.drv_cb.alu_ctrl <= 6'd0;
        vif.drv_cb.rd_1     <= 32'd0;
        vif.drv_cb.rd_2     <= 32'd0;
        repeat(3) @(vif.drv_cb);
        vif.drv_cb.rst_n    <= 1'b0;   // Release reset
        @(vif.drv_cb);
        `uvm_info("DRV", "Reset released — driver ready", UVM_MEDIUM)
    endtask

    // --------------------------------------------------------
    // drive_tx — Drive one transaction onto the interface
    // --------------------------------------------------------
    task drive_tx(muldiv_seq_item tx);
        // Wait until DUT is not busy (pipeline respects md_busy)
        while (vif.drv_cb.md_busy === 1'b1)
            @(vif.drv_cb);

        if (tx.do_reset) begin
            drive_with_midop_reset(tx);
            return;
        end

        // Issue the operation for one clock cycle
        @(vif.drv_cb);
        vif.drv_cb.alu_ctrl <= tx.alu_ctrl;
        vif.drv_cb.rd_1     <= tx.rd_1;
        vif.drv_cb.rd_2     <= tx.rd_2;

        // Hold for one cycle then idle alu_ctrl to prevent re-triggering
        @(vif.drv_cb);
        vif.drv_cb.alu_ctrl <= 6'd0;

        // For special cases, result is available next cycle — no polling needed.
        // For normal ops, wait for md_busy to deassert (scoreboard handles checking).
        // The sequencer/test sequences call wait_for_completion if needed.
    endtask

    // --------------------------------------------------------
    // Drive with midway reset injection (for TC19/TC20)
    // --------------------------------------------------------
    task drive_with_midop_reset(muldiv_seq_item tx);
        int unsigned cyc;

        @(vif.drv_cb);
        vif.drv_cb.alu_ctrl <= tx.alu_ctrl;
        vif.drv_cb.rd_1     <= tx.rd_1;
        vif.drv_cb.rd_2     <= tx.rd_2;

        @(vif.drv_cb);
        vif.drv_cb.alu_ctrl <= 6'd0;

        // Wait for reset injection point
        cyc = 0;
        while (cyc < tx.reset_at_cycle) begin
            @(vif.drv_cb);
            cyc++;
        end

        // Assert reset
        `uvm_info("DRV", $sformatf("Injecting reset at cycle %0d of operation", cyc), UVM_MEDIUM)
        vif.drv_cb.rst_n <= 1'b1;
        @(vif.drv_cb);
        vif.drv_cb.rst_n <= 1'b0;
        @(vif.drv_cb);
    endtask

endclass : muldiv_driver

`endif // MULDIV_DRIVER_SV
