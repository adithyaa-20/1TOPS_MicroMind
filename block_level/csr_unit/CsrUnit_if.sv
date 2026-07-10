`include "header.vh"

// =============================================================================
// CsrUnit_if.sv
// SystemVerilog interface shared by all 3 agents, the DUT and the monitor.
// Signal names match CsrUnit.v exactly (Section 3.1 of the verif plan).
// =============================================================================

interface CsrUnit_if (input wire clk);

    // Reset
    logic                  rst_n = 1'b0;

    // IRQ fabric (Agent 3)
    logic                  irq_software = 1'b0;
    logic                  irq_external = 1'b0;
    logic                  irq_timer = 1'b0;

    // Decode-stage interface (Agent 1)
    logic                  csr_enable;
    logic [11:0]           csr_addr;
    logic [2:0]            funct3;
    logic                  mret;
    logic [31:0]           rd_1;
    logic [4:0]            zimm;
    logic                  csr_imm_sel;

    // TrapHandler interface (Agent 2)
    logic                  exception_taken;
    logic [3:0]            exception_code;
    logic                  interrupt_taken;
    logic [3:0]            interrupt_code;
    logic [31:0]           pc_location;
    logic [31:0]           mtval_data;

    // DUT outputs (sampled by the passive monitor)
    logic [31:0]           mie_bits;
    logic                  global_mie;
    logic [31:0]           csr_rdata;
    logic [31:0]           mret_pc;
    logic [31:0]           trap_pc;

    // Convenience: reconstructs the "csr_wdata_in" value used in the test
    // plan. The DUT resolves rs1/zimm internally via csr_imm_sel; the
    // decode driver always drives csr_imm_sel=0 and places the desired
    // write value directly on rd_1, so csr_wdata_in === rd_1 in this TB.
    function automatic logic [31:0] csr_wdata_in();
        return csr_imm_sel ? {{27{1'b0}}, zimm} : rd_1;
    endfunction

    // Driver clocking block (Agent 1/2/3 drivers drive on negedge to avoid
    // races with the DUT's posedge-triggered sequential logic).
    //
    // NOTE: rst_n is intentionally NOT listed here. It's driven directly
    // via procedural assignment from the virtual sequence's apply_reset()
    // task (vif.rst_n = 1'b0; / = 1'b1;), never through this clocking
    // block. Declaring it as a clocking-block output while nothing ever
    // drives it THROUGH that block, while it's simultaneously driven
    // directly from outside the block, is a dual-driver hazard: the
    // clocking block's own (unwritten, uninitialized) output driver can
    // race against apply_reset()'s direct assignment, particularly right
    // around reset transitions -- exactly where the scoreboard's sparse
    // (~0.05%) mismatches were observed, all showing DUT outputs reading
    // their reset (zero) value unexpectedly.
    clocking drv_cb @(negedge clk);
        output irq_software, irq_external, irq_timer,
               csr_enable, csr_addr, funct3, mret, rd_1, zimm, csr_imm_sel,
               exception_taken, exception_code, interrupt_taken,
               interrupt_code, pc_location, mtval_data;
    endclocking

    // Monitor clocking block: samples right after posedge, once the DUT's
    // registered state and combinational outputs have settled.
    clocking mon_cb @(posedge clk);
        input rst_n, irq_software, irq_external, irq_timer,
              csr_enable, csr_addr, funct3, mret, rd_1, zimm, csr_imm_sel,
              exception_taken, exception_code, interrupt_taken,
              interrupt_code, pc_location, mtval_data,
              mie_bits, global_mie, csr_rdata, mret_pc, trap_pc;
    endclocking

    modport DRIVER  (clocking drv_cb, input clk);
    modport MONITOR (clocking mon_cb, input clk);

    modport DUT (
        input  clk, rst_n, irq_software, irq_external, irq_timer,
               csr_enable, csr_addr, funct3, mret, rd_1, zimm, csr_imm_sel,
               exception_taken, exception_code, interrupt_taken,
               interrupt_code, pc_location, mtval_data,
        output mie_bits, global_mie, csr_rdata, mret_pc, trap_pc
    );

endinterface : CsrUnit_if
