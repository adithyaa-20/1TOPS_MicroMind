`ifndef CU_ENV_SV
`define CU_ENV_SV

// ============================================================
// FILE    : cu_env.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// BLOCK   : Control Unit
// PURPOSE : Concrete UVM environment for the Control Unit.
//           Instantiates cu_agent, cu_scoreboard, cu_coverage
//           and inherits all connection logic from
//           riscv_base_env (monitor → scoreboard + coverage).
// ============================================================

class cu_env extends riscv_base_env #(
    .REQ  (cu_seq_item),
    .AGT  (cu_agent),
    .SBD  (cu_scoreboard),
    .COV  (cu_coverage)
);

    `uvm_component_utils(cu_env)

    function new(string name = "cu_env",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

endclass : cu_env

`endif // CU_ENV_SV
