`include "header.vh"

// =============================================================================
// CsrUnit_scoreboard.sv
// Cycle-accurate golden model of the UPDATED CsrUnit RTL.
//
// RTL-sync changes vs. the previous model:
//   * mtvec: MODE hardwired to 0 -> {nv[31:2], 2'b00}; trap_pc is ALWAYS the
//     mtvec base (vectored computation removed).
//   * mstatus: only MIE (bit 3) and MPIE (bit 7) are stored; reads return
//     MPP (bits 12:11) forced to 2'b11.
//   * mcycle / minstret (64-bit) modelled, with CSR reads on 0xB00/0xB80/
//     0xB02/0xB82.  mcycle++ every cycle out of reset; minstret++ when
//     instret_commit.  A software write overrides ONLY the addressed 32-bit
//     half (the other half still takes the 64-bit increment/carry) --
//     exactly like the RTL's last-NBA-wins behaviour.
//   * Counters are NOT touched by trap/mret priority (increment is outside
//     the priority chain), but the CSR WRITE is blocked by trap/mret.
//
// Timing: check first (against state from previous cycle), then advance the
// model.  During reset the order is reversed (async reset clears instantly).
// =============================================================================

class csr_scoreboard extends uvm_subscriber #(csr_mon_txn);
    `uvm_component_utils(csr_scoreboard)

    // software mirror of DUT state
    bit [31:0] mstatus_m, mie_m, mtvec_m, mscratch_m, mepc_m, mcause_m, mtval_m;
    bit        mip_msip_m, mip_mtip_m, mip_meip_m;
    bit [63:0] mcycle_m, minstret_m;

    int unsigned num_checked;
    int unsigned num_errors;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void reset_model();
        mstatus_m = 32'h0; mie_m = 32'h0; mtvec_m = 32'h0; mscratch_m = 32'h0;
        mepc_m = 32'h0; mcause_m = 32'h0; mtval_m = 32'h0;
        mip_msip_m = 1'b0; mip_mtip_m = 1'b0; mip_meip_m = 1'b0;
        mcycle_m = 64'd0; minstret_m = 64'd0;
    endfunction

    function bit [31:0] mip_value();
        return {20'b0, mip_meip_m, 3'b0, mip_mtip_m, 3'b0, mip_msip_m, 3'b0};
    endfunction

    function bit [31:0] read_csr(bit [11:0] addr);
        case (addr)
            // MPP (bits 12:11) is hardwired to 2'b11 on reads
            `ADDR_MSTATUS:   return {mstatus_m[31:13], 2'b11, mstatus_m[10:0]};
            `ADDR_MIE:       return mie_m;
            `ADDR_MTVEC:     return mtvec_m;
            `ADDR_MSCRATCH:  return mscratch_m;
            `ADDR_MEPC:      return mepc_m;
            `ADDR_MCAUSE:    return mcause_m;
            `ADDR_MTVAL:     return mtval_m;
            `ADDR_MIP:       return mip_value();
            `ADDR_MCYCLE:    return mcycle_m[31:0];
            `ADDR_MCYCLEH:   return mcycle_m[63:32];
            `ADDR_MINSTRET:  return minstret_m[31:0];
            `ADDR_MINSTRETH: return minstret_m[63:32];
            default:         return 32'h0;
        endcase
    endfunction

    // op==2'b00 (or anything else) returns the current value, as in the RTL
    function bit [31:0] compute_next(bit [11:0] addr, bit [1:0] op, bit [31:0] wdata);
        bit [31:0] cur = read_csr(addr);
        case (op)
            `CSR_OP_WRITE: return wdata;
            `CSR_OP_SET:   return cur | wdata;
            `CSR_OP_CLEAR: return cur & ~wdata;
            default:       return cur;
        endcase
    endfunction

    // Advance the model by one clock using this cycle's inputs.
    function void update_model(csr_mon_txn t);
        bit        trap_active = t.exception_taken | t.interrupt_taken;
        bit [63:0] mcycle_n, minstret_n;

        if (!t.rst_n) begin
            reset_model();
        end
        else begin
            // free-running counters (RTL increments outside the priority chain)
            mcycle_n   = mcycle_m + 64'd1;
            minstret_n = t.instret_commit ? (minstret_m + 64'd1) : minstret_m;

            if (trap_active) begin
                mepc_m   = t.pc_location;
                mcause_m = {t.interrupt_taken, 27'b0,
                            (t.interrupt_taken ? t.interrupt_code : t.exception_code)};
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
                    // only MIE / MPIE are stored; MPP is forced on read
                    `ADDR_MSTATUS: begin
                        mstatus_m[`MSTATUS_MIE_BIT]  = nv[`MSTATUS_MIE_BIT];
                        mstatus_m[`MSTATUS_MPIE_BIT] = nv[`MSTATUS_MPIE_BIT];
                    end
                    `ADDR_MIE:      mie_m      = nv;
                    // MODE hardwired to 0 (direct only), bit[1] reserved -> 0
                    `ADDR_MTVEC:    mtvec_m    = {nv[31:2], 2'b00};
                    `ADDR_MSCRATCH: mscratch_m = nv;
                    `ADDR_MEPC:     mepc_m     = {nv[31:2], 2'b00};
                    `ADDR_MCAUSE:   mcause_m   = nv;
                    `ADDR_MTVAL:    mtval_m    = nv;
                    // counter writes override only the addressed half
                    `ADDR_MCYCLE:    mcycle_n[31:0]    = nv;
                    `ADDR_MCYCLEH:   mcycle_n[63:32]   = nv;
                    `ADDR_MINSTRET:  minstret_n[31:0]  = nv;
                    `ADDR_MINSTRETH: minstret_n[63:32] = nv;
                    default: ; // MIP or unimplemented -> no-op
                endcase
            end

            mcycle_m   = mcycle_n;
            minstret_m = minstret_n;

            // hardware-driven mip bits track the IRQ lines every cycle
            mip_msip_m = t.irq_software;
            mip_mtip_m = t.irq_timer;
            mip_meip_m = t.irq_external;
        end
    endfunction

    // Predicted outputs from the model state BEFORE this txn's update.
    function void check_outputs(csr_mon_txn t);
        bit [31:0] exp_rdata, exp_trap_pc, exp_mret_pc, exp_mie_bits;
        bit        exp_global_mie;

        exp_rdata      = read_csr(t.csr_addr);
        exp_mret_pc    = mepc_m;
        exp_mie_bits   = mie_m;
        exp_global_mie = mstatus_m[`MSTATUS_MIE_BIT];
        // direct mode only: every trap lands on the mtvec base
        exp_trap_pc    = {mtvec_m[31:2], 2'b00};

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
        // Async reset: DUT already cleared when rst_n reads 0 -> update first.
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
