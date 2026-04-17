`ifndef PC_SEQUENCER_SV
`define PC_SEQUENCER_SV

// ============================================================
// FILE    : pc_sequencer.sv
// PROJECT : RISC-V RV32IM — PC Block UVM Testbench
// PURPOSE : PC sequencer — extends riscv_base_sequencer
//           Parameterized with pc_seq_item
//
// ROLE IN UVM FLOW:
//   Sequence ──[start_item/finish_item]──►
//   Sequencer ──[seq_item_export/port]──►
//   Driver
//
// WHY NO EXTRA LOGIC:
//   uvm_sequencer handles all TLM FIFO management,
//   arbitration between multiple sequences, and
//   the get_next_item / item_done handshake internally.
//   Nothing extra is needed for the PC block.
// ============================================================

class pc_sequencer extends riscv_base_sequencer #(pc_seq_item);

    `uvm_component_utils(pc_sequencer)

    // ── Constructor ──────────────────────────────────────────
    function new(string name = "pc_sequencer",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

endclass

`endif // PC_SEQUENCER_SV
