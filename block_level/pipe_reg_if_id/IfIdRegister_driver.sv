`ifndef IFIDREGISTER_DRIVER_SV
`define IFIDREGISTER_DRIVER_SV

// ============================================================
// FILE    : IfIdRegister_driver.sv
// DUT     : IfIdRegister
// PURPOSE : Drives all DUT inputs per transaction.
//
// RTL priority (must be reflected in driver):
//   1. !rst_n (async)    → assert rst_n=0 asynchronously
//   2. if_id_flush_mux   → drive flush=1 synchronously
//   3. !if_id_stall      → drive all data inputs
//   4. stall             → drive stall=1 (outputs held by DUT)
//
// IFID_RESET : drives rst_n=0 at a random offset (1–4 ns)
//              after posedge to model mid-cycle assertion
// IFID_FLUSH : drives flush=1, stall=0, data inputs present
// IFID_STALL : drives stall=1, flush=0, data inputs change
// IFID_NORMAL: drives all data inputs, flush=0, stall=0
// ============================================================


`include "uvm_macros.svh"
import uvm_pkg::*;

class IfIdRegister_driver extends uvm_driver #(IfIdRegister_seq_item);

    `uvm_component_utils(IfIdRegister_driver)

    virtual IfIdRegister_if vif;
    int unsigned drv_count;

    function new(string name = "IfIdRegister_driver",
                 uvm_component parent = null);
        super.new(name, parent);
        drv_count = 0;
    endfunction

    // ─────────────────────────────────────────────────────────
    // BUILD PHASE
    // ─────────────────────────────────────────────────────────
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db #(virtual IfIdRegister_if)::get(
                this, "", "vif", vif))
            `uvm_fatal("IFID_DRV",
                "Virtual interface 'vif' not found in config_db")
    endfunction

    // ─────────────────────────────────────────────────────────
    // RUN PHASE
    // ─────────────────────────────────────────────────────────
   
    task run_phase(uvm_phase phase);
        init_signals();
        forever begin
            seq_item_port.get_next_item(req);
            req.trans_id  = drv_count;
            req.timestamp = $time;
            drive_transaction(req);
            drv_count++;
            seq_item_port.item_done();
        end
    endtask

    // ─────────────────────────────────────────────────────────
    // INIT_SIGNALS — safe idle at time 0
    // ─────────────────────────────────────────────────────────
    task init_signals();
        vif.rst_n            = 1'b0;   // start in reset
        vif.drv_cb.if_id_flush_mux <= 1'b0;
        vif.drv_cb.if_id_stall     <= 1'b0;
        vif.drv_cb.instr_out_in    <= 32'h0000_0013; // NOP (ADDI x0,x0,0)
        vif.drv_cb.pc_out_in       <= 32'h0;
        vif.drv_cb.pc_next_in      <= 32'h4;
        vif.drv_cb.buffer_empty_in <= 1'b1;
        // Hold reset for 5 cycles
        repeat(5) @(posedge vif.clk);
        vif.rst_n = 1'b1;
        `uvm_info("IFID_DRV","Init complete — rst_n deasserted",UVM_LOW)
    endtask

    // ─────────────────────────────────────────────────────────
    // DRIVE_TRANSACTION — dispatch on op_mode
    // ─────────────────────────────────────────────────────────
    task drive_transaction(IfIdRegister_seq_item tx);
        case (tx.op_mode)
            IFID_NORMAL : drive_normal(tx);
            IFID_FLUSH  : drive_flush(tx);
            IFID_STALL  : drive_stall(tx);
            IFID_RESET  : drive_reset(tx);
            default: begin
                `uvm_warning("IFID_DRV",
                    $sformatf("Unknown op_mode=%s — driving as NORMAL",
                    tx.op_mode.name()))
                drive_normal(tx);
            end
        endcase
    endtask

    // ─────────────────────────────────────────────────────────
    // DRIVE_NORMAL — rst_n=1, flush=0, stall=0, all data inputs
    // ─────────────────────────────────────────────────────────
    task drive_normal(IfIdRegister_seq_item tx);
        @(vif.drv_cb);
        vif.rst_n                    = 1'b1;
        vif.drv_cb.if_id_flush_mux <= 1'b0;
        vif.drv_cb.if_id_stall     <= 1'b0;
        vif.drv_cb.instr_out_in    <= tx.instr_out_in;
        vif.drv_cb.pc_out_in       <= tx.pc_out_in;
        vif.drv_cb.pc_next_in      <= tx.pc_next_in;
        vif.drv_cb.buffer_empty_in <= tx.buffer_empty_in;
        `uvm_info("IFID_DRV",
            $sformatf("NORMAL tx#%0d instr=0x%08h pc=0x%08h",
            drv_count, tx.instr_out_in, tx.pc_out_in), UVM_HIGH)
    endtask

    // ─────────────────────────────────────────────────────────
    // DRIVE_FLUSH — rst_n=1, flush=1, data present
    // ─────────────────────────────────────────────────────────
    task drive_flush(IfIdRegister_seq_item tx);
        @(vif.drv_cb);
        vif.rst_n                    = 1'b1;
        vif.drv_cb.if_id_flush_mux <= 1'b1;
        vif.drv_cb.if_id_stall     <= 1'b0;
        vif.drv_cb.instr_out_in    <= tx.instr_out_in;
        vif.drv_cb.pc_out_in       <= tx.pc_out_in;
        vif.drv_cb.pc_next_in      <= tx.pc_next_in;
        vif.drv_cb.buffer_empty_in <= tx.buffer_empty_in;
        `uvm_info("IFID_DRV",
            $sformatf("FLUSH tx#%0d", drv_count), UVM_HIGH)
    endtask

    // ─────────────────────────────────────────────────────────
    // DRIVE_STALL — rst_n=1, stall=1, flush=0
    // Data inputs change to prove DUT holds outputs unchanged.
    // ─────────────────────────────────────────────────────────
    task drive_stall(IfIdRegister_seq_item tx);
        @(vif.drv_cb);
        vif.rst_n                    = 1'b1;
        vif.drv_cb.if_id_flush_mux <= 1'b0;
        vif.drv_cb.if_id_stall     <= 1'b1;
        vif.drv_cb.instr_out_in    <= tx.instr_out_in;
        vif.drv_cb.pc_out_in       <= tx.pc_out_in;
        vif.drv_cb.pc_next_in      <= tx.pc_next_in;
        vif.drv_cb.buffer_empty_in <= tx.buffer_empty_in;
        `uvm_info("IFID_DRV",
            $sformatf("STALL tx#%0d (inputs change, outputs held)",
            drv_count), UVM_HIGH)
    endtask

    // ─────────────────────────────────────────────────────────
    // DRIVE_RESET — asynchronous rst_n assertion
    // Asserts rst_n=0 at random offset (1–4 ns) after posedge.
    // Also drives flush if tx.if_id_flush_mux=1 (TC-404).
    // ─────────────────────────────────────────────────────────
    task drive_reset(IfIdRegister_seq_item tx);
        int delay_ns;
        // Drive data lines stable
        vif.drv_cb.if_id_flush_mux <= tx.if_id_flush_mux;
        vif.drv_cb.if_id_stall     <= 1'b0;
        vif.drv_cb.instr_out_in    <= tx.instr_out_in;
        vif.drv_cb.pc_out_in       <= tx.pc_out_in;
        vif.drv_cb.pc_next_in      <= tx.pc_next_in;
        vif.drv_cb.buffer_empty_in <= tx.buffer_empty_in;
        // Random mid-cycle delay
        @(posedge vif.clk);
        delay_ns = $urandom_range(1, 4);
        #(delay_ns);
        vif.rst_n = 1'b0;
        `uvm_info("IFID_DRV",
            $sformatf("RESET tx#%0d: rst_n=0 @%0t (+%0dns)",
            drv_count, $time, delay_ns), UVM_MEDIUM)
        // Hold for rest of cycle then release
        @(posedge vif.clk);
        #1;
        vif.rst_n = 1'b1;
        `uvm_info("IFID_DRV",
            $sformatf("RESET tx#%0d: rst_n=1 @%0t", drv_count, $time),
            UVM_MEDIUM)
    endtask

    // ─────────────────────────────────────────────────────────
    // REPORT PHASE
    // ─────────────────────────────────────────────────────────
    function void report_phase(uvm_phase phase);
        `uvm_info("IFID_DRV",
            $sformatf("Driver sent %0d transactions", drv_count), UVM_LOW)
    endfunction

endclass : IfIdRegister_driver

`endif // IFIDREGISTER_DRIVER_SV
