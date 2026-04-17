`ifndef CU_SEQUENCER_SV
`define CU_SEQUENCER_SV

// ============================================================
// FILE    : cu_sequencer.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// BLOCK   : Control Unit
// PURPOSE : Concrete sequencer for the Control Unit.
//           Parameterises the base sequencer with cu_seq_item.
//           No additional logic required — all arbitration is
//           handled by riscv_base_sequencer / uvm_sequencer.
// ============================================================

class cu_sequencer extends riscv_base_sequencer #(cu_seq_item);

    `uvm_component_utils(cu_sequencer)

    function new(string name = "cu_sequencer",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

endclass : cu_sequencer

`endif // CU_SEQUENCER_SV
