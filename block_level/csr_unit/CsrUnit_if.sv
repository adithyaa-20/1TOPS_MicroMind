`include "header.vh"

// =============================================================================
// CsrUnit_if.sv
// SystemVerilog interface shared by all 3 agents, the DUT and the monitor.
// Signal names match CsrUnit.v exactly.
//
// RTL-sync changes:
//   * instret_commit added (new DUT input driving the minstret counter).
//   * All TB-driven inputs now have a defined initial value (0) so the
//     counter assertions / model never see X before the first driven item.
// =============================================================================

interface CsrUnit_if (input wire clk);

    // Reset (driven directly from vseq apply_reset(), never via a clocking block)
    logic                  rst_n = 1'b0;

    // IRQ fabric (Agent 3)
    logic                  irq_software = 1'b0;
    logic                  irq_external = 1'b0;
    logic                  irq_timer    = 1'b0;

    // Decode-stage interface (Agent 1)
    logic                  csr_enable     = 1'b0;
    logic [11:0]           csr_addr       = 12'h0;
    logic [2:0]            funct3         = 3'b0;
    logic                  mret           = 1'b0;
    logic [31:0]           rd_1           = 32'h0;
    logic [4:0]            zimm           = 5'h0;
    logic                  csr_imm_sel    = 1'b0;
    logic                  instret_commit = 1'b0;   // NEW: retire pulse for minstret

    // TrapHandler interface (Agent 2)
    logic                  exception_taken = 1'b0;
    logic [3:0]            exception_code  = 4'h0;
    logic                  interrupt_taken = 1'b0;
    logic [3:0]            interrupt_code  = 4'h0;
    logic [31:0]           pc_location     = 32'h0;
    logic [31:0]           mtval_data      = 32'h0;

    // DUT outputs (sampled by the passive monitor)
    logic [31:0]           mie_bits;
    logic                  global_mie;
    logic [31:0]           csr_rdata;
    logic [31:0]           mret_pc;
    logic [31:0]           trap_pc;

    // Mirror of the DUT's internal rs1/zimm mux (STEP 0)
    function automatic logic [31:0] csr_wdata_in();
        return csr_imm_sel ? {{27{1'b0}}, zimm} : rd_1;
    endfunction

    // Driver clocking block: drives on negedge, away from DUT posedge logic.
    clocking drv_cb @(negedge clk);
        output irq_software, irq_external, irq_timer,
               csr_enable, csr_addr, funct3, mret, rd_1, zimm, csr_imm_sel,
               instret_commit,
               exception_taken, exception_code, interrupt_taken,
               interrupt_code, pc_location, mtval_data;
    endclocking

    // Monitor clocking block: default #1step input skew (pre-edge values).
    clocking mon_cb @(posedge clk);
        input rst_n, irq_software, irq_external, irq_timer,
              csr_enable, csr_addr, funct3, mret, rd_1, zimm, csr_imm_sel,
              instret_commit,
              exception_taken, exception_code, interrupt_taken,
              interrupt_code, pc_location, mtval_data,
              mie_bits, global_mie, csr_rdata, mret_pc, trap_pc;
    endclocking

    modport DRIVER  (clocking drv_cb, input clk);
    modport MONITOR (clocking mon_cb, input clk);

    modport DUT (
        input  clk, rst_n, irq_software, irq_external, irq_timer,
               csr_enable, csr_addr, funct3, mret, rd_1, zimm, csr_imm_sel,
               instret_commit,
               exception_taken, exception_code, interrupt_taken,
               interrupt_code, pc_location, mtval_data,
        output mie_bits, global_mie, csr_rdata, mret_pc, trap_pc
    );

endinterface : CsrUnit_if
