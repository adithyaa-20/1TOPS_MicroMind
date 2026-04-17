`ifndef IDIEREGSITER_SEQUENCER_SV
`define IDIEREGSITER_SEQUENCER_SV

// ============================================================
// FILE    : IdIeRegister_sequencer.sv
// DUT     : IdIeRegister
// PURPOSE : UVM sequencer — parameterised with the block
//           seq_item type. No customisation needed beyond the
//           type parameter; all arbitration is handled by the
//           UVM base class.
// ============================================================

class IdIeRegister_sequencer extends uvm_sequencer #(IdIeRegister_seq_item);

    `uvm_component_utils(IdIeRegister_sequencer)

    function new(string name = "IdIeRegister_sequencer",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        `uvm_info("IDIE_SQR",
            $sformatf("Sequencer %s created", get_full_name()), UVM_HIGH)
    endfunction

endclass : IdIeRegister_sequencer

`endif // IDIEREGSITER_SEQUENCER_SV
