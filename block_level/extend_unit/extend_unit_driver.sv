`ifndef EXTEND_UNIT_DRIVER_SV
`define EXTEND_UNIT_DRIVER_SV
 
// ============================================================
// FILE    : extend_unit_driver.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// PURPOSE : Block-level driver for the extend_unit
//           Extends riscv_base_driver — inherits the full
//           run_phase forever-loop and drv_count tracking.
//
//   Overrides:
//     init_signals() — drive safe idle values at startup
//     drive_tx()     — clock + signal driving for one txn
// ============================================================
 
`include "riscv_pkg.sv"
import riscv_pkg::*;
 
class extend_unit_driver extends riscv_base_driver #(extend_unit_seq_item);
 
    `uvm_component_utils(extend_unit_driver)
 
    // Virtual interface handle — combinational DUT
    virtual extend_unit_if vif;
 
    // ── Constructor ───────────────────────────────────────────
    function new(string name = "extend_unit_driver",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction
 
    // ── Build phase: get vif from config_db ───────────────────
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db #(virtual extend_unit_if)::get(
                this, "", "vif", vif))
            `uvm_fatal("EXT_DRV",
                "extend_unit_driver: vif not found in config_db")
    endfunction
 
    // ── init_signals: idle state before first transaction ─────
    // extend_unit is combinational — drive known-good zeros
    virtual task init_signals();
        vif.drv_cb.imm     <= '0;
        vif.drv_cb.imm_src <= `I_TYPE;   // harmless default type
        @(vif.drv_cb);
        `uvm_info("EXT_DRV", "Interface initialised to idle", UVM_HIGH)
    endtask
 
    // ── drive_tx: drive one transaction, one clock cycle ──────
    // extend_unit is purely combinational:
    //   cycle N   : apply imm + imm_src
    //   cycle N+1 : DUT output is stable → monitor samples here
    virtual task drive_tx(extend_unit_seq_item tx);
        @(vif.drv_cb);
        vif.drv_cb.imm     <= tx.imm;
        vif.drv_cb.imm_src <= tx.imm_src;
        // One extra cycle so combinational logic settles
        // before monitor's clocking block samples imm_ex
        @(vif.drv_cb);
        `uvm_info("EXT_DRV",
            $sformatf("Drove tx#%0d | imm_src=%3b | imm[31:7]=0x%06h",
                      tx.trans_id, tx.imm_src, tx.imm),
            UVM_HIGH)
    endtask
 
endclass : extend_unit_driver
 
`endif // EXTEND_UNIT_DRIVER_SV
