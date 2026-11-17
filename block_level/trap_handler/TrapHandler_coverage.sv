// ============================================================
// TrapHandler_coverage.sv — Functional Coverage Collector
// ============================================================

`include "header.vh"

class TrapHandler_coverage extends uvm_subscriber #(TrapHandler_seq_item);

    `uvm_component_utils(TrapHandler_coverage)

    TrapHandler_seq_item item;

    // Derived sample variables
    typedef enum {PC_NONE, PC_IFID, PC_IDEX, PC_CUR} pc_src_e;
    pc_src_e     pc_src;
    int unsigned num_src;          // number of asserted request/exception inputs
    bit          multi;            // more than one source asserted
    bit          irq_over_exc;     // interrupt taken although an exception was also asserted
    bit          exc_over_irq;     // exception taken although an (masked) interrupt request was asserted

    covergroup TrapHandler_cg;

        cp_trap_taken : coverpoint item.trap_taken {
            bins trap_active   = {1};
            bins trap_inactive = {0};
        }

        cp_trap_flush : coverpoint item.trap_flush {
            bins flush_active   = {1};
            bins flush_inactive = {0};
        }

        // NEW: ie_trap
        cp_ie_trap : coverpoint item.ie_trap {
            bins hi = {1};
            bins lo = {0};
        }

        cp_exception_code : coverpoint item.exception_code iff (item.exception_taken) {
            bins iaf  = {`INSTRUCTION_ACCESS_FAULT};
            bins ill  = {`ILLEGAL_INSTRUCTION};
            bins lm   = {`LOAD_MISALIGNED};
            bins sm   = {`STORE_MISALIGNED};
            bins lf   = {`LOAD_FAULT};
            bins sf   = {`STORE_FAULT};
            bins iam  = {`INSTRUCTION_ADDRESS_MISALIGNED};
            bins ec   = {`ECALL};
            bins eb   = {`EBREAK};
        }

        cp_interrupt_code : coverpoint item.interrupt_code iff (item.interrupt_taken) {
            bins ext  = {`EXTERNAL_INTERRUPT};
            bins tmr  = {`TIMER_INTERRUPT};
            bins sw   = {`SOFTWARE_INTERRUPT};
        }

        cp_global_mie : coverpoint item.global_mie {
            bins mie_on  = {1};
            bins mie_off = {0};
        }

        cp_mie_bits : coverpoint item.mie_bits {
            bins all_enabled = {`MIE};
            bins ext_only    = {`MEIE};
            bins tmr_only    = {`MTIE};
            bins sw_only     = {`MSIE};
            bins disabled    = {32'd0};
            bins ext_tmr     = {(`MEIE | `MTIE)};
            bins ext_sw      = {(`MEIE | `MSIE)};
            bins tmr_sw      = {(`MTIE | `MSIE)};
            bins other       = default;
        }

        cp_irq_external : coverpoint item.irq_external { bins hi={1}; bins lo={0}; }
        cp_irq_timer    : coverpoint item.irq_timer    { bins hi={1}; bins lo={0}; }
        cp_irq_software : coverpoint item.irq_software { bins hi={1}; bins lo={0}; }

        cp_illegal_inst                 : coverpoint item.illegal_inst                 { bins hi={1}; bins lo={0}; }
        cp_misalign_load                : coverpoint item.misalign_load                { bins hi={1}; bins lo={0}; }
        cp_misalign_store               : coverpoint item.misalign_store               { bins hi={1}; bins lo={0}; }
        cp_load_fault                   : coverpoint item.load_fault                   { bins hi={1}; bins lo={0}; }
        cp_store_fault                  : coverpoint item.store_fault                  { bins hi={1}; bins lo={0}; }
        cp_instruction_access_fault     : coverpoint item.instruction_access_fault     { bins hi={1}; bins lo={0}; }
        cp_ecall                        : coverpoint item.ecall                        { bins hi={1}; bins lo={0}; }
        cp_ebreak                       : coverpoint item.ebreak                       { bins hi={1}; bins lo={0}; }
        cp_instruction_address_misalign : coverpoint item.instruction_address_misalign { bins hi={1}; bins lo={0}; }

        cp_interrupt_taken : coverpoint item.interrupt_taken { bins hi={1}; bins lo={0}; }
        cp_exception_taken : coverpoint item.exception_taken { bins hi={1}; bins lo={0}; }

        // ---- Interrupt request x enable conditions ----
        cx_ext_irq_enable : cross cp_irq_external, cp_global_mie, cp_mie_bits {
            ignore_bins irq_ext_lo = binsof(cp_irq_external.lo);
        }
        cx_tmr_irq_enable : cross cp_irq_timer, cp_global_mie, cp_mie_bits {
            ignore_bins irq_tmr_lo = binsof(cp_irq_timer.lo);
        }
        cx_sw_irq_enable : cross cp_irq_software, cp_global_mie, cp_mie_bits {
            ignore_bins irq_sw_lo = binsof(cp_irq_software.lo);
        }

        cx_int_taken_code : cross cp_interrupt_taken, cp_interrupt_code {
            ignore_bins int_not_taken = binsof(cp_interrupt_taken.lo);
        }
        cx_exc_taken_code : cross cp_exception_taken, cp_exception_code {
            ignore_bins exc_not_taken = binsof(cp_exception_taken.lo);
        }

        // ---- NEW: ie_trap per trap type ----
        // ie_trap=1 : lm, sm, lf, sf, iam, interrupts
        // ie_trap=0 : iaf, ill, ecall, ebreak, no trap
        cx_ie_exc : cross cp_ie_trap, cp_exception_code {
            ignore_bins ie1_id_stage = binsof(cp_ie_trap.hi) &&
                (binsof(cp_exception_code.iaf) || binsof(cp_exception_code.ill) ||
                 binsof(cp_exception_code.ec)  || binsof(cp_exception_code.eb));
            ignore_bins ie0_ie_stage = binsof(cp_ie_trap.lo) &&
                (binsof(cp_exception_code.lm)  || binsof(cp_exception_code.sm) ||
                 binsof(cp_exception_code.lf)  || binsof(cp_exception_code.sf) ||
                 binsof(cp_exception_code.iam));
        }
        cx_ie_int : cross cp_ie_trap, cp_interrupt_code {
            ignore_bins ie_lo = binsof(cp_ie_trap.lo);
        }
        cx_ie_trap_taken : cross cp_ie_trap, cp_trap_taken {
            ignore_bins ie_without_trap = binsof(cp_ie_trap.hi) && binsof(cp_trap_taken.trap_inactive);
        }

        // ---- NEW: PC source ----
        cp_pc_src : coverpoint pc_src {
            bins none = {PC_NONE};
            bins ifid = {PC_IFID};   // illegal, ecall, ebreak
            bins idex = {PC_IDEX};   // interrupts, ml, ms, lf, sf, iam
            bins cur  = {PC_CUR};    // instruction access fault
        }

        // ---- NEW: priority ----
        cp_num_sources : coverpoint num_src {
            bins none  = {0};
            bins one   = {1};
            bins two   = {2};
            bins three = {3};
            bins many  = {[4:12]};
        }
        cp_multi : coverpoint multi { bins single = {0}; bins multi_hi = {1}; }

        cx_multi_exc : cross cp_multi, cp_exception_code {
            ignore_bins single_src = binsof(cp_multi.single);
        }
        cx_multi_int : cross cp_multi, cp_interrupt_code {
            ignore_bins single_src = binsof(cp_multi.single);
        }
        cp_irq_over_exc : coverpoint irq_over_exc { bins hit = {1}; }
        cp_exc_over_irq : coverpoint exc_over_irq { bins hit = {1}; }

        // ---- pc_location / mtval zero vs non-zero when a trap is active ----
        cp_pc_location_nz : coverpoint item.pc_location iff (item.trap_taken) {
            bins nonzero = {[32'h1 : 32'hFFFF_FFFF]};
            bins zero    = {32'h0};
        }
        cp_mtval_nz : coverpoint item.mtval_data iff (item.trap_taken) {
            bins nonzero = {[32'h1 : 32'hFFFF_FFFF]};
            bins zero    = {32'h0};
        }

    endgroup : TrapHandler_cg

    function new(string name = "TrapHandler_coverage", uvm_component parent = null);
        super.new(name, parent);
        TrapHandler_cg = new();
    endfunction

    function void write(TrapHandler_seq_item t);
        bit any_exc, any_req;
        item = t;

        num_src = $countones({t.illegal_inst, t.misalign_load, t.misalign_store,
                              t.load_fault, t.store_fault, t.instruction_access_fault,
                              t.ecall, t.ebreak, t.instruction_address_misalign,
                              t.irq_external, t.irq_timer, t.irq_software});
        multi   = (num_src > 1);

        any_exc = t.illegal_inst | t.misalign_load | t.misalign_store | t.load_fault |
                  t.store_fault | t.instruction_access_fault | t.ecall | t.ebreak |
                  t.instruction_address_misalign;
        any_req = t.irq_external | t.irq_timer | t.irq_software;

        irq_over_exc = t.interrupt_taken && any_exc;
        exc_over_irq = t.exception_taken && any_req;

        pc_src = PC_NONE;
        if (t.trap_taken) begin
            if (t.exception_taken) begin
                case (t.exception_code)
                    `INSTRUCTION_ACCESS_FAULT: pc_src = PC_CUR;
                    `ILLEGAL_INSTRUCTION,
                    `ECALL,
                    `EBREAK:                   pc_src = PC_IFID;
                    default:                   pc_src = PC_IDEX;
                endcase
            end
            else pc_src = PC_IDEX;
        end

        TrapHandler_cg.sample();
    endfunction

endclass : TrapHandler_coverage
