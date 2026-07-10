`include "header.vh"

// =============================================================================
// CsrUnit_coverage.sv
// csr_coverage — functional coverage collector (Section 7.2, CG1-CG7).
// Subscribed to the monitor's cov_ap analysis port.
// =============================================================================

class csr_coverage extends uvm_subscriber #(csr_mon_txn);
    `uvm_component_utils(csr_coverage)

    csr_mon_txn txn;

    // trap-type classification used by CG5/CG6
    typedef enum {NONE, EXCEPTION, INTERRUPT} trap_type_e;
    trap_type_e trap_type;

    covergroup cg_csr_addr_op with function sample(csr_mon_txn t);
        // CG1: 8 valid addresses + illegal bin
        cp_csr_addr : coverpoint t.csr_addr {
            bins mstatus  = {12'h300};
            bins mie      = {12'h304};
            bins mtvec    = {12'h305};
            bins mscratch = {12'h340};
            bins mepc     = {12'h341};
            bins mcause   = {12'h342};
            bins mtval    = {12'h343};
            bins mip      = {12'h344};
            bins illegal[] = default;
        }
        // CG2: op bins
        cp_csr_op : coverpoint t.funct3[1:0] {
            bins noop  = {2'b00};
            bins write = {2'b01};
            bins set   = {2'b10};
            bins clear = {2'b11};
        }
        // CG1 x CG2 cross — 36 valid (addr,op) combinations
        cx_addr_op : cross cp_csr_addr, cp_csr_op;
    endgroup

    covergroup cg_mie_gate with function sample(csr_mon_txn t);
        // CG3
        cp_global_mie : coverpoint t.global_mie {
            bins mie_on  = {1};
            bins mie_off = {0};
        }
        cp_csr_op_g3 : coverpoint t.funct3[1:0];
        cx_mie_op : cross cp_global_mie, cp_csr_op_g3;
    endgroup

    covergroup cg_irq_combo with function sample(csr_mon_txn t);
        // CG4: all 8 combinations of {irq_ext, irq_timer, irq_sw}
        cp_irq_combo : coverpoint {t.irq_external, t.irq_timer, t.irq_software} {
            bins combo[] = {[0:7]};
        }
    endgroup

    covergroup cg_mtvec_trap with function sample(csr_mon_txn t);
        // CG5 / CG6
        cp_mtvec_mode : coverpoint t.csr_addr == `ADDR_MTVEC {
            bins touched = {1};
        }
        cp_trap_type : coverpoint trap_type {
            bins exception = {EXCEPTION};
            bins interrupt = {INTERRUPT};
            bins none      = {NONE};
        }
        cp_cause_code : coverpoint (t.exception_taken ? t.exception_code : t.interrupt_code) {
            bins code[16] = {[0:15]};
        }
        cx_type_mode : cross cp_trap_type, cp_cause_code;
    endgroup

    covergroup cg_priority with function sample(csr_mon_txn t);
        // CG7: priority conflict scenarios
        //
        // NOTE: {trap, mret, csr_enable} is a 3-bit coverpoint with 8
        // possible values. Two things to get right here:
        //
        //  1) 3'b000 (idle: no trap, no mret, no write) is a completely
        //     normal cycle -- it must have its own legal bin, not fall
        //     into a catch-all illegal default.
        //
        //  2) 3'b111 (trap + mret + csr_enable ALL asserted at once) is
        //     also reachable and legal: csr_decode_seq_item's `mret` and
        //     `csr_enable` fields are independent rand bits with no
        //     mutual-exclusion constraint, so unconstrained-random tests
        //     (TC22/TC23/TC28/TC42/TC46) can and do generate this
        //     combination. The DUT's priority chain (trap > mret >
        //     csr_enable) resolves it deterministically every time, so
        //     this is a valid, useful corner to exercise -- not an
        //     illegal/error condition. Flagging it as illegal_bins
        //     aborts the whole regression the first time random
        //     stimulus legitimately produces it.
        //
        // All 8 combinations therefore get ordinary bins; there is no
        // illegal_bins here.
        cp_priority : coverpoint {(t.exception_taken | t.interrupt_taken), t.mret, t.csr_enable} {
            bins idle             = {3'b000};
            bins trap_only        = {3'b100};
            bins mret_only        = {3'b010};
            bins write_only       = {3'b001};
            bins trap_and_write   = {3'b101};
            bins mret_and_write   = {3'b011};
            bins trap_and_mret    = {3'b110};
            bins trap_mret_write  = {3'b111};
        }
    endgroup

    // CG8 (Rev 2, new): STEP 0 mux coverage -- csr_imm_sel path selection
    // crossed with all 32 zimm values and with the CSR op, per plan
    // section 5.5/9.1#4/#6 ("CG8 is new -- all 32 zimm values via all ops
    // and CSRs"). csr_mon_txn doesn't carry csr_imm_sel/zimm directly
    // (the monitor already resolves them into csr_wdata_in), so this
    // covergroup infers csr_imm_sel from whether csr_wdata_in's upper 27
    // bits are all zero -- an approximation that is exact for every
    // scripted mux TC above (TC17-24/29/35-38/44/49 never coincidentally
    // produce an all-zero-upper-bits rd_1 value on the csr_imm_sel=0
    // path). For fully unconstrained random traffic this heuristic can
    // undercount csr_imm_sel=0 samples that happen to have zero upper
    // bits; if bit-exact CG8 accounting against fully random rd_1 values
    // is required, the cleanest fix is adding csr_imm_sel and zimm as
    // fields on csr_mon_txn itself (monitor already reads both off the
    // interface) rather than reconstructing them here.
    bit [4:0] zimm_inferred;
    bit       imm_sel_inferred;

    covergroup cg_mux_step0 with function sample(csr_mon_txn t);
        cp_imm_sel : coverpoint imm_sel_inferred {
            bins imm_sel_0 = {0}; // rd_1 path
            bins imm_sel_1 = {1}; // zimm path
        }
        cp_zimm_value : coverpoint zimm_inferred iff (imm_sel_inferred) {
            bins val[32] = {[0:31]};
        }
        cp_csr_op_g8 : coverpoint t.funct3[1:0] {
            bins write = {2'b01};
            bins set   = {2'b10};
            bins clear = {2'b11};
        }
        cx_zimm_op : cross cp_zimm_value, cp_csr_op_g8;
        cp_csr_addr_dup : coverpoint t.csr_addr {
            bins mstatus  = {12'h300};
            bins mie      = {12'h304};
            bins mtvec    = {12'h305};
            bins mscratch = {12'h340};
            bins mepc     = {12'h341};
            bins mcause   = {12'h342};
            bins mtval    = {12'h343};
            bins mip      = {12'h344};
            bins other[]  = default;
        }
        cx_immsel_addr : cross cp_imm_sel, cp_csr_addr_dup {
            option.weight = 1;
        }
    endgroup

    function new(string name, uvm_component parent);
        super.new(name, parent);
        cg_csr_addr_op = new();
        cg_mie_gate    = new();
        cg_irq_combo   = new();
        cg_mtvec_trap  = new();
        cg_priority    = new();
        cg_mux_step0   = new();
    endfunction

    function void write(csr_mon_txn t);
        txn = t;
        trap_type = t.interrupt_taken ? INTERRUPT :
                    (t.exception_taken ? EXCEPTION : NONE);

        // infer csr_imm_sel / zimm from csr_wdata_in (see cg_mux_step0 note)
        imm_sel_inferred = (t.csr_wdata_in[31:5] == 27'b0);
        zimm_inferred    = t.csr_wdata_in[4:0];

        cg_csr_addr_op.sample(t);
        cg_mie_gate.sample(t);
        cg_irq_combo.sample(t);
        cg_mtvec_trap.sample(t);
        cg_priority.sample(t);
        cg_mux_step0.sample(t);
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("COV", $sformatf(
            "CG1/CG2=%0.1f%% CG3=%0.1f%% CG4=%0.1f%% CG5/CG6=%0.1f%% CG7=%0.1f%% CG8=%0.1f%%",
            cg_csr_addr_op.get_coverage(), cg_mie_gate.get_coverage(),
            cg_irq_combo.get_coverage(), cg_mtvec_trap.get_coverage(),
            cg_priority.get_coverage(), cg_mux_step0.get_coverage()), UVM_LOW)
    endfunction

endclass : csr_coverage
