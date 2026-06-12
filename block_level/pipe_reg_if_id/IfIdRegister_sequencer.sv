`ifndef IFIDREGISTER_SEQENCER_SV
`define IFIDREGISTER_SEQUENCER_SV

//`include "uvm_macros.svh"
//import uvm_pkg::*;

class IfIdRegister_sequencer extends uvm_sequencer #(IfIdRegister_seq_item);
    `uvm_component_utils(IfIdRegister_sequencer)

    function new(string name = "IfIdRegister_sequencer",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

endclass : IfIdRegister_sequencer

`endif // IFIDREGISTER_SEQUENCER_SV
