`ifndef RISCV_BASE_SEQUENCER_SV
`define RISCV_BASE_SEQUENCER_SV

// ============================================================
// FILE    : riscv_base_sequencer.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// PURPOSE : Base sequencer — 100% reusable for ALL 20 blocks
//           No customization needed — just parameterize with
//           the block's own seq_item type
//
// ROLE IN UVM:
//   Sequence ──[push]──► Sequencer ──[pull]──► Driver
//   Manages TLM FIFOs, arbitration between multiple sequences
// ============================================================

class riscv_base_sequencer #(
    type REQ = riscv_base_seq_item
) extends uvm_sequencer #(REQ);

    `uvm_component_param_utils(riscv_base_sequencer #(REQ))

    // ─────────────────────────────────────────────────────────
    // CONSTRUCTOR
    // ─────────────────────────────────────────────────────────
    function new(string name = "riscv_base_sequencer",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // ─────────────────────────────────────────────────────────
    // BUILD PHASE
    // uvm_sequencer handles everything internally
    // No additional logic needed here
    // ─────────────────────────────────────────────────────────
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        `uvm_info("BASE_SQR",
            $sformatf("Sequencer %s created", get_full_name()),
            UVM_HIGH)
    endfunction

endclass

`endif // RISCV_BASE_SEQUENCER_SV
