// ============================================================
// TrapHandler_scoreboard.sv — UVM Scoreboard (reference model)
// ============================================================

`include "header.vh"

class TrapHandler_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(TrapHandler_scoreboard)

    uvm_analysis_imp #(TrapHandler_seq_item, TrapHandler_scoreboard) analysis_export;

    int unsigned pass_count;
    int unsigned fail_count;

    function new(string name = "TrapHandler_scoreboard", uvm_component parent = null);
        super.new(name, parent);
        pass_count = 0;
        fail_count = 0;
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        analysis_export = new("analysis_export", this);
    endfunction

    // --------------------------------------------------------
    // Reference model — mirrors TrapHandler always block
    // --------------------------------------------------------
    function void write(TrapHandler_seq_item item);
        // Expected output signals
        logic                  exp_trap_taken;
        logic                  exp_trap_flush;
        logic                  exp_exception_taken;
        logic [3:0]            exp_exception_code;
        logic                  exp_interrupt_taken;
        logic [3:0]            exp_interrupt_code;
        logic [31:0]           exp_pc_location;
        logic [31:0]           exp_mtval_data;

        // Defaults (mirror RTL)
        exp_trap_taken      = 1'b0;
        exp_trap_flush      = 1'b0;
        exp_exception_taken = 1'b0;
        exp_exception_code  = `INSTRUCTION_ADDRESS_MISALIGNED;
        exp_interrupt_taken = 1'b0;
        exp_interrupt_code  = 4'd0;
        exp_pc_location     = 32'd0;
        exp_mtval_data      = 32'd0;

        // Priority-ordered if-else chain (identical to RTL)
        if (item.irq_external && item.global_mie &&
            (item.mie_bits == `MIE || item.mie_bits == `MEIE))
        begin
            exp_trap_taken      = 1'b1;
            exp_trap_flush      = 1'b1;
            exp_exception_taken = 1'b0;
            exp_interrupt_taken = 1'b1;
            exp_interrupt_code  = `EXTERNAL_INTERRUPT;
            exp_pc_location     = item.id_ex_pc_out;
            exp_mtval_data      = 32'd0;
        end
        else if (item.irq_timer && item.global_mie &&
                 (item.mie_bits == `MIE || item.mie_bits == `MTIE))
        begin
            exp_trap_taken      = 1'b1;
            exp_trap_flush      = 1'b1;
            exp_exception_taken = 1'b0;
            exp_interrupt_taken = 1'b1;
            exp_interrupt_code  = `TIMER_INTERRUPT;
            exp_pc_location     = item.id_ex_pc_out;
            exp_mtval_data      = 32'd0;
        end
        else if (item.irq_software && item.global_mie &&
                 (item.mie_bits == `MIE || item.mie_bits == `MSIE))
        begin
            exp_trap_taken      = 1'b1;
            exp_trap_flush      = 1'b1;
            exp_exception_taken = 1'b0;
            exp_interrupt_taken = 1'b1;
            exp_interrupt_code  = `SOFTWARE_INTERRUPT;
            exp_pc_location     = item.id_ex_pc_out;
            exp_mtval_data      = 32'd0;
        end
        else if (item.instruction_access_fault)
        begin
            exp_trap_taken      = 1'b1;
            exp_trap_flush      = 1'b1;
            exp_exception_taken = 1'b1;
            exp_exception_code  = `INSTRUCTION_ACCESS_FAULT;
            exp_interrupt_taken = 1'b0;
            exp_pc_location     = item.id_ex_pc_out;
            exp_mtval_data      = item.current_pc;
        end
        else if (item.illegal_inst)
        begin
            exp_trap_taken      = 1'b1;
            exp_trap_flush      = 1'b1;
            exp_exception_taken = 1'b1;
            exp_exception_code  = `ILLEGAL_INSTRUCTION;
            exp_interrupt_taken = 1'b0;
            exp_pc_location     = item.id_ex_pc_out;
            exp_mtval_data      = item.inst_out;
        end
        else if (item.misalign_load)
        begin
            exp_trap_taken      = 1'b1;
            exp_trap_flush      = 1'b1;
            exp_exception_taken = 1'b1;
            exp_exception_code  = `LOAD_MISALIGNED;
            exp_interrupt_taken = 1'b0;
            exp_pc_location     = item.id_ex_pc_out;
            exp_mtval_data      = item.bad_address;
        end
        else if (item.misalign_store)
        begin
            exp_trap_taken      = 1'b1;
            exp_trap_flush      = 1'b1;
            exp_exception_taken = 1'b1;
            exp_exception_code  = `STORE_MISALIGNED;
            exp_interrupt_taken = 1'b0;
            exp_pc_location     = item.id_ex_pc_out;
            exp_mtval_data      = item.bad_address;
        end
        else if (item.load_fault)
        begin
            exp_trap_taken      = 1'b1;
            exp_trap_flush      = 1'b1;
            exp_exception_taken = 1'b1;
            exp_exception_code  = `LOAD_FAULT;
            exp_interrupt_taken = 1'b0;
            exp_pc_location     = item.id_ex_pc_out;
            exp_mtval_data      = item.bad_address;
        end
        else if (item.store_fault)
        begin
            exp_trap_taken      = 1'b1;
            exp_trap_flush      = 1'b1;
            exp_exception_taken = 1'b1;
            exp_exception_code  = `STORE_FAULT;
            exp_interrupt_taken = 1'b0;
            exp_pc_location     = item.id_ex_pc_out;
            exp_mtval_data      = item.bad_address;
        end
        else if (item.instruction_address_misalign)
        begin
            exp_trap_taken      = 1'b1;
            exp_trap_flush      = 1'b1;
            exp_exception_taken = 1'b1;
            exp_exception_code  = `INSTRUCTION_ADDRESS_MISALIGNED;
            exp_interrupt_taken = 1'b0;
            exp_pc_location     = item.id_ex_pc_out;
            exp_mtval_data      = item.jalr_pc;
        end
        else if (item.ecall)
        begin
            exp_trap_taken      = 1'b1;
            exp_trap_flush      = 1'b1;
            exp_exception_taken = 1'b1;
            exp_exception_code  = `ECALL;
            exp_interrupt_taken = 1'b0;
            exp_pc_location     = item.id_ex_pc_out;
            exp_mtval_data      = 32'd0;
        end
        else if (item.ebreak)
        begin
            exp_trap_taken      = 1'b1;
            exp_trap_flush      = 1'b1;
            exp_exception_taken = 1'b1;
            exp_exception_code  = `EBREAK;
            exp_interrupt_taken = 1'b0;
            exp_pc_location     = item.id_ex_pc_out;
            exp_mtval_data      = 32'd0;
        end

        // ---- Compare ----
        if (item.trap_taken      === exp_trap_taken      &&
            item.trap_flush      === exp_trap_flush      &&
            item.exception_taken === exp_exception_taken &&
            item.interrupt_taken === exp_interrupt_taken &&
            (exp_exception_taken ? item.exception_code === exp_exception_code : 1) &&
            (exp_interrupt_taken ? item.interrupt_code === exp_interrupt_code : 1) &&
            (exp_trap_taken      ? item.pc_location    === exp_pc_location    : 1) &&
            item.mtval_data      === exp_mtval_data)
        begin
            pass_count++;
            `uvm_info("SCOREBOARD", $sformatf("PASS : %s", item.convert2string()), UVM_HIGH)
        end
        else begin
            fail_count++;
            `uvm_error("SCOREBOARD", $sformatf(
                "FAIL\n  Stimulus : %s\n  Got  : trap=%0b flush=%0b exc=%0b exc_code=%0d int=%0b int_code=%0d pc=%08h mtval=%08h\n  Exp  : trap=%0b flush=%0b exc=%0b exc_code=%0d int=%0b int_code=%0d pc=%08h mtval=%08h",
                item.convert2string(),
                item.trap_taken, item.trap_flush, item.exception_taken, item.exception_code,
                item.interrupt_taken, item.interrupt_code, item.pc_location, item.mtval_data,
                exp_trap_taken, exp_trap_flush, exp_exception_taken, exp_exception_code,
                exp_interrupt_taken, exp_interrupt_code, exp_pc_location, exp_mtval_data))
        end
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("SCOREBOARD", $sformatf(
            "\n========================================\n  SCOREBOARD SUMMARY\n  PASS : %0d\n  FAIL : %0d\n========================================",
            pass_count, fail_count), UVM_NONE)
        if (fail_count > 0)
            `uvm_fatal("SCOREBOARD", "One or more transactions FAILED")
    endfunction

endclass : TrapHandler_scoreboard
