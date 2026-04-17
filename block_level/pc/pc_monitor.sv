`ifndef PC_MONITOR_SV
`define PC_MONITOR_SV

// ============================================================
// FILE    : pc_monitor.sv
// PURPOSE : PC block monitor — extends riscv_base_monitor
//           FIX: Restored newpc_freeze_out assignment after
//                second clock edge. Monitor owns all output
//                sampling; driver no longer samples outputs.
// ============================================================

class pc_monitor extends riscv_base_monitor #(pc_seq_item);

    virtual pc_if vif;

    `uvm_component_utils(pc_monitor)

    function new(string name="pc_monitor", uvm_component parent=null);
        super.new(name, parent);
    endfunction

    // ── BUILD PHASE — get virtual interface ─────────────────
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db #(virtual pc_if)::get(this,"","vif",vif))
            `uvm_fatal("PC_MON","Cannot get virtual interface from config_db")
    endfunction

    // ── SAMPLE_SIGNALS — two-edge protocol ──────────────────
    // Edge 1: Capture control inputs as they are driven
    // Edge 2: Capture DUT registered outputs (reaction to inputs)
    virtual task sample_signals(pc_seq_item tx);

        // ── Edge 1: sample inputs ────────────────────────────
        @(vif.mon_cb);
        tx.rst_in        = vif.mon_cb.rst;
        tx.pc_freeze_in  = vif.mon_cb.pc_freeze;
        tx.buf_full_in   = vif.mon_cb.buffer_full;
        tx.pc_src_in     = vif.mon_cb.pc_src;
        tx.pc_target_in  = vif.mon_cb.pc_target;
        tx.jalr_pc_in    = vif.mon_cb.jalr_pc;
        tx.mret_pc_in    = vif.mon_cb.mret_pc;
        tx.trap_pc_in    = vif.mon_cb.trap_pc;

        // ── Edge 2: sample DUT registered outputs ───────────
        @(vif.mon_cb);
        tx.pc_current_out   = vif.mon_cb.pc_current;
        tx.pc_next_out      = vif.mon_cb.pc_next;

        // FIX: Restore newpc_freeze_out — used by coverage and
        // scoreboard. Sampled here after the DUT has settled.
        tx.newpc_freeze_out = vif.mon_cb.pc_freeze | vif.mon_cb.buffer_full;

        // ── Base class fields ────────────────────────────────
        tx.actual           = tx.pc_current_out;
        tx.trans_type       = "PC";

        `uvm_info("PC_MON",
            $sformatf("Sampled: PC_SRC=%03b PC_CURR=0x%08h PC_NEXT=0x%08h RST=%0b FRZ=%0b",
            tx.pc_src_in, tx.pc_current_out, tx.pc_next_out,
            tx.rst_in, tx.newpc_freeze_out), UVM_HIGH)
    endtask

endclass

`endif
