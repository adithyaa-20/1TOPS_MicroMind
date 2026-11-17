`include "header.vh"

// =============================================================================
// CsrUnit_assertion.sv
// Assertions A01-A25, bound to CsrUnit.
//
// RTL-sync changes:
//   A07 / A10 : vectored mode no longer exists.  They now check the REAL
//               behaviour: every exception / interrupt targets the mtvec base.
//   A09b      : mtvec[0] (MODE) is always 0.
//   A11       : reset also clears mcycle / minstret.
//   A13       : counter addresses are now implemented (no longer "unimpl").
//   A17 (new) : mstatus read always returns MPP = 2'b11.
//   A18 (new) : only MIE/MPIE are ever stored in mstatus_reg.
//   A20 (new) : mcycle increments by 1 every cycle (unless written).
//   A21 (new) : minstret increments by instret_commit (unless written).
//   A22 (new) : accepted CSRRW to mcycle lands in the low word.
//   A24 (new) : accepted CSRRW to minstret lands in the low word.
//   A23 (new) : mret_pc == mepc always.
//   A25 (new) : trap_pc == mtvec base always (direct mode only).
// =============================================================================

module CsrUnit_assertion (
    input wire        clk,
    input wire        rst_n,

    input wire        csr_enable,
    input wire [11:0] csr_addr,
    input wire [2:0]  funct3,
    input wire        mret,

    input wire        exception_taken,
    input wire        interrupt_taken,
    input wire [31:0] pc_location,

    // DUT-internal state, connected via bind port map in tb_top
    input wire [31:0] mstatus_reg,
    input wire [31:0] mepc_reg,
    input wire [31:0] mcause_reg,
    input wire [31:0] mtval_reg,
    input wire [31:0] mtvec_reg,
    input wire        mip_msip_reg,
    input wire        mip_mtip_reg,
    input wire        mip_meip_reg,
    input wire [63:0] mcycle_reg,
    input wire [63:0] minstret_reg,

    input wire [31:0] mie_bits,
    input wire        global_mie,
    input wire [31:0] csr_rdata,
    input wire [31:0] mret_pc,
    input wire [31:0] trap_pc,

    input wire [3:0]  exception_code,
    input wire [3:0]  interrupt_code,

    // STEP 0 mux
    input wire [31:0] rd_1,
    input wire [4:0]  zimm,
    input wire        csr_imm_sel,
    input wire [31:0] csr_wdata_in,

    input wire        irq_software,
    input wire        irq_timer,
    input wire        irq_external,

    // NEW: retire pulse
    input wire        instret_commit
);

    wire trap_entry_active = exception_taken | interrupt_taken;

    // A01: trap priority over csr write
    property p_a01_trap_over_write;
        @(posedge clk) disable iff (!rst_n)
        (trap_entry_active && csr_enable) |=> (mepc_reg == $past(pc_location));
    endproperty
    A01_trap_over_write: assert property (p_a01_trap_over_write)
        else $error("A01 FAILED: trap did not take priority over CSR write");

    // A02: mret priority over csr write
    property p_a02_mret_over_write;
        @(posedge clk) disable iff (!rst_n)
        (mret && csr_enable && !trap_entry_active) |=>
            (mstatus_reg[`MSTATUS_MIE_BIT] == $past(mstatus_reg[`MSTATUS_MPIE_BIT]));
    endproperty
    A02_mret_over_write: assert property (p_a02_mret_over_write)
        else $error("A02 FAILED: mret did not take priority over CSR write");

    // A03: mepc capture on exception
    A03_mepc_on_exception: assert property (
        @(posedge clk) disable iff (!rst_n)
        exception_taken |=> (mepc_reg == $past(pc_location))
    ) else $error("A03 FAILED: mepc did not capture pc_location on exception");

    // A04: MIE cleared on trap entry
    A04_mie_clear_on_trap: assert property (
        @(posedge clk) disable iff (!rst_n)
        trap_entry_active |=> (mstatus_reg[`MSTATUS_MIE_BIT] == 1'b0)
    ) else $error("A04 FAILED: MIE not cleared after trap entry");

    // A05: MPIE set to 1 on mret
    A05_mpie_set_on_mret: assert property (
        @(posedge clk) disable iff (!rst_n)
        (mret && !trap_entry_active) |=> (mstatus_reg[`MSTATUS_MPIE_BIT] == 1'b1)
    ) else $error("A05 FAILED: MPIE not set to 1 after mret");

    // A06: MIE restored from MPIE on mret
    A06_mie_restore_on_mret: assert property (
        @(posedge clk) disable iff (!rst_n)
        (mret && !trap_entry_active) |=> (mstatus_reg[`MSTATUS_MIE_BIT] == $past(mstatus_reg[`MSTATUS_MPIE_BIT]))
    ) else $error("A06 FAILED: MIE not restored from MPIE on mret");

    // A07 (updated): exceptions always target the mtvec base (direct mode only)
    A07_exception_direct_base: assert property (
        @(posedge clk) disable iff (!rst_n)
        exception_taken |-> (trap_pc == {mtvec_reg[31:2], 2'b00})
    ) else $error("A07 FAILED: exception trap_pc != mtvec base");

    // A08: mip bits always equal the raw IRQ lines of the previous cycle
    A08_mip_write_protect: assert property (
        @(posedge clk) disable iff (!rst_n)
        1'b1 |=> (mip_msip_reg == $past(irq_software) &&
                  mip_mtip_reg == $past(irq_timer)    &&
                  mip_meip_reg == $past(irq_external))
    ) else $error("A08 FAILED: mip bit(s) diverged from hardware-driven IRQ lines");

    // A09: mtvec[1] always zero
    A09_mtvec_bit1_zero: assert property (
        @(posedge clk) disable iff (!rst_n) (mtvec_reg[1] == 1'b0)
    ) else $error("A09 FAILED: mtvec[1] is non-zero");

    // A09b (new): mtvec[0] (MODE) hardwired to 0 -> vectored mode can never stick
    A09b_mtvec_mode_direct: assert property (
        @(posedge clk) disable iff (!rst_n) (mtvec_reg[`MTVEC_MODE_BIT] == 1'b0)
    ) else $error("A09b FAILED: mtvec.MODE is non-zero (vectored mode must be disabled)");

    // A10 (updated): interrupts ALSO target the mtvec base (no cause offset)
    A10_trap_pc_interrupt_direct: assert property (
        @(posedge clk) disable iff (!rst_n)
        interrupt_taken |-> (trap_pc == {mtvec_reg[31:2], 2'b00})
    ) else $error("A10 FAILED: interrupt trap_pc != mtvec base (vectored offset leaked in)");

    // A11 (updated): reset clears mepc/mcause/mtval/mstatus and the counters
    A11_reset_clears_regs: assert property (
        @(posedge clk) (!rst_n) |=> (mepc_reg == 32'h0 && mcause_reg == 32'h0 &&
                                      mtval_reg == 32'h0 && mstatus_reg == 32'h0 &&
                                      mcycle_reg == 64'h0 && minstret_reg == 64'h0)
    ) else $error("A11 FAILED: reset did not clear mepc/mcause/mtval/mstatus/counters");

    // A12: mcause interrupt bit encoding
    A12_mcause_interrupt_bit: assert property (
        @(posedge clk) disable iff (!rst_n)
        trap_entry_active |=> (mcause_reg[31] == $past(interrupt_taken))
    ) else $error("A12 FAILED: mcause[31] does not match interrupt_taken");

    // A13 (updated): truly unimplemented CSR addresses read zero
    A13_unimpl_csr_reads_zero: assert property (
        @(posedge clk) disable iff (!rst_n)
        !(csr_addr inside {`ADDR_MSTATUS, `ADDR_MIE, `ADDR_MTVEC, `ADDR_MSCRATCH,
                            `ADDR_MEPC, `ADDR_MCAUSE, `ADDR_MTVAL, `ADDR_MIP,
                            `ADDR_MCYCLE, `ADDR_MCYCLEH, `ADDR_MINSTRET, `ADDR_MINSTRETH})
        |-> (csr_rdata == 32'h0)
    ) else $error("A13 FAILED: unimplemented CSR address did not read zero");

    // A14: no X/Z on any output
    A14_no_xz_outputs: assert property (
        @(posedge clk) disable iff (!rst_n)
        (!$isunknown(csr_rdata) && !$isunknown(mret_pc) && !$isunknown(trap_pc) &&
         !$isunknown(mie_bits)  && !$isunknown(global_mie))
    ) else $error("A14 FAILED: X/Z detected on a CSR output");

    // A15: mepc word-alignment on software write
    A15_mepc_alignment: assert property (
        @(posedge clk) disable iff (!rst_n)
        (csr_enable && csr_addr == `ADDR_MEPC && !trap_entry_active && !mret) |=>
            (mepc_reg[1:0] == 2'b00)
    ) else $error("A15 FAILED: mepc not word-aligned after software write");

    // A16: MPIE save on trap = old MIE
    A16_mpie_save_on_trap: assert property (
        @(posedge clk) disable iff (!rst_n)
        trap_entry_active |=> (mstatus_reg[`MSTATUS_MPIE_BIT] == $past(mstatus_reg[`MSTATUS_MIE_BIT]))
    ) else $error("A16 FAILED: MPIE did not capture previous MIE on trap entry");

    // A17 (new): mstatus.MPP reads back as 2'b11 regardless of writes
    A17_mstatus_mpp_forced: assert property (
        @(posedge clk) disable iff (!rst_n)
        (csr_addr == `ADDR_MSTATUS) |-> (csr_rdata[12:11] == 2'b11)
    ) else $error("A17 FAILED: mstatus read does not show MPP == 2'b11");

    // A18 (new): only MIE (bit3) / MPIE (bit7) are ever stored in mstatus_reg
    A18_mstatus_only_mie_mpie: assert property (
        @(posedge clk) disable iff (!rst_n)
        ((mstatus_reg & ~32'h0000_0088) == 32'h0)
    ) else $error("A18 FAILED: mstatus_reg holds bits other than MIE/MPIE");

    // A19 (Rev 2): STEP 0 mux invariants
    A19_mux_imm_sel0_rd1_passthrough: assert property (
        @(posedge clk) disable iff (!rst_n)
        (csr_imm_sel == 1'b0) |-> (csr_wdata_in == rd_1)
    ) else $error("A19 FAILED: csr_imm_sel=0 but csr_wdata_in != rd_1 (mux leakage)");

    A19_mux_imm_sel1_zimm_zeroext: assert property (
        @(posedge clk) disable iff (!rst_n)
        (csr_imm_sel == 1'b1) |-> (csr_wdata_in == {27'b0, zimm})
    ) else $error("A19 FAILED: csr_imm_sel=1 but csr_wdata_in != zero-extended zimm");

    // A20 (new): mcycle counts every cycle unless a CSR access targets it
    A20_mcycle_increments: assert property (
        @(posedge clk) disable iff (!rst_n)
        !(csr_enable && (csr_addr == `ADDR_MCYCLE || csr_addr == `ADDR_MCYCLEH))
        |=> (mcycle_reg == $past(mcycle_reg) + 64'd1)
    ) else $error("A20 FAILED: mcycle did not increment by 1");

    // A21 (new): minstret advances by instret_commit unless a CSR access targets it
    A21_minstret_increments: assert property (
        @(posedge clk) disable iff (!rst_n)
        !(csr_enable && (csr_addr == `ADDR_MINSTRET || csr_addr == `ADDR_MINSTRETH))
        |=> (minstret_reg == $past(minstret_reg) + {63'b0, $past(instret_commit)})
    ) else $error("A21 FAILED: minstret did not follow instret_commit");

    // A22 (new): accepted CSRRW to mcycle lands in the low word
    A22_mcycle_write_lands: assert property (
        @(posedge clk) disable iff (!rst_n)
        (csr_enable && !trap_entry_active && !mret &&
         csr_addr == `ADDR_MCYCLE && funct3[1:0] == `CSR_OP_WRITE)
        |=> (mcycle_reg[31:0] == $past(csr_wdata_in))
    ) else $error("A22 FAILED: CSRRW to mcycle did not land");

    // A24 (new): accepted CSRRW to minstret lands in the low word
    A24_minstret_write_lands: assert property (
        @(posedge clk) disable iff (!rst_n)
        (csr_enable && !trap_entry_active && !mret &&
         csr_addr == `ADDR_MINSTRET && funct3[1:0] == `CSR_OP_WRITE)
        |=> (minstret_reg[31:0] == $past(csr_wdata_in))
    ) else $error("A24 FAILED: CSRRW to minstret did not land");

    // A23 (new): mret_pc is always mepc
    A23_mret_pc_is_mepc: assert property (
        @(posedge clk) disable iff (!rst_n) (mret_pc == mepc_reg)
    ) else $error("A23 FAILED: mret_pc != mepc");

    // A25 (new): trap_pc is always the mtvec base (direct mode only)
    A25_trap_pc_always_base: assert property (
        @(posedge clk) disable iff (!rst_n) (trap_pc == {mtvec_reg[31:2], 2'b00})
    ) else $error("A25 FAILED: trap_pc != mtvec base");

endmodule : CsrUnit_assertion
