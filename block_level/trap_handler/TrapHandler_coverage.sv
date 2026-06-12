// ============================================================
// TrapHandler_coverage.sv — Functional Coverage Collector
// ============================================================

`include "header.vh"

class TrapHandler_coverage extends uvm_subscriber #(TrapHandler_seq_item);

    `uvm_component_utils(TrapHandler_coverage)

    TrapHandler_seq_item item;

    // --------------------------------------------------------
    // Covergroup
    // --------------------------------------------------------
    covergroup TrapHandler_cg;

        // ---- Trap taken / not taken ----
        cp_trap_taken : coverpoint item.trap_taken {
            bins trap_active   = {1};
            bins trap_inactive = {0};
        }

        cp_trap_flush : coverpoint item.trap_flush {
            bins flush_active   = {1};
            bins flush_inactive = {0};
        }

        // ---- Exception code (only when exception_taken) ----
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

        // ---- Interrupt code (only when interrupt_taken) ----
        cp_interrupt_code : coverpoint item.interrupt_code iff (item.interrupt_taken) {
            bins ext  = {`EXTERNAL_INTERRUPT};
            bins tmr  = {`TIMER_INTERRUPT};
            bins sw   = {`SOFTWARE_INTERRUPT};
        }

        // ---- global_mie state ----
        cp_global_mie : coverpoint item.global_mie {
            bins mie_on  = {1};
            bins mie_off = {0};
        }

        // ---- mie_bits legal values ----
        cp_mie_bits : coverpoint item.mie_bits {
            bins all_enabled = {`MIE};
            bins ext_only    = {`MEIE};
            bins tmr_only    = {`MTIE};
            bins sw_only     = {`MSIE};
            bins disabled    = {32'd0};
        }

        // ---- Interrupt source bits ----
        cp_irq_external : coverpoint item.irq_external { bins hi={1}; bins lo={0}; }
        cp_irq_timer    : coverpoint item.irq_timer    { bins hi={1}; bins lo={0}; }
        cp_irq_software : coverpoint item.irq_software { bins hi={1}; bins lo={0}; }

        // ---- Exception source bits ----
        cp_illegal_inst                 : coverpoint item.illegal_inst                 { bins hi={1}; bins lo={0}; }
        cp_misalign_load                : coverpoint item.misalign_load                { bins hi={1}; bins lo={0}; }
        cp_misalign_store               : coverpoint item.misalign_store               { bins hi={1}; bins lo={0}; }
        cp_load_fault                   : coverpoint item.load_fault                   { bins hi={1}; bins lo={0}; }
        cp_store_fault                  : coverpoint item.store_fault                  { bins hi={1}; bins lo={0}; }
        cp_instruction_access_fault     : coverpoint item.instruction_access_fault     { bins hi={1}; bins lo={0}; }
        cp_ecall                        : coverpoint item.ecall                        { bins hi={1}; bins lo={0}; }
        cp_ebreak                       : coverpoint item.ebreak                       { bins hi={1}; bins lo={0}; }
        cp_instruction_address_misalign : coverpoint item.instruction_address_misalign { bins hi={1}; bins lo={0}; }

        // ---- interrupt_taken / exception_taken ----
        cp_interrupt_taken : coverpoint item.interrupt_taken { bins hi={1}; bins lo={0}; }
        cp_exception_taken : coverpoint item.exception_taken { bins hi={1}; bins lo={0}; }

        // ---- Cross: external IRQ × enable conditions
        //  Reachable bins only: irq_ext=1 × {mie_on+MIE, mie_on+MEIE, mie_off, mie_on+wrong_bits}
        cx_ext_irq_enable : cross cp_irq_external, cp_global_mie, cp_mie_bits {
            // When irq_external=0 all mie combos are uninteresting — ignore
            ignore_bins irq_ext_lo = binsof(cp_irq_external.lo);
        }

        // ---- Cross: timer IRQ × enable conditions ----
        cx_tmr_irq_enable : cross cp_irq_timer, cp_global_mie, cp_mie_bits {
            ignore_bins irq_tmr_lo = binsof(cp_irq_timer.lo);
        }

        // ---- Cross: software IRQ × enable conditions ----
        cx_sw_irq_enable : cross cp_irq_software, cp_global_mie, cp_mie_bits {
            ignore_bins irq_sw_lo = binsof(cp_irq_software.lo);
        }

        // ---- Cross: interrupt_taken × interrupt_code ----
        cx_int_taken_code : cross cp_interrupt_taken, cp_interrupt_code {
            // interrupt_taken=0 with any code is unreachable (code=0 by default)
            ignore_bins int_not_taken = binsof(cp_interrupt_taken.lo);
        }

        // ---- Cross: exception_taken × exception_code ----
        cx_exc_taken_code : cross cp_exception_taken, cp_exception_code {
            ignore_bins exc_not_taken = binsof(cp_exception_taken.lo);
        }


        // ---- pc_location nonzero when trap active ----
        cp_pc_location_nz : coverpoint item.pc_location iff (item.trap_taken) {
            bins nonzero = {[32'h4 : 32'hFFFF_FFFC]};
            bins zero    = {32'h0};
        }

        // ---- mtval_data zero vs nonzero when trap active ----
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
        item = t;
        TrapHandler_cg.sample();
    endfunction

endclass : TrapHandler_coverage
