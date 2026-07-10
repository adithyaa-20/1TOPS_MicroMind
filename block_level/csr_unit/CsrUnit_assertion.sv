`include "header.vh"

// =============================================================================
// CsrUnit_assertion.sv
// Implements assertions A01-A16 from Section 6 of the CsrUnit verification
// plan. Bound to the DUT so it has direct visibility of internal regs
// (mstatus_reg, mepc_reg, ... are referenced through the bound scope).
// =============================================================================

module CsrUnit_assertion (
    input wire        clk,
    input wire        rst_n,

    input wire        csr_enable,
    input wire [11:0] csr_addr,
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

    input wire [31:0] mie_bits,
    input wire        global_mie,
    input wire [31:0] csr_rdata,
    input wire [31:0] mret_pc,
    input wire [31:0] trap_pc,

    // needed so A10 can reconstruct the same offset the DUT applies
    input wire [3:0]  exception_code,
    input wire [3:0]  interrupt_code,

    // Rev 2: STEP 0 mux (rd_1/zimm/csr_imm_sel -> internal csr_wdata_in),
    // needed for A19
    input wire [31:0] rd_1,
    input wire [4:0]  zimm,
    input wire        csr_imm_sel,
    input wire [31:0] csr_wdata_in,

    // needed by the corrected (non-vacuous) A08
    input wire        irq_software,
    input wire        irq_timer,
    input wire        irq_external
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
    // NOTE: previously wrapped a TB-side prev_mpie mirror register (itself
    // already one cycle behind mstatus_reg[MPIE_BIT]) in ANOTHER $past(),
    // effectively checking against a value TWO cycles stale instead of
    // one. That only showed up as spurious failures during back-to-back
    // trap/mret activity (e.g. TC44 stress_trap_mret_chain), where the
    // extra cycle of lag becomes visible. Fixed to match A02's pattern:
    // reference $past(mstatus_reg[...]) directly, single delay.
    A06_mie_restore_on_mret: assert property (
        @(posedge clk) disable iff (!rst_n)
        (mret && !trap_entry_active) |=> (mstatus_reg[`MSTATUS_MIE_BIT] == $past(mstatus_reg[`MSTATUS_MPIE_BIT]))
    ) else $error("A06 FAILED: MIE not restored from MPIE on mret");

    // A07: exception in vectored mode still uses base address
    A07_exception_vectored_base: assert property (
        @(posedge clk) disable iff (!rst_n)
        (mtvec_reg[`MTVEC_MODE_BIT] && exception_taken) |->
            (trap_pc == {mtvec_reg[31:2], 2'b00})
    ) else $error("A07 FAILED: exception ignored vectored-mode base address rule");

    // A08: mip write-protection
    // NOTE: the previous version was `(mip_msip_reg == $past(mip_msip_reg)
    // || 1'b1)` -- the `|| 1'b1` makes the whole consequent unconditionally
    // TRUE, so this assertion could never fail no matter what the DUT did
    // (a vacuous check, contributing to the ASSERT coverage gap). Fixed to
    // an actual invariant: mip_* bits must ALWAYS equal the raw IRQ lines
    // from the previous cycle -- every cycle, not just when a CSR write to
    // MIP is attempted -- which is the real proof that software writes
    // (to MIP or anywhere else) have zero effect on these hardware-driven
    // bits.
    A08_mip_write_protect: assert property (
        @(posedge clk) disable iff (!rst_n)
        1'b1 |=> (mip_msip_reg == $past(irq_software) &&
                  mip_mtip_reg == $past(irq_timer)    &&
                  mip_meip_reg == $past(irq_external))
    ) else $error("A08 FAILED: mip bit(s) diverged from hardware-driven IRQ lines (software write leaked through)");

    // A09: mtvec[1] always zero
    A09_mtvec_bit1_zero: assert property (
        @(posedge clk) disable iff (!rst_n) (mtvec_reg[1] == 1'b0)
    ) else $error("A09 FAILED: mtvec[1] is non-zero");

    // A10: vectored trap_pc offset computation
    // NOTE: previously compared trap_pc against just the base address
    // ({mtvec_reg[31:2],2'b00}), but the DUT correctly adds the
    // cause-code offset (cause_code << 2) for vectored interrupts. The
    // assertion only happened to pass when interrupt_code==0 and failed
    // on every other cause code -- i.e. almost always, since interrupt
    // codes are randomized across TC27/33/45/46 etc. Fixed to check the
    // full expected value, offset included, matching the DUT's actual
    // (correct) trap_handler_base + (trap_cause_code << 2) computation.
    A10_trap_pc_vectored: assert property (
        @(posedge clk) disable iff (!rst_n)
        (mtvec_reg[`MTVEC_MODE_BIT] && interrupt_taken) |->
            (trap_pc == (({mtvec_reg[31:2], 2'b00}) + ({28'b0, interrupt_code} << 2)))
    ) else $error("A10 FAILED: vectored trap_pc base+offset incorrect");

    // A11: reset clears mepc/mcause/mtval/mstatus/mie
    A11_reset_clears_regs: assert property (
        @(posedge clk) (!rst_n) |=> (mepc_reg == 32'h0 && mcause_reg == 32'h0 &&
                                      mtval_reg == 32'h0 && mstatus_reg == 32'h0)
    ) else $error("A11 FAILED: reset did not clear mepc/mcause/mtval/mstatus");

    // A12: mcause interrupt bit encoding
    A12_mcause_interrupt_bit: assert property (
        @(posedge clk) disable iff (!rst_n)
        trap_entry_active |=> (mcause_reg[31] == $past(interrupt_taken))
    ) else $error("A12 FAILED: mcause[31] does not match interrupt_taken");

    // A13: unimplemented CSR address reads zero
    A13_unimpl_csr_reads_zero: assert property (
        @(posedge clk) disable iff (!rst_n)
        !(csr_addr inside {`ADDR_MSTATUS, `ADDR_MIE, `ADDR_MTVEC, `ADDR_MSCRATCH,
                            `ADDR_MEPC, `ADDR_MCAUSE, `ADDR_MTVAL, `ADDR_MIP})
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
    // NOTE: same double-delay bug as A06 (see note above) -- fixed the
    // same way, referencing $past(mstatus_reg[MIE_BIT]) directly instead
    // of a TB-side prev_mie mirror wrapped in another $past().
    A16_mpie_save_on_trap: assert property (
        @(posedge clk) disable iff (!rst_n)
        trap_entry_active |=> (mstatus_reg[`MSTATUS_MPIE_BIT] == $past(mstatus_reg[`MSTATUS_MIE_BIT]))
    ) else $error("A16 FAILED: MPIE did not capture previous MIE on trap entry");

    // A19 (Rev 2, new): STEP 0 mux invariant.
    //   csr_imm_sel=0 -> csr_wdata_in must equal rd_1 exactly (F23)
    //   csr_imm_sel=1 -> csr_wdata_in must equal zero-extended zimm,
    //                    with zero influence from rd_1 (F24)
    // This directly covers plan section 9.2 fail conditions #2-#4
    // (zero-extension violated / rd_1 leakage / zimm leakage).
    //
    // NOTE: originally an `always_comb` immediate check. csr_wdata_in is
    // a SEPARATE continuous assignment derived from csr_imm_sel/rd_1/
    // zimm (not updated atomically with them), so an always_comb block
    // referencing all four signals can re-trigger and sample on an
    // intermediate delta-cycle -- after rd_1/zimm/csr_imm_sel have
    // updated via the driver's non-blocking assignment but before
    // csr_wdata_in's own continuous assignment has recomputed to match.
    // This produced false failures on nearly every cycle of TC49 (which
    // drives a new mux selection every negedge with no settle() gap).
    // Every other assertion in this file avoids this by being a CLOCKED
    // concurrent assertion, which waits for full delta-cycle settling
    // before sampling; A19 now does the same instead of being the one
    // exception.
    A19_mux_imm_sel0_rd1_passthrough: assert property (
        @(posedge clk) disable iff (!rst_n)
        (csr_imm_sel == 1'b0) |-> (csr_wdata_in == rd_1)
    ) else $error("A19 FAILED: csr_imm_sel=0 but csr_wdata_in != rd_1 (mux leakage)");

    A19_mux_imm_sel1_zimm_zeroext: assert property (
        @(posedge clk) disable iff (!rst_n)
        (csr_imm_sel == 1'b1) |-> (csr_wdata_in == {27'b0, zimm})
    ) else $error("A19 FAILED: csr_imm_sel=1 but csr_wdata_in != zero-extended zimm (upper bits or rd_1 leakage)");

endmodule : CsrUnit_assertion
