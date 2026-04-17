`ifndef CU_AGENT_SV
`define CU_AGENT_SV

// ============================================================
// FILE    : cu_agent.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// BLOCK   : Control Unit
// PURPOSE : Concrete UVM agent for the Control Unit.
//           Parameterises riscv_base_agent with the four
//           CU-specific component types.
//           All structural and connectivity logic is
//           inherited from riscv_base_agent.
// ============================================================

class cu_agent extends riscv_base_agent #(
    .REQ  (cu_seq_item),
    .SQR  (cu_sequencer),
    .DRV  (cu_driver),
    .MON  (cu_monitor)
);

    `uvm_component_utils(cu_agent)

    function new(string name = "cu_agent",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

endclass : cu_agent

`endif // CU_AGENT_SV
