`ifndef INST_DECODER_MONITOR_SV
`define INST_DECODER_MONITOR_SV
 
// ============================================================
// FILE    : inst_decoder_monitor.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// PURPOSE : Block-level monitor for inst_decoder
//           Extends riscv_base_monitor — inherits ap_port,
//           forever run_phase loop and ap_port.write().
//
//   Overrides:
//     sample_signals() — captures all 13 DUT ports
//
//   Sets tx.actual = 0 always (scoreboard uses dec_* fields
//   for multi-output field-by-field comparison — not single
//   actual/expected). trans_type="DECODE" prevents skip.
// ============================================================
 
class inst_decoder_monitor extends riscv_base_monitor #(inst_decoder_seq_item);
 
    `uvm_component_utils(inst_decoder_monitor)
 
    virtual inst_decoder_if vif;
 
    function new(string name = "inst_decoder_monitor",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction
 
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db #(virtual inst_decoder_if)::get(
                this, "", "vif", vif))
            `uvm_fatal("DEC_MON",
                "inst_decoder_monitor: vif not found in config_db")
    endfunction
 
    // ── sample_signals ────────────────────────────────────────
    virtual task sample_signals(inst_decoder_seq_item tx);
        @(vif.mon_cb);
 
        // ── Stimulus ──────────────────────────────────────────
        tx.instr    = vif.mon_cb.inst_out;
        tx.stall_id = vif.mon_cb.stall_id;
 
        // ── DUT outputs — all captured ────────────────────────
        tx.dec_op_code      = vif.mon_cb.op_code;
        tx.dec_fn_3         = vif.mon_cb.fn_3;
        tx.dec_fn_7         = vif.mon_cb.fn_7;
        tx.dec_rs_1         = vif.mon_cb.rs_1;
        tx.dec_rs_2         = vif.mon_cb.rs_2;
        tx.dec_rd           = vif.mon_cb.rd;
        tx.dec_imm          = vif.mon_cb.imm;
        tx.dec_illegal_inst = vif.mon_cb.illegal_inst;
        tx.dec_ecall        = vif.mon_cb.ecall;
        tx.dec_ebreak       = vif.mon_cb.ebreak;
        tx.dec_csr_enable   = vif.mon_cb.csr_enable;
        tx.dec_mret         = vif.mon_cb.mret;
 
        // ── Base class tracking ───────────────────────────────
        // actual=0 always; scoreboard does field-by-field check
        tx.actual     = 32'h0;
        tx.trans_type = "DECODE";
 
        `uvm_info("DEC_MON",
            $sformatf("Sampled inst=0x%08h stall=%0b | op=0x%02h imm=0x%08h",
                      tx.instr, tx.stall_id, tx.dec_op_code, tx.dec_imm),
            UVM_HIGH)
    endtask
 
endclass : inst_decoder_monitor
 
`endif // INST_DECODER_MONITOR_SV

