`ifndef IFIDREGISTER_MONITOR_SV
`define IFIDREGISTER_MONITOR_SV

// ============================================================
// FILE    : IfIdRegister_monitor.sv
// DUT     : IfIdRegister
// PURPOSE : Samples all DUT inputs and outputs every posedge
//           clk and broadcasts transactions via ap_port.
//           A second parallel process monitors negedge rst_n
//           asynchronously for assertion A-01 coverage.
//
// Outputs sampled:
//   Registered : instr_out, pc_out, pc_next, buffer_empty
//   Comb       : instr_19_15 (instr_out[19:15])
//                instr_24_20 (instr_out[24:20])
// ============================================================




class IfIdRegister_monitor extends uvm_monitor;

    `uvm_component_utils(IfIdRegister_monitor)

    // Analysis port — feeds scoreboard AND coverage
    uvm_analysis_port #(IfIdRegister_seq_item) ap_port;

    virtual IfIdRegister_if vif;
    int unsigned mon_count;

    function new(string name = "IfIdRegister_monitor",
                 uvm_component parent = null);
        super.new(name, parent);
        mon_count = 0;
    endfunction

    // ─────────────────────────────────────────────────────────
    // BUILD PHASE
    // ─────────────────────────────────────────────────────────
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap_port = new("ap_port", this);
        if (!uvm_config_db #(virtual IfIdRegister_if)::get(
                this, "", "vif", vif))
            `uvm_fatal("IFID_MON",
                "Virtual interface 'vif' not found in config_db")
    endfunction

    // ─────────────────────────────────────────────────────────
    // RUN PHASE — two parallel processes
    //   sync_loop  : posedge sampling
    //   async_loop : negedge rst_n sampling (A-01)
    // ─────────────────────────────────────────────────────────
    task run_phase(uvm_phase phase);
        fork
            sync_loop();
            async_reset_loop();
        join
    endtask

    // ─────────────────────────────────────────────────────────
    // SYNC_LOOP — one transaction per posedge clk
    // ─────────────────────────────────────────────────────────
    task sync_loop();
        IfIdRegister_seq_item tx;
        forever begin
            @(vif.mon_cb);
            tx = IfIdRegister_seq_item::type_id::create("tx");
            sample_inputs(tx);
            sample_outputs(tx);
            tx.op_mode   = tx.get_mode();
            tx.trans_id  = mon_count;
            tx.timestamp = $time;
            `uvm_info("IFID_MON",
                $sformatf("Sampled tx#%0d mode=%s @%0t",
                mon_count, tx.op_mode.name(), $time), UVM_HIGH)
            ap_port.write(tx);
            mon_count++;
        end
    endtask

    // ─────────────────────────────────────────────────────────
    // ASYNC_RESET_LOOP — fires on negedge rst_n
    // Broadcasts IFID_RESET transaction immediately (1 ns after)
    // so scoreboard can verify asynchronous clearing (A-01).
    // ─────────────────────────────────────────────────────────
    task async_reset_loop();
        IfIdRegister_seq_item tx;
        forever begin
            @(negedge vif.rst_n);
            #1;                      // 1 ns propagation window
            tx = IfIdRegister_seq_item::type_id::create("async_tx");
            tx.rst_n_val      = 1'b0;
            tx.if_id_flush_mux = vif.if_id_flush_mux;
            tx.if_id_stall    = vif.if_id_stall;
            tx.op_mode        = IFID_RESET;
            tx.trans_id       = mon_count;
            tx.timestamp      = $time;
            sample_outputs_async(tx);
            `uvm_info("IFID_MON",
                $sformatf("Async rst sampled @%0t — expect cleared outputs",
                $time), UVM_MEDIUM)
            ap_port.write(tx);
            mon_count++;
        end
    endtask

    // ─────────────────────────────────────────────────────────
    // SAMPLE_INPUTS — from mon_cb (1 ns after posedge)
    // ─────────────────────────────────────────────────────────
    task sample_inputs(IfIdRegister_seq_item tx);
        tx.instr_out_in    = vif.mon_cb.instr_out_in;
        tx.pc_out_in       = vif.mon_cb.pc_out_in;
        tx.pc_next_in      = vif.mon_cb.pc_next_in;
        tx.buffer_empty_in = vif.mon_cb.buffer_empty_in;
        tx.if_id_flush_mux = vif.mon_cb.if_id_flush_mux;
        tx.if_id_stall     = vif.mon_cb.if_id_stall;
        tx.rst_n_val       = vif.rst_n;
    endtask

    // ─────────────────────────────────────────────────────────
    // SAMPLE_OUTPUTS — read directly from interface signals
    // (both sync and async paths share this helper)
    // ─────────────────────────────────────────────────────────
    // Used by sync_loop() only -- reads via the mon_cb clocking
    // block (posedge-synchronized, #1 input skew) so it captures
    // the settled value carried in from the previous edge, matching
    // the golden model's timing expectation. Fixed 2026-07-22.
    task sample_outputs(IfIdRegister_seq_item tx);
        tx.instr_out    = vif.mon_cb.instr_out;
        tx.pc_out       = vif.mon_cb.pc_out;
        tx.pc_next      = vif.mon_cb.pc_next;
        tx.buffer_empty = vif.mon_cb.buffer_empty;
        tx.instr_19_15  = vif.mon_cb.instr_19_15;   // combinational
        tx.instr_24_20  = vif.mon_cb.instr_24_20;   // combinational
    endtask

    // Used by async_reset_loop() only -- rst_n can assert MID-CYCLE
    // (not aligned to posedge clk), so the mon_cb clocking block
    // (which only samples at posedge clk) cannot be used here; its
    // buffered values would still reflect the pre-reset state until
    // the next posedge. Read the raw vif.* signals instead, which by
    // the time this task runs (called #1 after negedge rst_n, i.e.
    // well after the DUT's async-clear NBA update for that same
    // event has landed) correctly reflect the just-cleared outputs.
    task sample_outputs_async(IfIdRegister_seq_item tx);
        tx.instr_out    = vif.instr_out;
        tx.pc_out       = vif.pc_out;
        tx.pc_next      = vif.pc_next;
        tx.buffer_empty = vif.buffer_empty;
        tx.instr_19_15  = vif.instr_19_15;
        tx.instr_24_20  = vif.instr_24_20;
    endtask

    // ─────────────────────────────────────────────────────────
    // REPORT PHASE
    // ─────────────────────────────────────────────────────────
    function void report_phase(uvm_phase phase);
        `uvm_info("IFID_MON",
            $sformatf("Monitor sampled %0d transactions", mon_count),
            UVM_LOW)
    endfunction

endclass : IfIdRegister_monitor

`endif // IFIDREGISTER_MONITOR_SV
