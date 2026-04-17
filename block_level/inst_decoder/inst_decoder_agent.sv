`ifndef INST_DECODER_AGENT_SV
`define INST_DECODER_AGENT_SV
 
// ============================================================
// FILE    : inst_decoder_agent.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// PURPOSE : Block-level agent for inst_decoder
// ============================================================
 
class inst_decoder_agent extends riscv_base_agent #(
    inst_decoder_seq_item,
    inst_decoder_sequencer,
    inst_decoder_driver,
    inst_decoder_monitor
);
    `uvm_component_utils(inst_decoder_agent)
 
    function new(string name = "inst_decoder_agent",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction
 
endclass : inst_decoder_agent
 
`endif // INST_DECODER_AGENT_SV
 
