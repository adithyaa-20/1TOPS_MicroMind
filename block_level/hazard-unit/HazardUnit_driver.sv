`ifndef HAZARD_DRIVER_SV
`define HAZARD_DRIVER_SV

// ============================================================
// FILE    : HazardUnit_driver.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// BLOCK   : Hazard Unit
// PURPOSE : Drives all 13 input signals to the HazardUnit DUT
//           each clock cycle.
//
//  Overrides:
//    run_phase() — main stimulus loop: get item, drive, wait
// ============================================================

`include "uvm_macros.svh"
import uvm_pkg::*;

class hazard_driver extends uvm_driver #(hazard_seq_item);

    `uvm_component_utils(hazard_driver)

    // Virtual interface handle — set in build_phase
    virtual hazard_if vif;

    // ─────────────────────────────────────────────────────────
    // CONSTRUCTOR
    // ─────────────────────────────────────────────────────────
    function new(string name = "hazard_driver",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // ─────────────────────────────────────────────────────────
    // BUILD PHASE — retrieve virtual interface from config_db
    // ─────────────────────────────────────────────────────────
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db #(virtual hazard_if)::get(
                this, "", "hazard_vif", vif))
            `uvm_fatal("HAZARD_DRV",
                "Virtual interface hazard_vif not found in config_db")
    endfunction

    // ─────────────────────────────────────────────────────────
    // RUN PHASE — drive idle defaults, then stimulus loop
    // ─────────────────────────────────────────────────────────
    virtual task run_phase(uvm_phase phase);
        hazard_seq_item tx;

        // Drive safe idle values at T=0
        init_signals();

        forever begin
            seq_item_port.get_next_item(tx);
            drive_tx(tx);
            seq_item_port.item_done();
        end
    endtask

    // ─────────────────────────────────────────────────────────
    // INIT_SIGNALS — safe idle values (all zero = no hazard)
    // ─────────────────────────────────────────────────────────
    virtual task init_signals();
        @(vif.drv_cb);
        vif.drv_cb.inst_19_15  <= 5'b0;
        vif.drv_cb.inst_24_20  <= 5'b0;
        vif.drv_cb.rd_ie       <= 5'b0;
        vif.drv_cb.stall_i     <= 1'b0;
        vif.drv_cb.stall_d     <= 1'b0;
        vif.drv_cb.reg_wr      <= 1'b0;
        vif.drv_cb.mem_r       <= 1'b0;
        vif.drv_cb.buffer_empty <= 1'b0;
        vif.drv_cb.use_rs1     <= 1'b0;
        vif.drv_cb.use_rs2     <= 1'b0;
        vif.drv_cb.md_busy     <= 1'b0;
        vif.drv_cb.trap_flush  <= 1'b0;
        vif.drv_cb.pc_src      <= `PC_NEXT_IN;
	vif.drv_cb.branch_taken <= 1'b0;
    endtask

    // ─────────────────────────────────────────────────────────
    // DRIVE_TX — apply all inputs on drv_cb, wait one clock
    // HazardUnit is purely combinational: outputs settle the
    // same cycle after inputs are applied.
    // ─────────────────────────────────────────────────────────
    virtual task drive_tx(hazard_seq_item tx);
        @(vif.drv_cb);
        vif.drv_cb.inst_19_15   <= tx.inst_19_15;
        vif.drv_cb.inst_24_20   <= tx.inst_24_20;
        vif.drv_cb.rd_ie        <= tx.rd_ie;
        vif.drv_cb.stall_i      <= tx.stall_i;
        vif.drv_cb.stall_d      <= tx.stall_d;
        vif.drv_cb.reg_wr       <= tx.reg_wr;
        vif.drv_cb.mem_r        <= tx.mem_r;
        vif.drv_cb.buffer_empty <= tx.buffer_empty;
        vif.drv_cb.use_rs1      <= tx.use_rs1;
        vif.drv_cb.use_rs2      <= tx.use_rs2;
        vif.drv_cb.md_busy      <= tx.md_busy;
        vif.drv_cb.trap_flush   <= tx.trap_flush;
        vif.drv_cb.pc_src       <= tx.pc_src;
	vif.drv_cb.branch_taken <= tx.branch_taken;

        // Wait one more clock for combinational outputs to settle
        @(vif.drv_cb);

        `uvm_info("HAZARD_DRV",
            $sformatf("Drove tx #%0d [%s] trap_flush=%0b pc_src=%0h md_busy=%0b",
                tx.trans_id, tx.trans_type, tx.trap_flush, tx.pc_src, tx.md_busy),
            UVM_HIGH)
    endtask

endclass : hazard_driver

`endif // HAZARD_DRIVER_SV
