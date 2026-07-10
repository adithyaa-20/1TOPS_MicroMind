`ifndef HAZARD_MONITOR_SV
`define HAZARD_MONITOR_SV

// ============================================================
// FILE    : HazardUnit_monitor.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// BLOCK   : Hazard Unit
// PURPOSE : Passively observes all DUT inputs and outputs
//           on every clock edge. Packages captured values
//           into a hazard_seq_item and broadcasts via ap_port
//           to the scoreboard and coverage collector.
// ============================================================

`include "uvm_macros.svh"
import uvm_pkg::*;

class hazard_monitor extends uvm_monitor;

    `uvm_component_utils(hazard_monitor)

    // Virtual interface handle — set in build_phase
    virtual hazard_if vif;

    // Analysis port to scoreboard and coverage
    uvm_analysis_port #(hazard_seq_item) ap_port;

    // Transaction ID counter
    int unsigned trans_count;

    // ─────────────────────────────────────────────────────────
    // CONSTRUCTOR
    // ─────────────────────────────────────────────────────────
    function new(string name = "hazard_monitor",
                 uvm_component parent = null);
        super.new(name, parent);
        trans_count = 0;
    endfunction

    // ─────────────────────────────────────────────────────────
    // BUILD PHASE
    // ─────────────────────────────────────────────────────────
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap_port = new("ap_port", this);
        if (!uvm_config_db #(virtual hazard_if)::get(
                this, "", "hazard_vif", vif))
            `uvm_fatal("HAZARD_MON",
                "Virtual interface hazard_vif not found in config_db")
    endfunction

    // ─────────────────────────────────────────────────────────
    // RUN PHASE — sample every clock edge forever
    // ─────────────────────────────────────────────────────────
    virtual task run_phase(uvm_phase phase);
        hazard_seq_item tx;
        // Skip the very first clock edge: driver init_signals() drives safe
        // values AFTER its first @(drv_cb), so outputs are still X at time=0.
        // Waiting one extra mon_cb lets the DUT outputs settle before we
        // begin capturing transactions — eliminates spurious X-state errors.
        @(vif.mon_cb);
        forever begin
            tx = hazard_seq_item::type_id::create("tx");
            sample_signals(tx);
            tx.trans_id = trans_count++;
            ap_port.write(tx);
        end
    endtask

    // ─────────────────────────────────────────────────────────
    // SAMPLE_SIGNALS — capture DUT I/O into transaction
    // ─────────────────────────────────────────────────────────
    virtual task sample_signals(hazard_seq_item tx);
        @(vif.mon_cb);

        // ── Inputs ───────────────────────────────────────────
        tx.inst_19_15   = vif.mon_cb.inst_19_15;
        tx.inst_24_20   = vif.mon_cb.inst_24_20;
        tx.rd_ie        = vif.mon_cb.rd_ie;
        tx.stall_i      = vif.mon_cb.stall_i;
        tx.stall_d      = vif.mon_cb.stall_d;
        tx.reg_wr       = vif.mon_cb.reg_wr;
        tx.mem_r        = vif.mon_cb.mem_r;
        tx.buffer_empty = vif.mon_cb.buffer_empty;
        tx.use_rs1      = vif.mon_cb.use_rs1;
        tx.use_rs2      = vif.mon_cb.use_rs2;
        tx.md_busy      = vif.mon_cb.md_busy;
        tx.trap_flush   = vif.mon_cb.trap_flush;
        tx.pc_src       = vif.mon_cb.pc_src;
	tx.branch_taken = vif.mon_cb.branch_taken;

        // ── DUT Outputs ───────────────────────────────────────
        tx.dut_pc_freeze    = vif.mon_cb.pc_freeze;
        tx.dut_if_id_flush  = vif.mon_cb.if_id_flush;
        tx.dut_if_id_stall  = vif.mon_cb.if_id_stall;
        tx.dut_id_ie_flush  = vif.mon_cb.id_ie_flush;
        tx.dut_id_ie_stall  = vif.mon_cb.id_ie_stall;
        tx.dut_flush_buffer = vif.mon_cb.flush_buffer;
        tx.dut_fw_1         = vif.mon_cb.fw_1;
        tx.dut_fw_2         = vif.mon_cb.fw_2;
        tx.dut_flush_i      = vif.mon_cb.flush_i;

        `uvm_info("HAZARD_MON",
            $sformatf("Sampled trap=%0b pc_src=%0h → flush=%0b stall=%0b fw1=%0b fw2=%0b",
                tx.trap_flush, tx.pc_src,
                tx.dut_if_id_flush, tx.dut_if_id_stall,
                tx.dut_fw_1, tx.dut_fw_2),
            UVM_HIGH)
    endtask

endclass : hazard_monitor

`endif // HAZARD_MONITOR_SV
