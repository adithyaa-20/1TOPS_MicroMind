`ifndef EXTEND_UNIT_MONITOR_SV
`define EXTEND_UNIT_MONITOR_SV
 
// ============================================================
// FILE    : extend_unit_monitor.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// PURPOSE : Block-level monitor for the extend_unit
//           Extends riscv_base_monitor — inherits ap_port
//           creation, the forever run_phase loop, and the
//           ap_port.write() broadcast.
//
//   Overrides:
//     sample_signals() — clock sync + capture all 3 DUT ports
//
//   After sample_signals() returns, base class does:
//     tx.actual = imm_ex  (set here)
//     ap_port.write(tx)   → scoreboard + coverage
// ============================================================
 
`include "riscv_pkg.sv"
import riscv_pkg::*;
 
class extend_unit_monitor extends riscv_base_monitor #(extend_unit_seq_item);
 
    `uvm_component_utils(extend_unit_monitor)
 
    // Virtual interface handle
    virtual extend_unit_if vif;
 
    // ── Constructor ───────────────────────────────────────────
    function new(string name = "extend_unit_monitor",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction
 
    // ── Build phase: get vif from config_db ───────────────────
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db #(virtual extend_unit_if)::get(
                this, "", "vif", vif))
            `uvm_fatal("EXT_MON",
                "extend_unit_monitor: vif not found in config_db")
    endfunction
 
    // ── sample_signals: capture DUT outputs on posedge ────────
    // Called by base class run_phase for every transaction.
    // Sets tx.actual so base scoreboard check_result() works
    // with no additional overrides.
    virtual task sample_signals(extend_unit_seq_item tx);
        @(vif.mon_cb);
        // ── Stimulus fields ───────────────────────────────────
        tx.imm      = vif.mon_cb.imm;
        tx.imm_src  = vif.mon_cb.imm_src;
        // ── DUT output ────────────────────────────────────────
        tx.imm_ex   = vif.mon_cb.imm_ex;
        // ── Base-class result tracking ────────────────────────
        // actual feeds into scoreboard check_result() directly
        tx.actual     = vif.mon_cb.imm_ex;
        tx.trans_type = "EXTEND";
 
        `uvm_info("EXT_MON",
            $sformatf("Sampled | imm_src=%3b | imm[31:7]=0x%06h | imm_ex=0x%08h",
                      tx.imm_src, tx.imm, tx.imm_ex),
            UVM_HIGH)
    endtask
 
endclass : extend_unit_monitor
 
`endif // EXTEND_UNIT_MONITOR_SV
