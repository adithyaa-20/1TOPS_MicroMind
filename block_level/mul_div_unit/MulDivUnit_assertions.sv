`ifndef MULDIVUNIT_ASSERTION_SV
`define MULDIVUNIT_ASSERTION_SV

module MulDivUnit_assertion (
    input wire        clk,
    input wire        rst_n,      // active-LOW
    input wire [5:0]  alu_ctrl,
    input wire [31:0] rd_1,
    input wire [31:0] rd_2,
    input wire [31:0] md_result,
    input wire        md_busy,
    input wire        md_req,      // combinational "op wants to start"
    input wire        mul_active,
    input wire        div_active,
    input wire        op_issued    // internal latch bound from DUT,
                                    // gates reload/md_req across the
                                    // completion dip (see A09/A10 below)
);

    function automatic bit is_mul_op(input [5:0] ctrl);
        return (ctrl == `ALU_MUL  || ctrl == `ALU_MULH ||
                ctrl == `ALU_MULU || ctrl == `ALU_MULSU);
    endfunction

    function automatic bit is_div_op(input [5:0] ctrl);
        return (ctrl == `ALU_DIV  || ctrl == `ALU_DIVU ||
                ctrl == `ALU_REM  || ctrl == `ALU_REMU);
    endfunction

    function automatic bit is_special_case(
        input [5:0]  ctrl,
        input [31:0] r1, r2
    );
        logic [31:0] abs_r1, abs_r2;
        abs_r1 = r1[31] ? (~r1 + 1'b1) : r1;
        abs_r2 = r2[31] ? (~r2 + 1'b1) : r2;

        if ((ctrl==`ALU_DIV  || ctrl==`ALU_DIVU ||
             ctrl==`ALU_REM  || ctrl==`ALU_REMU) && r2==32'h0)
            return 1'b1;
        if ((ctrl==`ALU_DIV  || ctrl==`ALU_REM) &&
             r1==32'h8000_0000 && r2==32'hFFFF_FFFF)
            return 1'b1;
        if ((ctrl==`ALU_DIV  || ctrl==`ALU_DIVU ||
             ctrl==`ALU_REM  || ctrl==`ALU_REMU) && r1==32'h0)
            return 1'b1;
        if ((ctrl==`ALU_DIV  || ctrl==`ALU_DIVU ||
             ctrl==`ALU_REM  || ctrl==`ALU_REMU) && r2==32'h1)
            return 1'b1;
        if ((ctrl==`ALU_DIV  || ctrl==`ALU_DIVU ||
             ctrl==`ALU_REM  || ctrl==`ALU_REMU) && r1==r2)
            return 1'b1;
        if ((ctrl==`ALU_DIVU || ctrl==`ALU_REMU) && (r1 < r2))
            return 1'b1;
        if ((ctrl==`ALU_DIV  || ctrl==`ALU_REM) && (abs_r1 < abs_r2))
            return 1'b1;

        if ((ctrl==`ALU_MUL  || ctrl==`ALU_MULH ||
             ctrl==`ALU_MULU || ctrl==`ALU_MULSU) &&
            (r1==32'h0 || r2==32'h0))
            return 1'b1;
        if (ctrl==`ALU_MUL &&
            (r1==32'h1 || r2==32'h1 ||
             r1==32'hFFFFFFFF || r2==32'hFFFFFFFF))
            return 1'b1;
        if (ctrl==`ALU_MULH &&
            (r1==32'hFFFFFFFF || r2==32'hFFFFFFFF))
            return 1'b1;
        if ((ctrl==`ALU_MULH || ctrl==`ALU_MULU || ctrl==`ALU_MULSU) &&
            (r1==32'h1 || r2==32'h1))
            return 1'b1;

        return 1'b0;
    endfunction

    // A01/A02: launch detection gated on md_req (the DUT's own
    // "(mul_en||div_en) && !op_issued" strobe) instead of !md_busy.
    // !md_busy alone is ambiguous during hold_req items: for a
    // special-case op the driver deliberately keeps alu_ctrl/rd_1/rd_2
    // valid for one cycle PAST completion (to exercise op_issued
    // holding the reload path closed), and on that held cycle
    // !md_busy && is_special_case(...) is true again for the SAME
    // already-finished instruction -- wrongly demanding a second busy
    // pulse. md_req is high for exactly the true pre-load edge
    // (op_issued hasn't latched yet) and is guaranteed low on that
    // later held cycle. Current RTL clears op_issued on the
    // shortcut_pending completion edge only if the instruction now
    // presented differs (by alu_ctrl/rd_1/rd_2) from the one that was
    // latched at load time -- for a held (unchanged) instruction it
    // holds op_issued set, so md_req cannot glitch high again on a
    // still-parked instruction. A01/A02 hold as written.
    property p_normal_busy_duration;
        @(posedge clk) disable iff (!rst_n)
        (md_req && !is_special_case(alu_ctrl, rd_1, rd_2))
        |-> ##1 md_busy [*33] ##1 !md_busy;
    endproperty
    A01_normal_busy_duration: assert property (p_normal_busy_duration)
        else $error("A01: md_busy not exactly 33 cycles for normal op");

    property p_special_one_cycle_busy;
        @(posedge clk) disable iff (!rst_n)
        (md_req && is_special_case(alu_ctrl, rd_1, rd_2))
        |=> md_busy ##1 !md_busy;
    endproperty
    A02_special_one_cycle_busy: assert property (p_special_one_cycle_busy)
        else $error("A02: md_busy not exactly 1 cycle for special-case op");

    property p_mutual_exclusion;
        @(posedge clk) disable iff (!rst_n)
        !(mul_active && div_active);
    endproperty
    A03_mutual_exclusion: assert property (p_mutual_exclusion)
        else $error("A03: mul_active and div_active both HIGH");

    property p_result_stability;
        @(posedge clk) disable iff (!rst_n)
        $fell(md_busy) |=> $stable(md_result) throughout (!md_busy [*1:$]);
    endproperty
    A04_result_stability: assert property (p_result_stability)
        else $error("A04: md_result changed after md_busy fell");

    property p_no_restart_during_busy;
        @(posedge clk) disable iff (!rst_n)
        md_busy |-> ##1 (md_busy || $fell(md_busy));
    endproperty
    A05_no_restart_during_busy: assert property (p_no_restart_during_busy)
        else $error("A05: md_busy dropped unexpectedly mid-operation");

    property p_rst_clears_state;
        @(posedge clk)
        (!rst_n) |=> (md_busy == 1'b0 && md_result == 32'h0);
    endproperty
    A06_rst_clears_state: assert property (p_rst_clears_state)
        else $error("A06: md_busy or md_result not cleared after reset");

    property p_no_x_md_result;
        @(posedge clk) disable iff (!rst_n)
        !$isunknown(md_result);
    endproperty
    A07_no_x_md_result: assert property (p_no_x_md_result)
        else $error("A07: X or Z on md_result");

    property p_no_x_md_busy;
        @(posedge clk) disable iff (!rst_n)
        !$isunknown(md_busy);
    endproperty
    A08_no_x_md_busy: assert property (p_no_x_md_busy)
        else $error("A08: X or Z on md_busy");

    // A09: md_req is combinational on alu_ctrl AND op_issued.
    // md_req == (mul_en || div_en) && !op_issued unconditionally, so
    // this property tracks whatever op_issued's current value is --
    // it stays valid regardless of which op_issued RTL variant is in
    // use, since it's just checking md_req's combinational definition,
    // not op_issued's own timing correctness (that's A10-A13).
    property p_md_req_combinational;
        @(posedge clk) disable iff (!rst_n)
        md_req == ((is_mul_op(alu_ctrl) || is_div_op(alu_ctrl)) && !op_issued);
    endproperty
    A09_md_req_combinational: assert property (p_md_req_combinational)
        else $error("A09: md_req != (mul_en || div_en) && !op_issued");

    // A10 -- the actual livelock-fix check. If md_busy falls (op
    // completion, incl. the shortcut_pending release cycle) while
    // alu_ctrl still decodes the SAME mul/div op (instruction still
    // parked in EX, pipeline hasn't advanced), op_issued must already
    // be asserted at that instant. That's what blocks
    // "mul_en && !op_issued" from re-firing and reloading count=0 on
    // an op that already finished.
    //
    // Current RTL's op_issued latch clears on the shortcut_pending
    // completion edge based on a comparison against alu_ctrl_reg/
    // rd_1_reg/rd_2_reg (the operands latched at load time): if the
    // instruction now presented is IDENTICAL to what was latched
    // (still parked, pipeline stalled), op_issued is driven back to 1
    // on that same edge, so this property holds; if a genuinely
    // DIFFERENT instruction is now presented, op_issued clears so the
    // new op can load -- that case is intentionally outside what this
    // property checks (see A10 doesn't need alu_ctrl to be "the same
    // op" in the general sense, only that whatever mul/div op is
    // showing is properly gated).
    property p_no_reload_while_ctrl_held;
        @(posedge clk) disable iff (!rst_n)
        ($fell(md_busy) && (is_mul_op(alu_ctrl) || is_div_op(alu_ctrl)))
        |-> op_issued;
    endproperty
    A10_no_reload_while_ctrl_held: assert property (p_no_reload_while_ctrl_held)
        else $error("A10: op completed with alu_ctrl still showing a mul/div op and op_issued NOT set -- reload/livelock risk");

    // A11/A12/A13 pin down all THREE branches of the DUT's op_issued
    // latch always block directly (rather than only exercising them
    // indirectly through A09/A10). A11 and A12 get abundant attempts
    // for free from the existing regression (every reset, and every
    // directed op since the driver de-asserts alu_ctrl right after
    // each item by default). A13 is the one that needs the widened
    // hold_req stimulus (see MulDivUnit_op_issued_full_coverage_seq).

    // A11: reset clears op_issued (mirrors A06, for the latch).
    // Unaffected by the shortcut_pending branch -- reset still takes
    // priority over every other branch in the DUT's always block.
    property p_rst_clears_op_issued;
        @(posedge clk)
        (!rst_n) |=> (op_issued == 1'b0);
    endproperty
    A11_rst_clears_op_issued: assert property (p_rst_clears_op_issued)
        else $error("A11: op_issued not cleared after reset");

    // A12: "clear" branch -- op_issued must drop within one cycle once
    // alu_ctrl stops decoding as a mul/div op. Still holds under the
    // current RTL: the new shortcut_pending branch only adds an
    // *earlier* clear point, it doesn't remove this one.
    property p_op_issued_clears_on_idle;
        @(posedge clk) disable iff (!rst_n)
        !(is_mul_op(alu_ctrl) || is_div_op(alu_ctrl)) |=> !op_issued;
    endproperty
    A12_op_issued_clears_on_idle: assert property (p_op_issued_clears_on_idle)
        else $error("A12: op_issued stayed set after alu_ctrl left mul/div decode");

    // A13: "hold" branch -- op_issued must NOT glitch low while
    // alu_ctrl keeps decoding the same op and op_issued is already set.
    //
    // Current RTL's completion-edge branch re-derives op_issued from
    // an operand comparison rather than holding it unconditionally,
    // so this property is only guaranteed for the case this TB's
    // hold_req stimulus actually drives: the SAME instruction (same
    // alu_ctrl/rd_1/rd_2) held across the completion edge. It is not
    // expected to hold if alu_ctrl/rd_1/rd_2 change to a genuinely
    // different mul/div instruction between load and completion,
    // since that's precisely the case the RTL is designed to clear
    // op_issued for.
    property p_op_issued_holds;
        @(posedge clk) disable iff (!rst_n)
        ((is_mul_op(alu_ctrl) || is_div_op(alu_ctrl)) && op_issued) |=> op_issued;
    endproperty
    A13_op_issued_holds: assert property (p_op_issued_holds)
        else $error("A13: op_issued glitched low while alu_ctrl still held the same op");

    C_normal_op:  cover property (@(posedge clk) disable iff (!rst_n)
        (is_mul_op(alu_ctrl)||is_div_op(alu_ctrl)) && !md_busy &&
        !is_special_case(alu_ctrl,rd_1,rd_2));

    C_special_op: cover property (@(posedge clk) disable iff (!rst_n)
        (is_mul_op(alu_ctrl)||is_div_op(alu_ctrl)) && !md_busy &&
        is_special_case(alu_ctrl,rd_1,rd_2));

    C_busy_high:  cover property (@(posedge clk) disable iff (!rst_n) md_busy);
    C_busy_fell:  cover property (@(posedge clk) disable iff (!rst_n) $fell(md_busy));
    C_rst_busy:   cover property (@(posedge clk) (!rst_n) && md_busy);

    // C_ctrl_held_across_completion: alu_ctrl held on the same mul/div
    // op across the busy->idle transition with op_issued still up at
    // the start of the window. Under the current operand-comparison
    // op_issued RTL, op_issued is re-derived (not just held) on that
    // edge, but for a genuinely-held instruction (rd_1/rd_2/alu_ctrl
    // unchanged from load time) it re-derives back to 1 -- so hitting
    // this cover point together with A10/A13 passing demonstrates the
    // reload guard actually held across the completion dip.
    C_ctrl_held_across_completion: cover property (@(posedge clk) disable iff (!rst_n)
        (is_mul_op(alu_ctrl) || is_div_op(alu_ctrl)) && op_issued
        ##1 $fell(md_busy) && (is_mul_op(alu_ctrl) || is_div_op(alu_ctrl)) && op_issued);

endmodule

`endif
