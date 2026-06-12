`ifndef IFIDREGISTER_DRIVER_SV
`define IFIDREGISTER_DRIVER_SV

//`include "uvm_macros.svh"
//import uvm_pkg::*;

class IfIdRegister_driver extends uvm_driver #(IfIdRegister_seq_item);

    `uvm_component_utils(IfIdRegister_driver)

    virtual IfIdRegister_if vif;
    int unsigned drv_count;

    function new(string name = "IfIdRegister_driver",
                 uvm_component parent = null);
        super.new(name, parent);
        drv_count = 0;
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db #(virtual IfIdRegister_if)::get(
                this, "", "vif", vif))
            `uvm_fatal("IFID_DRV","Virtual interface 'vif' not found")
    endfunction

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

    // ── Drive all signals to safe idle state ──────────────────
    task init_signals();
        vif.rst_n            = 1'b0;
        vif.if_id_flush_mux  = 1'b0;
        vif.if_id_stall      = 1'b0;
        vif.instr_out_in     = 32'h0;
        vif.pc_out_in        = 32'h0;
        vif.pc_next_in       = 32'h0;
        vif.buffer_empty_in  = 1'b1;
        // Hold reset for 5 cycles then release
        repeat(5) @(posedge vif.clk);
        #1;
        vif.rst_n = 1'b1;
        @(posedge vif.clk);
        `uvm_info("IFID_DRV","Init complete — rst_n deasserted",UVM_LOW)
    endtask

    task drive_transaction(IfIdRegister_seq_item tx);
        case (tx.op_mode)
            IFID_NORMAL : drive_normal(tx);
            IFID_FLUSH  : drive_flush(tx);
            IFID_STALL  : drive_stall(tx);
            IFID_RESET  : drive_reset(tx);
            default     : drive_normal(tx);
        endcase
    endtask

    // ── NORMAL: all signals driven directly, settled before posedge
    task drive_normal(IfIdRegister_seq_item tx);
        // Wait for posedge then drive after small skew
        @(posedge vif.clk); #1;
        vif.rst_n           = 1'b1;
        vif.if_id_flush_mux = 1'b0;
        vif.if_id_stall     = 1'b0;
        vif.instr_out_in    = tx.instr_out_in;
        vif.pc_out_in       = tx.pc_out_in;
        vif.pc_next_in      = tx.pc_next_in;
        vif.buffer_empty_in = tx.buffer_empty_in;
    endtask

    // ── FLUSH: flush=1, stall=0, rst_n=1
    task drive_flush(IfIdRegister_seq_item tx);
        @(posedge vif.clk); #1;
        vif.rst_n           = 1'b1;
        vif.if_id_flush_mux = 1'b1;
        vif.if_id_stall     = tx.if_id_stall;  // allows flush+stall
        vif.instr_out_in    = tx.instr_out_in;
        vif.pc_out_in       = tx.pc_out_in;
        vif.pc_next_in      = tx.pc_next_in;
        vif.buffer_empty_in = tx.buffer_empty_in;
    endtask

    // ── STALL: stall=1, flush=0, rst_n=1
    task drive_stall(IfIdRegister_seq_item tx);
        @(posedge vif.clk); #1;
        vif.rst_n           = 1'b1;
        vif.if_id_flush_mux = 1'b0;
        vif.if_id_stall     = 1'b1;
        vif.instr_out_in    = tx.instr_out_in;
        vif.pc_out_in       = tx.pc_out_in;
        vif.pc_next_in      = tx.pc_next_in;
        vif.buffer_empty_in = tx.buffer_empty_in;
    endtask

    // ── RESET: async rst_n=0, held for full cycle, clean release
    task drive_reset(IfIdRegister_seq_item tx);
        // Drive data stable first
        vif.if_id_flush_mux = tx.if_id_flush_mux;
        vif.if_id_stall     = tx.if_id_stall;
        vif.instr_out_in    = tx.instr_out_in;
        vif.pc_out_in       = tx.pc_out_in;
        vif.pc_next_in      = tx.pc_next_in;
        vif.buffer_empty_in = tx.buffer_empty_in;
        // Assert reset mid-cycle
        @(posedge vif.clk); #2;
        vif.rst_n = 1'b0;
        // Hold for full cycle so posedge clk sees rst_n=0
        @(posedge vif.clk);
        // Deassert cleanly after posedge
        #2;
        vif.rst_n = 1'b1;
        // One settling cycle
        @(posedge vif.clk); #1;
    endtask

    function void report_phase(uvm_phase phase);
        `uvm_info("IFID_DRV",
            $sformatf("Driver sent %0d transactions", drv_count), UVM_LOW)
    endfunction

endclass : IfIdRegister_driver

`endif // IFIDREGISTER_DRIVER_SV
