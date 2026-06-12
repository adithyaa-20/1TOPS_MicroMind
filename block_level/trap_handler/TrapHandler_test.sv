// ============================================================
// TrapHandler_test.sv — UVM Tests
// ============================================================

// ------------------------------------------------------------
// Base test
// ------------------------------------------------------------
class TrapHandler_base_test extends uvm_test;

    `uvm_component_utils(TrapHandler_base_test)

    TrapHandler_env env;

    function new(string name = "TrapHandler_base_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = TrapHandler_env::type_id::create("env", this);
    endfunction

    task run_phase(uvm_phase phase);
        TrapHandler_base_seq seq;
        phase.raise_objection(this);
        seq = TrapHandler_base_seq::type_id::create("seq");
        seq.num_transactions = 200;
        seq.start(env.agent.sequencer);
        phase.drop_objection(this);
    endtask

endclass : TrapHandler_base_test

// ------------------------------------------------------------
// Full directed + random test — exercises every exception and
// interrupt type, plus priority, masked, condition-close, and
// toggle-walk scenarios to achieve 100% coverage
// ------------------------------------------------------------
class TrapHandler_full_test extends uvm_test;

    `uvm_component_utils(TrapHandler_full_test)

    TrapHandler_env env;

    function new(string name = "TrapHandler_full_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = TrapHandler_env::type_id::create("env", this);
    endfunction

    task run_phase(uvm_phase phase);
        phase.raise_objection(this);

        // ----------------------------------------------------------
        // 1. No-trap baseline — confirms all outputs deassert cleanly
        // ----------------------------------------------------------
        begin
            TrapHandler_no_trap_seq s = TrapHandler_no_trap_seq::type_id::create("s");
            s.start(env.agent.sequencer);
        end

        // ----------------------------------------------------------
        // 2. Interrupt sequences
        // ----------------------------------------------------------
        begin
            TrapHandler_ext_irq_seq s = TrapHandler_ext_irq_seq::type_id::create("s");
            s.start(env.agent.sequencer);
        end
        begin
            TrapHandler_timer_irq_seq s = TrapHandler_timer_irq_seq::type_id::create("s");
            s.start(env.agent.sequencer);
        end
        begin
            TrapHandler_sw_irq_seq s = TrapHandler_sw_irq_seq::type_id::create("s");
            s.start(env.agent.sequencer);
        end

        // ----------------------------------------------------------
        // 3. Exception sequences (one per exception type)
        // ----------------------------------------------------------
        begin
            TrapHandler_iaf_seq s = TrapHandler_iaf_seq::type_id::create("s");
            s.start(env.agent.sequencer);
        end
        begin
            TrapHandler_illegal_seq s = TrapHandler_illegal_seq::type_id::create("s");
            s.start(env.agent.sequencer);
        end
        begin
            TrapHandler_misalign_load_seq s = TrapHandler_misalign_load_seq::type_id::create("s");
            s.start(env.agent.sequencer);
        end
        begin
            TrapHandler_misalign_store_seq s = TrapHandler_misalign_store_seq::type_id::create("s");
            s.start(env.agent.sequencer);
        end
        begin
            TrapHandler_load_fault_seq s = TrapHandler_load_fault_seq::type_id::create("s");
            s.start(env.agent.sequencer);
        end
        begin
            TrapHandler_store_fault_seq s = TrapHandler_store_fault_seq::type_id::create("s");
            s.start(env.agent.sequencer);
        end
        begin
            TrapHandler_iam_seq s = TrapHandler_iam_seq::type_id::create("s");
            s.start(env.agent.sequencer);
        end
        begin
            TrapHandler_ecall_seq s = TrapHandler_ecall_seq::type_id::create("s");
            s.start(env.agent.sequencer);
        end
        begin
            TrapHandler_ebreak_seq s = TrapHandler_ebreak_seq::type_id::create("s");
            s.start(env.agent.sequencer);
        end

        // ----------------------------------------------------------
        // 4. Priority: interrupt beats exception
        // ----------------------------------------------------------
        begin
            TrapHandler_priority_seq s = TrapHandler_priority_seq::type_id::create("s");
            s.start(env.agent.sequencer);
        end

        // ----------------------------------------------------------
        // 5. Masked IRQ — irq active, global_mie=0 or mie_bits wrong
        //    Closes: global_mie=0 branch and mie_bits=0 branch
        // ----------------------------------------------------------
        begin
            TrapHandler_masked_irq_seq s = TrapHandler_masked_irq_seq::type_id::create("s");
            s.start(env.agent.sequencer);
        end
        // 5b. mie_bits=0 cross bins — closes cx_*_irq_enable disabled bins
        begin
            TrapHandler_mie_zero_cross_seq s = TrapHandler_mie_zero_cross_seq::type_id::create("s");
            s.start(env.agent.sequencer);
        end
        // ----------------------------------------------------------
        // 6. NEW: Condition closer — irq=1, global_mie=1, but
        //    mie_bits is a valid non-zero value that is WRONG for
        //    that IRQ source.
        //    Closes: (mie_bits==MIE || mie_bits==MEIE) = FALSE
        //            (mie_bits==MIE || mie_bits==MTIE) = FALSE
        //            (mie_bits==MIE || mie_bits==MSIE) = FALSE
        //    These are the last uncovered COND sub-expressions.
        // ----------------------------------------------------------
        begin
            TrapHandler_cond_close_seq s = TrapHandler_cond_close_seq::type_id::create("s");
            s.start(env.agent.sequencer);
        end

        // ----------------------------------------------------------
        // 7. Toggle walker — walks every bit of if_id_pc_out,
        //    mie_bits, inst_out, bad_address (0→1 and 1→0)
        //    Closes: TOGGLE gaps on wide inputs not covered by
        //            functional sequences
        // ----------------------------------------------------------
        begin
            TrapHandler_toggle_walk_seq s = TrapHandler_toggle_walk_seq::type_id::create("s");
            s.start(env.agent.sequencer);
        end

        // ----------------------------------------------------------
        // 8. NEW: PC toggle walker — walks every bit of id_ex_pc_out,
        //    current_pc, jalr_pc including bits [1:0] which
        //    c_pc_aligned normally locks to zero.
        //    Closes: TOGGLE gaps on pc_location and mtval_data outputs
        //    Uses toggle_mode=1 to unlock the alignment constraint.
        // ----------------------------------------------------------
        begin
            TrapHandler_pc_toggle_seq s = TrapHandler_pc_toggle_seq::type_id::create("s");
            s.start(env.agent.sequencer);
        end

        // ----------------------------------------------------------
        // 9. NEW: Zero-PC directed test
        //    Closes: cp_pc_location_nz.zero bin in covergroup
        //    (trap_taken=1 while pc_location=0, i.e. id_ex_pc_out=0)
        // ----------------------------------------------------------
        begin
            TrapHandler_zero_pc_seq s = TrapHandler_zero_pc_seq::type_id::create("s");
            s.start(env.agent.sequencer);
        end

        // ----------------------------------------------------------
        // 10. Top-up pure random — mops up any residual sparse bins
        // ----------------------------------------------------------
        begin
            TrapHandler_base_seq s = TrapHandler_base_seq::type_id::create("s");
            s.num_transactions = 300;
            s.start(env.agent.sequencer);
        end

        phase.drop_objection(this);
    endtask

endclass : TrapHandler_full_test
