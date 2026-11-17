`ifndef MULDIVUNIT_SEQ_ITEM_SV
`define MULDIVUNIT_SEQ_ITEM_SV

class MulDivUnit_seq_item extends uvm_sequence_item;

    `uvm_object_utils(MulDivUnit_seq_item)

    rand logic [5:0]  alu_ctrl;
    rand logic [31:0] rd_1;
    rand logic [31:0] rd_2;
    rand logic        rst_n;      // active-LOW: 0=reset, 1=normal

    logic [31:0] md_result;
    logic        md_busy;
    int unsigned busy_cycle_count;
    bit          rst_aborted;

    // Holds alu_ctrl/rd_1/rd_2 valid across the entire busy window
    // plus one cycle past completion (instruction parked in EX with
    // the pipeline stalled -> exercises the op_issued latch).
    bit          hold_req = 1'b0;

    // ---- NEW driver-side controls (not randomized; set by sequences) ----
    // idle cycles inserted before this item is driven
    int unsigned gap_cycles       = 0;
    // >0: driver asserts reset on busy cycle N after the load edge
    //     (1 = first busy cycle). Works for shortcut and full ops.
    int unsigned rst_at_cycle     = 0;
    // >0: for N cycles after load the driver drives random MD opcode
    //     + random operands, then deasserts. DUT must use the operands
    //     latched at load. Keep N < 30 and only on full-path ops.
    int unsigned scramble_cycles  = 0;

    constraint c_alu_ctrl {
        alu_ctrl inside {
            `ALU_MUL, `ALU_DIV, `ALU_REM, `ALU_REMU,
            `ALU_MULH, `ALU_DIVU, `ALU_MULSU, `ALU_MULU
        };
    }

    constraint c_rst_default { rst_n == 1'b1; }

    constraint c_rd1_corners {
        rd_1 dist {
            32'h0000_0000 :/ 5,
            32'h0000_0001 :/ 5,
            32'hFFFF_FFFF :/ 5,
            32'h8000_0000 :/ 5,
            32'h7FFF_FFFF :/ 5,
            [32'h0000_0002 : 32'h7FFE_FFFE] :/ 40,
            [32'h8000_0001 : 32'hFFFE_FFFE] :/ 35
        };
    }

    constraint c_rd2_corners {
        rd_2 dist {
            32'h0000_0000 :/ 5,
            32'h0000_0001 :/ 5,
            32'hFFFF_FFFF :/ 5,
            32'h8000_0000 :/ 5,
            32'h7FFF_FFFF :/ 5,
            [32'h0000_0002 : 32'h7FFE_FFFE] :/ 40,
            [32'h8000_0001 : 32'hFFFE_FFFE] :/ 35
        };
    }

    function new(string name = "MulDivUnit_seq_item");
        super.new(name);
        busy_cycle_count = 0;
        rst_aborted      = 0;
        hold_req         = 0;
        gap_cycles       = 0;
        rst_at_cycle     = 0;
        scramble_cycles  = 0;
    endfunction

    function string convert2string();
        return $sformatf(
            "alu_ctrl=%0d rd_1=0x%08h rd_2=0x%08h rst_n=%0b hold_req=%0b gap=%0d rst_at=%0d scr=%0d | md_result=0x%08h md_busy=%0b busy_cycles=%0d rst_aborted=%0b",
            alu_ctrl, rd_1, rd_2, rst_n, hold_req, gap_cycles, rst_at_cycle, scramble_cycles,
            md_result, md_busy, busy_cycle_count, rst_aborted);
    endfunction

    function void do_copy(uvm_object rhs);
        MulDivUnit_seq_item rhs_;
        super.do_copy(rhs);
        if (!$cast(rhs_, rhs))
            `uvm_fatal("SEQ_ITEM", "do_copy: type mismatch")
        alu_ctrl         = rhs_.alu_ctrl;
        rd_1             = rhs_.rd_1;
        rd_2             = rhs_.rd_2;
        rst_n            = rhs_.rst_n;
        md_result        = rhs_.md_result;
        md_busy          = rhs_.md_busy;
        busy_cycle_count = rhs_.busy_cycle_count;
        rst_aborted      = rhs_.rst_aborted;
        hold_req         = rhs_.hold_req;
        gap_cycles       = rhs_.gap_cycles;
        rst_at_cycle     = rhs_.rst_at_cycle;
        scramble_cycles  = rhs_.scramble_cycles;
    endfunction

    function bit do_compare(uvm_object rhs, uvm_comparer comparer);
        MulDivUnit_seq_item rhs_;
        if (!$cast(rhs_, rhs)) return 0;
        return (super.do_compare(rhs, comparer) &&
                (alu_ctrl == rhs_.alu_ctrl) &&
                (rd_1     == rhs_.rd_1)     &&
                (rd_2     == rhs_.rd_2));
    endfunction

endclass

`endif
