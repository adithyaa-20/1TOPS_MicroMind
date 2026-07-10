`include "header.vh"

// =============================================================================
// CsrUnit_scoreboard.sv
// csr_scoreboard — cycle-accurate software golden reference model
// (Section 3.2). Subscribed to the monitor's sb_ap analysis port.
// Maintains its own copy of all 8 CSRs + 3 mip flops, applies the same
// 4-level priority logic as the RTL, and compares its predicted outputs
// against what the monitor observed on the *previous* cycle (the model
// is updated one cycle ahead of comparison to line up with DUT's
// registered state, per Section 3.3).
//
// IMPORTANT TIMING NOTE: CsrUnit_if's mon_cb clocking block samples its
// "input" signals (i.e. the DUT's outputs: csr_rdata, mret_pc, trap_pc,
// mie_bits, global_mie) using the default #1step input skew. That means
// each monitored txn's outputs reflect the DUT's REGISTERED state as it
// existed just BEFORE the current posedge -- i.e. the state produced by
// the PREVIOUS cycle's update, not the update this same txn's inputs are
// about to cause. Comparing update_model(t) followed immediately by
// check_outputs(t) against the SAME txn therefore compares the model's
// brand-new prediction against the DUT's stale (pre-update) output and
// is off by exactly one clock cycle. The fix is to check first (against
// the model state left over from the previous write() call), THEN
// advance the model with this cycle's inputs for the next comparison.
// =============================================================================

class csr_scoreboard extends uvm_subscriber #(csr_mon_txn);
    `uvm_component_utils(csr_scoreboard)

    // software mirror of DUT state
    bit [31:0] mstatus_m, mie_m, mtvec_m, mscratch_m, mepc_m, mcause_m, mtval_m;
    bit        mip_msip_m, mip_mtip_m, mip_meip_m;

    int unsigned num_checked;
    int unsigned num_errors;

    csr_mon_txn prev_txn;
    bit         have_prev;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void reset_model();
        mstatus_m = 32'h0; mie_m = 32'h0; mtvec_m = 32'h0; mscratch_m = 32'h0;
        mepc_m = 32'h0; mcause_m = 32'h0; mtval_m = 32'h0;
        mip_msip_m = 1'b0; mip_mtip_m = 1'b0; mip_meip_m = 1'b0;
    endfunction

    function bit [31:0] mip_value();
        return {20'b0, mip_meip_m, 3'b0, mip_mtip_m, 3'b0, mip_msip_m, 3'b0};
    endfunction

    function bit [31:0] read_csr(bit [11:0] addr);
        case (addr)
            `ADDR_MSTATUS:  return mstatus_m;
            `ADDR_MIE:      return mie_m;
            `ADDR_MTVEC:    return mtvec_m;
            `ADDR_MSCRATCH: return mscratch_m;
            `ADDR_MEPC:     return mepc_m;
            `ADDR_MCAUSE:   return mcause_m;
            `ADDR_MTVAL:    return mtval_m;
            `ADDR_MIP:      return mip_value();
            default:        return 32'h0;
        endcase
    endfunction

    function bit [31:0] compute_next(bit [11:0] addr, bit [1:0] op, bit [31:0] wdata);
        bit [31:0] cur = read_csr(addr);
        case (op)
            `CSR_OP_WRITE: return wdata;
            `CSR_OP_SET:   return cur | wdata;
            `CSR_OP_CLEAR: return cur & ~wdata;
            default:       return cur;
        endcase
    endfunction

    // Applies one cycle's worth of update to the software model, given the
    // txn that was driven on the PREVIOUS clk edge (this txn's inputs are
    // what produce the DUT's *next* registered state).
    function void update_model(csr_mon_txn t);
        bit trap_active = t.exception_taken | t.interrupt_taken;

        // hardware-driven mip bits, every cycle
        mip_msip_m = t.irq_software;
        mip_mtip_m = t.irq_timer;
        mip_meip_m = t.irq_external;

        if (!t.rst_n) begin
            reset_model();
        end
        else if (trap_active) begin
            mepc_m   = t.pc_location;
            mcause_m = {t.interrupt_taken, 27'b0, (t.interrupt_taken ? t.interrupt_code : t.exception_code)};
            mtval_m  = t.mtval_data;
            mstatus_m[`MSTATUS_MPIE_BIT] = mstatus_m[`MSTATUS_MIE_BIT];
            mstatus_m[`MSTATUS_MIE_BIT]  = 1'b0;
        end
        else if (t.mret) begin
            mstatus_m[`MSTATUS_MIE_BIT]  = mstatus_m[`MSTATUS_MPIE_BIT];
            mstatus_m[`MSTATUS_MPIE_BIT] = 1'b1;
        end
        else if (t.csr_enable) begin
            bit [31:0] nv = compute_next(t.csr_addr, t.funct3[1:0], t.csr_wdata_in);
            case (t.csr_addr)
                `ADDR_MSTATUS:  mstatus_m  = nv;
                `ADDR_MIE:      mie_m      = nv;
                `ADDR_MTVEC:    mtvec_m    = {nv[31:2], 1'b0, nv[0]}; // bit[1] forced 0
                `ADDR_MSCRATCH: mscratch_m = nv;
                `ADDR_MEPC:     mepc_m     = {nv[31:2], 2'b00};       // word-aligned
                `ADDR_MCAUSE:   mcause_m   = nv;
                `ADDR_MTVAL:    mtval_m    = nv;
                default: ; // MIP or unimplemented -> no-op
            endcase
        end
        // else: no-op, model unchanged
    endfunction

    // Predicted combinational outputs given the CURRENT (pre-update) state
    // and the CURRENT-cycle txn (for csr_rdata address and trap_pc inputs).
    // Called BEFORE update_model() so it reflects the DUT's registered
    // state as of the end of the PREVIOUS cycle -- matching what mon_cb's
    // #1step input skew actually captured for this txn's outputs.
    function void check_outputs(csr_mon_txn t);
        bit [31:0] exp_rdata, exp_trap_pc, exp_mret_pc, exp_mie_bits;
        bit        exp_global_mie;
        bit [31:0] base;
        bit        is_vectored;
        bit [31:0] cause_code;

        exp_rdata      = read_csr(t.csr_addr);
        exp_mret_pc    = mepc_m;
        exp_mie_bits   = mie_m;
        exp_global_mie = mstatus_m[`MSTATUS_MIE_BIT];

        base       = {mtvec_m[31:2], 2'b00};
        is_vectored   = mtvec_m[`MTVEC_MODE_BIT];
        cause_code = t.interrupt_taken ? t.interrupt_code : t.exception_code;

        if (is_vectored && t.interrupt_taken)
            exp_trap_pc = base + (cause_code << 2);
        else
            exp_trap_pc = base;

        num_checked++;

        if (exp_rdata !== t.csr_rdata) begin
            num_errors++;
            `uvm_error("SB", $sformatf(
                "csr_rdata mismatch addr=0x%0h exp=0x%08h act=0x%08h", t.csr_addr, exp_rdata, t.csr_rdata))
        end
        if (exp_mret_pc !== t.mret_pc) begin
            num_errors++;
            `uvm_error("SB", $sformatf("mret_pc mismatch exp=0x%08h act=0x%08h", exp_mret_pc, t.mret_pc))
        end
        if (exp_trap_pc !== t.trap_pc) begin
            num_errors++;
            `uvm_error("SB", $sformatf("trap_pc mismatch exp=0x%08h act=0x%08h", exp_trap_pc, t.trap_pc))
        end
        if (exp_mie_bits !== t.mie_bits) begin
            num_errors++;
            `uvm_error("SB", $sformatf("mie_bits mismatch exp=0x%08h act=0x%08h", exp_mie_bits, t.mie_bits))
        end
        if (exp_global_mie !== t.global_mie) begin
            num_errors++;
            `uvm_error("SB", $sformatf("global_mie mismatch exp=%0b act=%0b", exp_global_mie, t.global_mie))
        end
        if ($isunknown(t.csr_rdata) || $isunknown(t.mret_pc) || $isunknown(t.trap_pc) ||
            $isunknown(t.mie_bits) || $isunknown(t.global_mie)) begin
            num_errors++;
            `uvm_error("SB", "X/Z detected on a CSR output (see A14)")
        end
    endfunction

    function void write(csr_mon_txn t);
    // CsrUnit's reset is asynchronous (posedge clk or negedge rst_n), so
    // DUT registers clear the INSTANT rst_n goes low -- not on the next
    // clock edge. Our monitor only samples once per posedge, so on the
    // first sampled cycle where t.rst_n reads 0, the real DUT registers
    // have already been zero for up to a full cycle by the time mon_cb's
    // #1step sample captures them. Checking first against the stale
    // pre-reset model state produces a spurious exp=<real>, act=0
    // mismatch -- exactly what's been showing up in regression.
    //
    // Fix: on the reset-transition cycle, update the model FIRST so it
    // mirrors the DUT's async clear before comparing. Every other cycle
    // keeps the normal check-then-update order that lines up with
    // mon_cb's skew.
    	if (!t.rst_n) begin
        	update_model(t);
        	check_outputs(t);
   	end
   	else begin
        	check_outputs(t);
        	update_model(t);
    	end
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("SB", $sformatf("Scoreboard: %0d checked, %0d errors",
                                   num_checked, num_errors), UVM_LOW)
        if (num_errors == 0)
            `uvm_info("SB", "SCOREBOARD: PASS", UVM_LOW)
        else
            `uvm_error("SB", $sformatf("SCOREBOARD: FAIL (%0d mismatches)", num_errors))
    endfunction

endclass : csr_scoreboard
