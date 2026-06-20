`ifndef INSTRUCTIONDECODER_SEQUENCER_SV
`define INSTRUCTIONDECODER_SEQUENCER_SV

class InstructionDecoder_sequencer extends uvm_sequencer #(InstructionDecoder_seq_item);
    `uvm_component_utils(InstructionDecoder_sequencer)

    function new(string name = "InstructionDecoder_sequencer",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

endclass : InstructionDecoder_sequencer

`endif // INSTRUCTIONDECODER_SEQUENCER_SV
