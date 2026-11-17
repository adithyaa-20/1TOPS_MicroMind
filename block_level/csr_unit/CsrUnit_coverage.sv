`include "header.vh"

// =============================================================================
// CsrUnit_coverage.sv
// Functional coverage (CG1-CG10).
//
// RTL-sync changes:
//   * CG1/CG2 and CG8: counter addresses (mcycle/h, minstret/h) added.
//   * CG8: uses csr_imm_sel / zimm straight from the monitor txn (no more
//     inference heuristic).
//   * CG9  (new): counter address x access type (read / accepted write /
//                 blocked write) and x instret_commit.
//   * CG10 (new): mtvec MODE-bit request observed on a software write
//                 (direct / vectored-request / reserved) -- proves the
//                 "forced direct" behaviour was actually stimulated.
// =============================================================================

class csr_coverage extends uvm_subscriber #(csr_mon_txn);
    `uvm_component_utils(csr_coverage)

    csr_mon_txn txn;

    typedef enum {NONE, EXCEPTION, INTERRUPT} trap_type_e;
    trap_type_e trap_type;

    covergroup cg_csr_addr_op with function sample(csr_mon_txn t);
        // CG1: 12 valid addresses + illegal bins
        cp_csr_addr : coverpoint t.csr_addr {
            bins mstatus   = {12'h300};
            bins mie       = {12'h304};
            bins mtvec     = {12'h305};
            bins mscratch  = {12'h340};
            bins mepc      = {12'h341};
            bins mcause    = {12'h342};
            bins mtval     = {12'h343};
            bins mip       = {12'h344};
            bins mcycle    = {12'hB00};
            bins mcycleh   = {12'hB80};
            bins minstret  = {12'hB02};
            bins minstreth = {12'hB82};
            bins illegal[] = default;
        }
        // CG2: op bins
        cp_csr_op : coverpoint t.funct3[1:0] {
            bins noop  = {2'b00};
            bins write = {2'b01};
            bins set   = {2'b10};
            bins clear = {2'b11};
        }
        cx_addr_op : cross cp_csr_addr, cp_csr_op;
    endgroup

    covergroup cg_mie_gate with function sample(csr_mon_txn t);
        cp_global_mie : coverpoint t.global_mie {
            bins mie_on  = {1};
            bins mie_off = {0};
        }
        cp_csr_op_g3 : coverpoint t.funct3[1:0];
        cx_mie_op : cross cp_global_mie, cp_csr_op_g3;
    endgroup

    covergroup cg_irq_combo with function sample(csr_mon_txn t);
        cp_irq_combo : coverpoint {t.irq_external, t.irq_timer, t.irq_software} {
            bins combo[] = {[0:7]};
        }
    endgroup

    covergroup cg_mtvec_trap with function sample(csr_mon_txn t);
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
        // CG7: all 8 {trap, mret, csr_enable} combinations are legal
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

    // CG8: STEP 0 mux (csr_imm_sel x zimm x op x addr)
    covergroup cg_mux_step0 with function sample(csr_mon_txn t);
        cp_imm_sel : coverpoint t.csr_imm_sel {
            bins imm_sel_0 = {0}; // rd_1 path
            bins imm_sel_1 = {1}; // zimm path
        }
        cp_zimm_value : coverpoint t.zimm iff (t.csr_imm_sel) {
            bins val[32] = {[0:31]};
        }
        cp_csr_op_g8 : coverpoint t.funct3[1:0] {
            bins write = {2'b01};
            bins set   = {2'b10};
            bins clear = {2'b11};
        }
        cx_zimm_op : cross cp_zimm_value, cp_csr_op_g8;
        cp_csr_addr_dup : coverpoint t.csr_addr {
            bins mstatus   = {12'h300};
            bins mie       = {12'h304};
            bins mtvec     = {12'h305};
            bins mscratch  = {12'h340};
            bins mepc      = {12'h341};
            bins mcause    = {12'h342};
            bins mtval     = {12'h343};
            bins mip       = {12'h344};
            bins mcycle    = {12'hB00};
            bins mcycleh   = {12'hB80};
            bins minstret  = {12'hB02};
            bins minstreth = {12'hB82};
            bins other[]   = default;
        }
        cx_immsel_addr : cross cp_imm_sel, cp_csr_addr_dup {
            option.weight = 1;
        }
    endgroup

    // CG9 (new): performance counters
    covergroup cg_counters with function sample(csr_mon_txn t);
        cp_ctr_addr : coverpoint t.csr_addr {
            bins mcycle    = {12'hB00};
            bins mcycleh   = {12'hB80};
            bins minstret  = {12'hB02};
            bins minstreth = {12'hB82};
        }
        // {csr_enable, blocked-by-trap/mret}
        cp_ctr_access : coverpoint {t.csr_enable, (t.exception_taken | t.interrupt_taken | t.mret)} {
            bins read          = {2'b00, 2'b01};
            bins write_accept  = {2'b10};
            bins write_blocked = {2'b11};
        }
        cp_retire : coverpoint t.instret_commit {
            bins stall  = {0};
            bins retire = {1};
        }
        cx_ctr_access : cross cp_ctr_addr, cp_ctr_access;
        cx_ctr_retire : cross cp_ctr_addr, cp_retire;
    endgroup

    // CG10 (new): mtvec MODE request on an accepted software write
    covergroup cg_mtvec_mode_req with function sample(csr_mon_txn t);
        cp_mode_req : coverpoint t.csr_wdata_in[1:0]
            iff (t.csr_enable && t.csr_addr == `ADDR_MTVEC &&
                 !(t.exception_taken | t.interrupt_taken | t.mret)) {
            bins direct        = {2'b00};
            bins vectored_req  = {2'b01};
            bins reserved_req  = {[2'b10:2'b11]};
        }
    endgroup

    function new(string name, uvm_component parent);
        super.new(name, parent);
        cg_csr_addr_op   = new();
        cg_mie_gate      = new();
        cg_irq_combo     = new();
        cg_mtvec_trap    = new();
        cg_priority      = new();
        cg_mux_step0     = new();
        cg_counters      = new();
        cg_mtvec_mode_req = new();
    endfunction

    function void write(csr_mon_txn t);
        txn = t;
        trap_type = t.interrupt_taken ? INTERRUPT :
                    (t.exception_taken ? EXCEPTION : NONE);

        cg_csr_addr_op.sample(t);
        cg_mie_gate.sample(t);
        cg_irq_combo.sample(t);
        cg_mtvec_trap.sample(t);
        cg_priority.sample(t);
        cg_mux_step0.sample(t);
        cg_counters.sample(t);
        cg_mtvec_mode_req.sample(t);
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("COV", $sformatf(
            "CG1/CG2=%0.1f%% CG3=%0.1f%% CG4=%0.1f%% CG5/CG6=%0.1f%% CG7=%0.1f%% CG8=%0.1f%% CG9=%0.1f%% CG10=%0.1f%%",
            cg_csr_addr_op.get_coverage(), cg_mie_gate.get_coverage(),
            cg_irq_combo.get_coverage(), cg_mtvec_trap.get_coverage(),
            cg_priority.get_coverage(), cg_mux_step0.get_coverage(),
            cg_counters.get_coverage(), cg_mtvec_mode_req.get_coverage()), UVM_LOW)
    endfunction

endclass : csr_coverage
