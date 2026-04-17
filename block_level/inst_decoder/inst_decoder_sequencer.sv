`ifndef INST_DECODER_SEQUENCER_SV
`define INST_DECODER_SEQUENCER_SV
 
// ============================================================
// FILE    : inst_decoder_sequencer.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// PURPOSE : Block-level sequencer for inst_decoder
//           Extends riscv_base_sequencer — no customization
//           needed. Dedicated file for consistency across
//           all 20 blocks in this project.
// ============================================================
 
class inst_decoder_sequencer extends riscv_base_sequencer #(inst_decoder_seq_item);
 
    `uvm_component_utils(inst_decoder_sequencer)
 
    function new(string name = "inst_decoder_sequencer",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction
 
endclass : inst_decoder_sequencer
 
`endif // INST_DECODER_SEQUENCER_SV
