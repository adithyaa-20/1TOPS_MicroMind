`ifndef INST_DECODER_ENV_SV
`define INST_DECODER_ENV_SV
 
// ============================================================
// FILE    : inst_decoder_env.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// PURPOSE : Block-level environment for inst_decoder
//           Inherits: agt.mon.ap_port → sbd.ap_imp
//                     agt.mon.ap_port → cov.analysis_export
// ============================================================
 
class inst_decoder_env extends riscv_base_env #(
    inst_decoder_seq_item,
    inst_decoder_agent,
    inst_decoder_scoreboard,
    inst_decoder_coverage
);
    `uvm_component_utils(inst_decoder_env)
 
    function new(string name = "inst_decoder_env",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction
 
endclass : inst_decoder_env
 
`endif // INST_DECODER_ENV_SV
