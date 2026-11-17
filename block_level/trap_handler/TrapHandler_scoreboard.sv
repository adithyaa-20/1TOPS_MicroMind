// ============================================================
// TrapHandler_scoreboard.sv — UVM Scoreboard (reference model)
// Mirrors the NEW TrapHandler RTL (per-trap PC select, ie_trap)
// ============================================================

`include "header.vh"

class TrapHandler_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(TrapHandler_scoreboard)

    uvm_analysis_imp #(TrapHandler_seq_item, TrapHandler_scoreboard) analysis_export;

    int unsigned pass_count;
    int unsigned fail_count;
    int unsigned src_cnt [string];   // how many times each trap source was the winner

    function new(string name = "TrapHandler_scoreboard", uvm_component parent = null);
        super.new(name, parent);
        pass_count = 0;
        fail_count = 0;
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        analysis_export = new("analysis_export", this);
    endfunction

    function void bump(string k);
        if (!src_cnt.exists(k)) src_cnt[k] = 0;
        src_cnt[k]++;
    endfunction

    // --------------------------------------------------------
    // Reference model — identical priority order to the RTL
    // --------------------------------------------------------
    function void write(TrapHandler_seq_item item);
        logic        exp_trap_taken, exp_trap_flush, exp_ie_trap;
        logic        exp_exception_taken, exp_interrupt_taken;
        logic [3:0]  exp_exception_code, exp_interrupt_code;
        logic [31:0] exp_pc_location, exp_mtval_data;
        string       winner;
        bit          ok;

        // Defaults (mirror RTL)
        exp_trap_taken      = 1'b0;
        exp_trap_flush      = 1'b0;
        exp_ie_trap         = 1'b0;
        exp_exception_taken = 1'b0;
        exp_exception_code  = `INSTRUCTION_ADDRESS_MISALIGNED;
        exp_interrupt_taken = 1'b0;
        exp_interrupt_code  = 4'd0;
        exp_pc_location     = 32'd0;
        exp_mtval_data      = 32'd0;
        winner              = "NONE";

        // ---- Interrupts (highest priority): PC = id_ex_pc_out, ie_trap = 1 ----
        if (item.irq_external && item.global_mie && (item.mie_bits & `MEIE)) begin
            exp_trap_taken = 1; exp_trap_flush = 1; exp_ie_trap = 1;
            exp_interrupt_taken = 1; exp_interrupt_code = `EXTERNAL_INTERRUPT;
            exp_pc_location = item.id_ex_pc_out; exp_mtval_data = 32'd0;
            winner = "EXT_IRQ";
        end
        else if (item.irq_timer && item.global_mie && (item.mie_bits & `MTIE)) begin
            exp_trap_taken = 1; exp_trap_flush = 1; exp_ie_trap = 1;
            exp_interrupt_taken = 1; exp_interrupt_code = `TIMER_INTERRUPT;
            exp_pc_location = item.id_ex_pc_out; exp_mtval_data = 32'd0;
            winner = "TMR_IRQ";
        end
        else if (item.irq_software && item.global_mie && (item.mie_bits & `MSIE)) begin
            exp_trap_taken = 1; exp_trap_flush = 1; exp_ie_trap = 1;
            exp_interrupt_taken = 1; exp_interrupt_code = `SOFTWARE_INTERRUPT;
            exp_pc_location = item.id_ex_pc_out; exp_mtval_data = 32'd0;
            winner = "SW_IRQ";
        end
        // ---- Instruction access fault: PC = current_pc, mtval = current_pc, ie_trap = 0 ----
        else if (item.instruction_access_fault) begin
            exp_trap_taken = 1; exp_trap_flush = 1; exp_exception_taken = 1;
            exp_exception_code = `INSTRUCTION_ACCESS_FAULT;
            exp_pc_location = item.current_pc; exp_mtval_data = item.current_pc;
            winner = "IAF";
        end
        // ---- Illegal instruction: PC = if_id_pc_out, mtval = inst_out, ie_trap = 0 ----
        else if (item.illegal_inst) begin
            exp_trap_taken = 1; exp_trap_flush = 1; exp_exception_taken = 1;
            exp_exception_code = `ILLEGAL_INSTRUCTION;
            exp_pc_location = item.if_id_pc_out; exp_mtval_data = item.inst_out;
            winner = "ILLEGAL";
        end
        // ---- Misaligned load: PC = id_ex_pc_out, mtval = bad_address, ie_trap = 1 ----
        else if (item.misalign_load) begin
            exp_trap_taken = 1; exp_trap_flush = 1; exp_exception_taken = 1; exp_ie_trap = 1;
            exp_exception_code = `LOAD_MISALIGNED;
            exp_pc_location = item.id_ex_pc_out; exp_mtval_data = item.bad_address;
            winner = "MIS_LOAD";
        end
        // ---- Misaligned store ----
        else if (item.misalign_store) begin
            exp_trap_taken = 1; exp_trap_flush = 1; exp_exception_taken = 1; exp_ie_trap = 1;
            exp_exception_code = `STORE_MISALIGNED;
            exp_pc_location = item.id_ex_pc_out; exp_mtval_data = item.bad_address;
            winner = "MIS_STORE";
        end
        // ---- Load fault ----
        else if (item.load_fault) begin
            exp_trap_taken = 1; exp_trap_flush = 1; exp_exception_taken = 1; exp_ie_trap = 1;
            exp_exception_code = `LOAD_FAULT;
            exp_pc_location = item.id_ex_pc_out; exp_mtval_data = item.bad_address;
            winner = "LOAD_FAULT";
        end
        // ---- Store fault ----
        else if (item.store_fault) begin
            exp_trap_taken = 1; exp_trap_flush = 1; exp_exception_taken = 1; exp_ie_trap = 1;
            exp_exception_code = `STORE_FAULT;
            exp_pc_location = item.id_ex_pc_out; exp_mtval_data = item.bad_address;
            winner = "STORE_FAULT";
        end
        // ---- Instruction address misalign: PC = id_ex_pc_out, mtval = jalr_pc, ie_trap = 1 ----
        else if (item.instruction_address_misalign) begin
            exp_trap_taken = 1; exp_trap_flush = 1; exp_exception_taken = 1; exp_ie_trap = 1;
            exp_exception_code = `INSTRUCTION_ADDRESS_MISALIGNED;
            exp_pc_location = item.id_ex_pc_out; exp_mtval_data = item.jalr_pc;
            winner = "IAM";
        end
        // ---- ECALL: PC = if_id_pc_out, mtval = 0, ie_trap = 0 ----
        else if (item.ecall) begin
            exp_trap_taken = 1; exp_trap_flush = 1; exp_exception_taken = 1;
            exp_exception_code = `ECALL;
            exp_pc_location = item.if_id_pc_out; exp_mtval_data = 32'd0;
            winner = "ECALL";
        end
        // ---- EBREAK: PC = if_id_pc_out, mtval = if_id_pc_out, ie_trap = 0 ----
        else if (item.ebreak) begin
            exp_trap_taken = 1; exp_trap_flush = 1; exp_exception_taken = 1;
            exp_exception_code = `EBREAK;
            exp_pc_location = item.if_id_pc_out; exp_mtval_data = item.if_id_pc_out;
            winner = "EBREAK";
        end

        bump(winner);

        // ---- Strict compare of EVERY output (defaults included) ----
        ok = (item.trap_taken      === exp_trap_taken)      &&
             (item.trap_flush      === exp_trap_flush)      &&
             (item.ie_trap         === exp_ie_trap)         &&
             (item.exception_taken === exp_exception_taken) &&
             (item.exception_code  === exp_exception_code)  &&
             (item.interrupt_taken === exp_interrupt_taken) &&
             (item.interrupt_code  === exp_interrupt_code)  &&
             (item.pc_location     === exp_pc_location)     &&
             (item.mtval_data      === exp_mtval_data);

        if (ok) begin
            pass_count++;
            `uvm_info("SCOREBOARD", $sformatf("PASS [%s]: %s", winner, item.convert2string()), UVM_HIGH)
        end
        else begin
            fail_count++;
            `uvm_error("SCOREBOARD", $sformatf(
                "FAIL [%s]\n  Stimulus : %s\n  Got : trap=%0b flush=%0b ie=%0b exc=%0b exc_code=%0d int=%0b int_code=%0d pc=%08h mtval=%08h\n  Exp : trap=%0b flush=%0b ie=%0b exc=%0b exc_code=%0d int=%0b int_code=%0d pc=%08h mtval=%08h",
                winner, item.convert2string(),
                item.trap_taken, item.trap_flush, item.ie_trap, item.exception_taken, item.exception_code,
                item.interrupt_taken, item.interrupt_code, item.pc_location, item.mtval_data,
                exp_trap_taken, exp_trap_flush, exp_ie_trap, exp_exception_taken, exp_exception_code,
                exp_interrupt_taken, exp_interrupt_code, exp_pc_location, exp_mtval_data))
        end
    endfunction

    function void report_phase(uvm_phase phase);
        string s;
        s = "";
        foreach (src_cnt[k]) s = {s, $sformatf("\n    %-12s : %0d", k, src_cnt[k])};
        `uvm_info("SCOREBOARD", $sformatf(
            "\n========================================\n  SCOREBOARD SUMMARY\n  PASS : %0d\n  FAIL : %0d\n  Winner distribution:%s\n========================================",
            pass_count, fail_count, s), UVM_NONE)
        if (fail_count > 0)
            `uvm_fatal("SCOREBOARD", "One or more transactions FAILED")
    endfunction

endclass : TrapHandler_scoreboard
