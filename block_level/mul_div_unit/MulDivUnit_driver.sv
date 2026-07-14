`ifndef MULDIVUNIT_DRIVER_SV
`define MULDIVUNIT_DRIVER_SV

class MulDivUnit_driver extends uvm_driver #(MulDivUnit_seq_item);
    `uvm_component_utils(MulDivUnit_driver)

    virtual MulDivUnit_if vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db #(virtual MulDivUnit_if)::get(this, "", "vif", vif))
            `uvm_fatal("DRIVER", "No virtual interface found in config_db")
    endfunction

    task init_signals();
        vif.driver_cb.rst_n    <= 1'b0;
        vif.driver_cb.alu_ctrl <= '0;
        vif.driver_cb.rd_1     <= '0;
        vif.driver_cb.rd_2     <= '0;
        @(vif.driver_cb);
        @(vif.driver_cb);
        vif.driver_cb.rst_n    <= 1'b1;
        @(vif.driver_cb);
    endtask

    task run_phase(uvm_phase phase);
        MulDivUnit_seq_item item;
        init_signals();
        forever begin
            seq_item_port.get_next_item(item);
            drive_item(item);
            seq_item_port.item_done();
        end
    endtask

    task drive_item(MulDivUnit_seq_item item);
        int timeout;

        // ── RESET ITEM ────────────────────────────────────────────
        if (item.rst_n == 1'b0) begin
            // Drive reset immediately without waiting — hits C_rst_busy
            vif.driver_cb.rst_n    <= 1'b0;
            vif.driver_cb.alu_ctrl <= '0;
            vif.driver_cb.rd_1     <= '0;
            vif.driver_cb.rd_2     <= '0;
            @(vif.driver_cb);
            vif.driver_cb.rst_n    <= 1'b1;
            @(vif.driver_cb);
            return;
        end

        // ── WAIT FOR DUT TO BE FREE ───────────────────────────────
        timeout = 0;
        while (vif.driver_cb.md_busy === 1'b1) begin
            @(vif.driver_cb);
            if (timeout++ > 64)
                `uvm_fatal("DRIVER", "md_busy pre-issue timeout")
        end

        // ── DRIVE INPUTS ──────────────────────────────────────────
        @(vif.driver_cb);
        vif.driver_cb.rst_n    <= 1'b1;
        vif.driver_cb.alu_ctrl <= item.alu_ctrl;
        vif.driver_cb.rd_1     <= item.rd_1;
        vif.driver_cb.rd_2     <= item.rd_2;

        // ── WAIT ONE CLOCK so DUT latches inputs ──────────────────
        @(vif.driver_cb);

        // ── DO NOT WAIT FOR COMPLETION HERE ───────────────────────
        // Pre-issue wait on next item handles synchronization.
        // This allows reset item sent immediately after a normal op
        // to land while md_busy is still 1 → hits C_rst_busy.

        // ── DE-ASSERT INPUTS ──────────────────────────────────────
        vif.driver_cb.alu_ctrl <= '0;
        vif.driver_cb.rd_1     <= '0;
        vif.driver_cb.rd_2     <= '0;
        @(vif.driver_cb);
        @(vif.driver_cb);   // idle cycle for A04

    endtask

endclass
`endif
