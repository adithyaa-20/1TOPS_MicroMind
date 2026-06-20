// ============================================================
// muldiv_seq_item.sv — UVM Sequence Item for MulDivUnit
// ============================================================
`ifndef MULDIV_SEQ_ITEM_SV
`define MULDIV_SEQ_ITEM_SV

// ALU_CTRL encodings (mirror header.vh values)
`define ALU_MUL   6'd35
`define ALU_DIV   6'd36
`define ALU_REM   6'd37
`define ALU_REMU  6'd38
`define ALU_MULH  6'd39
`define ALU_DIVU  6'd40
`define ALU_MULSU 6'd41
`define ALU_MULU  6'd42

class muldiv_seq_item extends uvm_sequence_item;

    `uvm_object_utils_begin(muldiv_seq_item)
        `uvm_field_int(alu_ctrl,         UVM_ALL_ON)
        `uvm_field_int(rd_1,             UVM_ALL_ON)
        `uvm_field_int(rd_2,             UVM_ALL_ON)
        `uvm_field_int(do_reset,         UVM_ALL_ON)
        `uvm_field_int(reset_at_cycle,   UVM_ALL_ON)
        `uvm_field_int(exp_md_result,    UVM_ALL_ON)
        `uvm_field_int(exp_md_busy,      UVM_ALL_ON)
        `uvm_field_int(exp_busy_cycles,  UVM_ALL_ON)
        `uvm_field_int(dec_md_result,    UVM_ALL_ON)
        `uvm_field_int(dec_md_busy,      UVM_ALL_ON)
        `uvm_field_int(busy_cycle_count, UVM_ALL_ON)
    `uvm_object_utils_end

    // --------------------------------------------------------
    // Stimulus Fields
    // --------------------------------------------------------
    rand logic [5:0]  alu_ctrl;
    rand logic [31:0] rd_1;
    rand logic [31:0] rd_2;
    rand logic        do_reset;         // 1 = assert reset during this transaction
    rand int unsigned reset_at_cycle;   // Cycle offset (from issue) to inject reset

    // --------------------------------------------------------
    // Expected / Reference Fields  (set by scoreboard)
    // --------------------------------------------------------
    logic [31:0] exp_md_result;
    logic        exp_md_busy;
    int unsigned exp_busy_cycles;       // 0 for special cases, 32 for normal ops

    // --------------------------------------------------------
    // Observed / Decoded Fields  (set by monitor)
    // --------------------------------------------------------
    logic [31:0] dec_md_result;
    logic        dec_md_busy;
    int unsigned busy_cycle_count;      // Measured busy high cycles

    // --------------------------------------------------------
    // Constraints
    // --------------------------------------------------------

    // Default: valid M-extension operation, no reset injection
    constraint c_valid_op {
        alu_ctrl inside {`ALU_MUL, `ALU_MULH, `ALU_MULSU, `ALU_MULU,
                         `ALU_DIV, `ALU_DIVU, `ALU_REM,  `ALU_REMU};
    }

    constraint c_no_reset_default {
        do_reset == 1'b0;
    }

    constraint c_reset_cycle_range {
        reset_at_cycle inside {[1:30]};
    }

    // --------------------------------------------------------
    // Helper: Is this a divide operation?
    // --------------------------------------------------------
    function bit is_div_op();
        return (alu_ctrl inside {`ALU_DIV, `ALU_DIVU, `ALU_REM, `ALU_REMU});
    endfunction

    // Helper: Is this a multiply operation?
    function bit is_mul_op();
        return (alu_ctrl inside {`ALU_MUL, `ALU_MULH, `ALU_MULSU, `ALU_MULU});
    endfunction

    // Helper: Is this a divide-by-zero special case?
    function bit is_div_by_zero();
        return is_div_op() && (rd_2 == 32'd0);
    endfunction

    // Helper: Is this INT_MIN / -1 overflow?
    function bit is_signed_overflow();
        return (alu_ctrl inside {`ALU_DIV, `ALU_REM}) &&
               (rd_1 == 32'h80000000) && (rd_2 == 32'hFFFFFFFF);
    endfunction

    // Helper: Is this a zero-latency special case?
    function bit is_special_case();
        return is_div_by_zero() || is_signed_overflow();
    endfunction

    function new(string name = "muldiv_seq_item");
        super.new(name);
    endfunction

    function string convert2string();
        return $sformatf(
            "alu_ctrl=%0d rd_1=0x%08X rd_2=0x%08X | exp_result=0x%08X exp_cycles=%0d | dec_result=0x%08X busy_cyc=%0d",
            alu_ctrl, rd_1, rd_2, exp_md_result, exp_busy_cycles, dec_md_result, busy_cycle_count);
    endfunction

endclass : muldiv_seq_item

`endif // MULDIV_SEQ_ITEM_SV
