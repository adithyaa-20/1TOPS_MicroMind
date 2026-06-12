`ifndef PC_MONITOR_SV
`define PC_MONITOR_SV
// ============================================================
// FILE    : pc_monitor.sv
// PURPOSE : PC block monitor — extends riscv_base_monitor
//           Single-edge sampling: inputs and outputs captured
//           on the same clock edge, matching the DUT's single-
//           cycle synchronous reset behaviour (no rst_d delay).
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
    // ── SAMPLE_SIGNALS — single-edge protocol ───────────────
    // All inputs and outputs sampled on the same clock edge.
    // The DUT (program_counter) has a single-cycle synchronous
    // reset with no extra delay register, so outputs and the
    // inputs that caused them are aligned on the same edge.
    virtual task sample_signals(pc_seq_item tx);
        @(vif.mon_cb);
        // ── DUT outputs ──────────────────────────────────────
        tx.pc_current_out   = vif.mon_cb.pc_current;
        tx.pc_next_out      = vif.mon_cb.pc_next;
        tx.newpc_freeze_out = vif.mon_cb.pc_freeze | vif.mon_cb.buffer_full;
        tx.actual           = tx.pc_current_out;
        tx.trans_type       = "PC";
        // ── DUT inputs ───────────────────────────────────────
        tx.rst_in        = vif.mon_cb.rst;
        tx.pc_freeze_in  = vif.mon_cb.pc_freeze;
        tx.buf_full_in   = vif.mon_cb.buffer_full;
        tx.pc_src_in     = vif.mon_cb.pc_src;
        tx.pc_target_in  = vif.mon_cb.pc_target;
        tx.jalr_pc_in    = vif.mon_cb.jalr_pc;
        tx.mret_pc_in    = vif.mon_cb.mret_pc;
        tx.trap_pc_in    = vif.mon_cb.trap_pc;
        `uvm_info("PC_MON",
            $sformatf("Sampled: PC_SRC=%03b PC_CURR=0x%08h PC_NEXT=0x%08h RST=%0b FRZ=%0b",
            tx.pc_src_in, tx.pc_current_out, tx.pc_next_out,
            tx.rst_in, tx.newpc_freeze_out), UVM_HIGH)
    endtask
endclass
`endif
