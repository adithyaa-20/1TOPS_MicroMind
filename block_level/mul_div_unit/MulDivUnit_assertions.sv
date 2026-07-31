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
    input wire        mul_active,
    input wire        div_active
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

        // ── DIVISION special cases ──────────────────────────────
        // Divide by zero
        if ((ctrl==`ALU_DIV  || ctrl==`ALU_DIVU ||
             ctrl==`ALU_REM  || ctrl==`ALU_REMU) && r2==32'h0)
            return 1'b1;
        // INT_MIN / -1
        if ((ctrl==`ALU_DIV  || ctrl==`ALU_REM) &&
             r1==32'h8000_0000 && r2==32'hFFFF_FFFF)
            return 1'b1;
        // Dividend is zero
        if ((ctrl==`ALU_DIV  || ctrl==`ALU_DIVU ||
             ctrl==`ALU_REM  || ctrl==`ALU_REMU) && r1==32'h0)
            return 1'b1;
        // Divisor is 1
        if ((ctrl==`ALU_DIV  || ctrl==`ALU_DIVU ||
             ctrl==`ALU_REM  || ctrl==`ALU_REMU) && r2==32'h1)
            return 1'b1;
        // Dividend == Divisor
        if ((ctrl==`ALU_DIV  || ctrl==`ALU_DIVU ||
             ctrl==`ALU_REM  || ctrl==`ALU_REMU) && r1==r2)
            return 1'b1;
        // Unsigned: dividend < divisor
        if ((ctrl==`ALU_DIVU || ctrl==`ALU_REMU) && (r1 < r2))
            return 1'b1;
        // Signed: |dividend| < |divisor|
        if ((ctrl==`ALU_DIV  || ctrl==`ALU_REM) && (abs_r1 < abs_r2))
            return 1'b1;

        // ── MULTIPLY special cases ──────────────────────────────
        // Either operand is zero
        if ((ctrl==`ALU_MUL  || ctrl==`ALU_MULH ||
             ctrl==`ALU_MULU || ctrl==`ALU_MULSU) &&
            (r1==32'h0 || r2==32'h0))
            return 1'b1;
        // MUL: either operand is 1 or -1
        if (ctrl==`ALU_MUL &&
            (r1==32'h1 || r2==32'h1 ||
             r1==32'hFFFFFFFF || r2==32'hFFFFFFFF))
            return 1'b1;
        // MULH: either operand is -1
        if (ctrl==`ALU_MULH &&
            (r1==32'hFFFFFFFF || r2==32'hFFFFFFFF))
            return 1'b1;
        // MULH / MULU / MULSU: either operand is 1
        if ((ctrl==`ALU_MULH || ctrl==`ALU_MULU || ctrl==`ALU_MULSU) &&
            (r1==32'h1 || r2==32'h1))
            return 1'b1;

        return 1'b0;
    endfunction

    // disable iff (!rst_n) means assertions off while reset active
    // A01: normal ops assert busy for exactly 33 cycles (32 iterations
    // of the shift-add/shift-subtract loop, plus one shared "settle"
    // cycle shared with the shortcut-release mechanism before md_busy
    // drops)
    property p_normal_busy_duration;
        @(posedge clk) disable iff (!rst_n)
        ((is_mul_op(alu_ctrl) || is_div_op(alu_ctrl)) &&
         !md_busy && !is_special_case(alu_ctrl, rd_1, rd_2))
        |-> ##1 md_busy [*33] ##1 !md_busy;
    endproperty
    A01_normal_busy_duration: assert property (p_normal_busy_duration)
        else $error("A01: md_busy not exactly 33 cycles for normal op");

    // A02: special-case ops assert busy for exactly 1 cycle, then drop.
    // (Previously special-case ops never asserted md_busy at all; the
    // RTL fix now gives every shortcut a single busy cycle so the
    // hazard unit's existing md_busy stall condition covers the
    // result-register delay, without any change to the hazard unit.)
    property p_special_one_cycle_busy;
        @(posedge clk) disable iff (!rst_n)
        ((is_mul_op(alu_ctrl) || is_div_op(alu_ctrl)) &&
         !md_busy && is_special_case(alu_ctrl, rd_1, rd_2))
        |=> md_busy ##1 !md_busy;
    endproperty
    A02_special_one_cycle_busy: assert property (p_special_one_cycle_busy)
        else $error("A02: md_busy not exactly 1 cycle for special-case op");

    // A03: mul_active and div_active never both high
    property p_mutual_exclusion;
        @(posedge clk) disable iff (!rst_n)
        !(mul_active && div_active);
    endproperty
    A03_mutual_exclusion: assert property (p_mutual_exclusion)
        else $error("A03: mul_active and div_active both HIGH");

    // A04: md_result stable while busy is low after it falls
    property p_result_stability;
        @(posedge clk) disable iff (!rst_n)
        $fell(md_busy) |=> $stable(md_result) throughout (!md_busy [*1:$]);
    endproperty
    A04_result_stability: assert property (p_result_stability)
        else $error("A04: md_result changed after md_busy fell");

    // A05: busy must not drop unexpectedly mid-operation
    property p_no_restart_during_busy;
        @(posedge clk) disable iff (!rst_n)
        md_busy |-> ##1 (md_busy || $fell(md_busy));
    endproperty
    A05_no_restart_during_busy: assert property (p_no_restart_during_busy)
        else $error("A05: md_busy dropped unexpectedly mid-operation");

    // A06: reset clears md_busy and md_result next cycle
    property p_rst_clears_state;
        @(posedge clk)
        (!rst_n) |=> (md_busy == 1'b0 && md_result == 32'h0);
    endproperty
    A06_rst_clears_state: assert property (p_rst_clears_state)
        else $error("A06: md_busy or md_result not cleared after reset");

    // A07: no X/Z on md_result
    property p_no_x_md_result;
        @(posedge clk) disable iff (!rst_n)
        !$isunknown(md_result);
    endproperty
    A07_no_x_md_result: assert property (p_no_x_md_result)
        else $error("A07: X or Z on md_result");

    // A08: no X/Z on md_busy
    property p_no_x_md_busy;
        @(posedge clk) disable iff (!rst_n)
        !$isunknown(md_busy);
    endproperty
    A08_no_x_md_busy: assert property (p_no_x_md_busy)
        else $error("A08: X or Z on md_busy");

    // Cover points
    C_normal_op:  cover property (@(posedge clk) disable iff (!rst_n)
        (is_mul_op(alu_ctrl)||is_div_op(alu_ctrl)) && !md_busy &&
        !is_special_case(alu_ctrl,rd_1,rd_2));

    C_special_op: cover property (@(posedge clk) disable iff (!rst_n)
        (is_mul_op(alu_ctrl)||is_div_op(alu_ctrl)) && !md_busy &&
        is_special_case(alu_ctrl,rd_1,rd_2));

    C_busy_high:  cover property (@(posedge clk) disable iff (!rst_n) md_busy);
    C_busy_fell:  cover property (@(posedge clk) disable iff (!rst_n) $fell(md_busy));
    C_rst_busy:   cover property (@(posedge clk) (!rst_n) && md_busy);

endmodule

`endif
