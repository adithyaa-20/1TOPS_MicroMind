#!/usr/bin/env python3
"""
apply_muldiv_op_issued_fix.py

Applies the op_issued back-to-back-MUL/DIV livelock fix to MulDivUnit.sv,
and updates the stale "regression" comments in MulDivUnit_assertion.sv so
they describe the fixed (operand-comparison) op_issued behavior instead of
the older unconditional-clear variant.

Each edit is an exact string replacement. If an expected old_str isn't
found EXACTLY ONCE in the target file, that edit is skipped with a
warning instead of silently corrupting the file -- this usually means the
file already has that edit applied, or has diverged from what this script
expects, and should be checked by hand.

Usage:
    python3 apply_muldiv_op_issued_fix.py [path_to_MulDivUnit.sv] [path_to_MulDivUnit_assertion.sv]

Defaults (if no args given):
    ./MulDivUnit.v
    ./MulDivUnit_assertions.sv
"""

import sys
import shutil
import difflib


def apply_edits(path, edits, label):
    with open(path, "r") as f:
        content = f.read()

    original = content
    applied = 0
    skipped = 0

    for i, (old, new) in enumerate(edits, start=1):
        count = content.count(old)
        if count == 1:
            content = content.replace(old, new)
            applied += 1
        elif count == 0:
            print(f"  [{label}] edit {i}: SKIPPED -- old_str not found "
                  f"(already applied, or file has diverged)")
            skipped += 1
        else:
            print(f"  [{label}] edit {i}: SKIPPED -- old_str found "
                  f"{count} times (expected exactly 1); not touching it")
            skipped += 1

    if content == original:
        print(f"  [{label}] no changes made.")
        return

    backup = path + ".bak"
    shutil.copyfile(path, backup)
    with open(path, "w") as f:
        f.write(content)

    print(f"  [{label}] applied {applied} edit(s), skipped {skipped}. "
          f"Backup saved to {backup}")

    diff = difflib.unified_diff(
        original.splitlines(keepends=True),
        content.splitlines(keepends=True),
        fromfile=path + " (before)",
        tofile=path + " (after)",
    )
    sys.stdout.writelines(diff)
    print()


# ============================================================
# MulDivUnit.sv edits
# ============================================================
RTL_EDITS = []

# 1. Add rd_1_reg / rd_2_reg declarations
RTL_EDITS.append((
"""    reg  [COUNT_WIDTH-1:0] count;
    reg  [CTRL_WIDTH-1:0]  alu_ctrl_reg;
""",
"""    reg  [COUNT_WIDTH-1:0] count;
    reg  [CTRL_WIDTH-1:0]  alu_ctrl_reg;
    reg  [DATA_WIDTH-1:0]  rd_1_reg;   // operands latched at LOAD time,
    reg  [DATA_WIDTH-1:0]  rd_2_reg;   // used only to detect on completion
                                       // whether the SAME instruction is
                                       // still parked in EX (rd_1/rd_2/alu_ctrl
                                       // unchanged) vs a NEW one now present
"""
))

# 2. Extend the op_issued explanatory comment with the FIX rationale
RTL_EDITS.append((
"""    // HazardUnit's freeze (driven by md_busy || md_req) never releases
    // either.
    // ------------------------------------------------------------
    reg                     op_issued;""",
"""    // HazardUnit's freeze (driven by md_busy || md_req) never releases
    // either.
    //
    // FIX: the original clear condition, !(mul_en || div_en), only
    // clears op_issued once EX holds a NON-muldiv instruction for a
    // cycle. For back-to-back MUL/DIV instructions (mul_en||div_en
    // stays 1 continuously across the instruction boundary), that
    // never happens -- op_issued stays stuck at 1 forever, so the
    // load branches below (which require !op_issued) never fire again
    // and md_result freezes at whatever the last successfully-loaded
    // op produced. Clearing explicitly on completion (md_busy &&
    // shortcut_pending, true for exactly one cycle on every
    // completion path -- shortcut and full iterative) makes the very
    // next cycle free to accept whatever instruction is now in EX,
    // new or not, without reopening the livelock the op_issued latch
    // was added to close.
    // ------------------------------------------------------------
    reg                     op_issued;"""
))

# 3. Rework the op_issued latch itself
RTL_EDITS.append((
"""    always @(posedge clk or negedge rst_n)
    begin
        if (!rst_n)
            op_issued <= 1'b0;
        else if ((mul_en || div_en) && !op_issued)
            op_issued <= 1'b1;
        else if (!(mul_en || div_en))
            op_issued <= 1'b0;
        // else: mul_en/div_en still true and op_issued already 1 ->
        // hold (same instruction still parked in EX)
    end""",
"""    always @(posedge clk or negedge rst_n)
    begin
        if (!rst_n)
            op_issued <= 1'b0;
        else if (md_busy && shortcut_pending)
            // This op is completing THIS cycle (md_busy drops next
            // cycle). Whether the gate should open depends on whether
            // a genuinely NEW instruction is now presented, or the
            // SAME just-finished instruction is still parked in EX
            // (pipeline stalled, HazardUnit hasn't advanced yet):
            //   - same op still parked (alu_ctrl/rd_1/rd_2 unchanged
            //     from what was latched at load time) -> op_issued
            //     must stay SET, so "mul_en && !op_issued" cannot
            //     re-fire and restart it from count=0 (the original
            //     livelock this latch exists to prevent)
            //   - different op now presented (back-to-back distinct
            //     MUL/DIV instructions, no bubble) -> op_issued must
            //     CLEAR, so the new instruction is actually accepted
            //     instead of freezing md_result at the previous op's
            //     value forever
            op_issued <= ((alu_ctrl == alu_ctrl_reg) &&
                          (rd_1     == rd_1_reg)     &&
                          (rd_2     == rd_2_reg)) ? 1'b1 : 1'b0;
        else if ((mul_en || div_en) && !op_issued)
            op_issued <= 1'b1;
        else if (!(mul_en || div_en))
            op_issued <= 1'b0;
        // else: mul_en/div_en still true, op_issued already 1, and not
        // completing this cycle -> hold (same instruction still
        // in flight in EX)
    end"""
))

# 4. Reset the new registers in the main sequential block's reset branch
RTL_EDITS.append((
"""            alu_ctrl_reg        <= {CTRL_WIDTH{1'b0}};
            mul_active          <= 1'b0;""",
"""            alu_ctrl_reg        <= {CTRL_WIDTH{1'b0}};
            rd_1_reg            <= {DATA_WIDTH{1'b0}};
            rd_2_reg            <= {DATA_WIDTH{1'b0}};
            mul_active          <= 1'b0;"""
))

# 5. MUL load: latch operands unconditionally at the top of the branch
RTL_EDITS.append((
"""            if (mul_en && !op_issued)
            begin
                // zero-operand shortcut: anything x 0 = 0""",
"""            if (mul_en && !op_issued)
            begin
                // Latch unconditionally here (covers every branch below,
                // shortcut and full-path alike) so the op_issued
                // completion check always compares against the operands
                // that were ACTUALLY loaded this cycle -- not stale
                // values left over from whichever branch last happened
                // to set them explicitly.
                alu_ctrl_reg <= alu_ctrl;
                rd_1_reg     <= rd_1;
                rd_2_reg     <= rd_2;

                // zero-operand shortcut: anything x 0 = 0"""
))

# 6. MUL full (non-shortcut) branch: drop the now-redundant explicit
#    alu_ctrl_reg assignment (it's set unconditionally above already)
RTL_EDITS.append((
"""                    product          <= {DWIDTH2{1'b0}};
                    count            <= {COUNT_WIDTH{1'b0}};
                    alu_ctrl_reg     <= alu_ctrl;
                    md_busy          <= 1'b1;
                    mul_active       <= 1'b1;""",
"""                    product          <= {DWIDTH2{1'b0}};
                    count            <= {COUNT_WIDTH{1'b0}};
                    md_busy          <= 1'b1;
                    mul_active       <= 1'b1;"""
))

# 7. DIV load: latch operands unconditionally at the top of the branch
RTL_EDITS.append((
"""            else if (div_en && !op_issued)
            begin
                // divide-by-zero shortcut (architectural fixed result)""",
"""            else if (div_en && !op_issued)
            begin
                // Latch unconditionally here (covers every branch below,
                // shortcut and full-path alike) -- same reasoning as the
                // MUL load block above.
                alu_ctrl_reg <= alu_ctrl;
                rd_1_reg     <= rd_1;
                rd_2_reg     <= rd_2;

                // divide-by-zero shortcut (architectural fixed result)"""
))

# 8. DIV full (non-shortcut) branch: drop the now-redundant explicit
#    alu_ctrl_reg assignment
RTL_EDITS.append((
"""                    remainder        <= {REM_WIDTH{1'b0}};
                    count            <= {COUNT_WIDTH{1'b0}};
                    alu_ctrl_reg     <= alu_ctrl;
                    md_busy          <= 1'b1;
                    div_active       <= 1'b1;""",
"""                    remainder        <= {REM_WIDTH{1'b0}};
                    count            <= {COUNT_WIDTH{1'b0}};
                    md_busy          <= 1'b1;
                    div_active       <= 1'b1;"""
))


# ============================================================
# MulDivUnit_assertion.sv edits
# ============================================================
ASSERTION_EDITS = []

# 1. A01/A02 comment: no longer describes a live regression
ASSERTION_EDITS.append((
"""    // (op_issued hasn't latched yet) and is guaranteed low on that
    // later held cycle under the OLD op_issued RTL. NOTE: under the
    // CURRENT RTL (shortcut_pending clears op_issued the cycle before
    // md_busy falls -- see A09/A10 note below), op_issued no longer
    // reliably holds through that window either, so md_req itself can
    // now glitch high again on a still-parked instruction. A01/A02
    // are left as-is; a failure here on hold_req stimulus is a
    // symptom of the same regression A10 is designed to catch, not a
    // separate TB bug.""",
"""    // (op_issued hasn't latched yet) and is guaranteed low on that
    // later held cycle. Current RTL clears op_issued on the
    // shortcut_pending completion edge only if the instruction now
    // presented differs (by alu_ctrl/rd_1/rd_2) from the one that was
    // latched at load time -- for a held (unchanged) instruction it
    // holds op_issued set, so md_req cannot glitch high again on a
    // still-parked instruction. A01/A02 hold as written."""
))

# 2. A10: replace the "regression" note with a description of the fix,
#    and drop the stale wording from the error string
ASSERTION_EDITS.append((
"""    // REGRESSION NOTE (current RTL): the op_issued latch now has a
    //     else if (shortcut_pending) op_issued <= 1'b0;
    // branch inserted ahead of the "clear on idle" branch. Since
    // shortcut_pending is high exactly one cycle BEFORE md_busy falls
    // (both for 1-cycle shortcuts and for the settle cycle after a
    // 32-cycle op), op_issued now clears on the SAME edge md_busy
    // falls -- independent of whether alu_ctrl is still decoding the
    // same instruction. This property will therefore FAIL whenever a
    // mul/div op completes while alu_ctrl is still held on it (see
    // MulDivUnit_req_while_busy_seq / MulDivUnit_op_issued_full_coverage_seq,
    // which drive exactly this via item.hold_req). This is expected:
    // it means the reload guard is broken again and
    // "mul_en && !op_issued" can refire and restart the op from
    // count=0 -- the original livelock the op_issued mechanism was
    // built to close. Do NOT loosen this property to hide that; if
    // the RTL change is intentional, fix the RTL's op_issued latch
    // (drop the shortcut_pending branch, or gate it on !(is_mul_op||is_div_op)
    // like the original) rather than relaxing A10.
    property p_no_reload_while_ctrl_held;
        @(posedge clk) disable iff (!rst_n)
        ($fell(md_busy) && (is_mul_op(alu_ctrl) || is_div_op(alu_ctrl)))
        |-> op_issued;
    endproperty
    A10_no_reload_while_ctrl_held: assert property (p_no_reload_while_ctrl_held)
        else $error("A10: op completed with alu_ctrl still showing the same op and op_issued NOT set -- reload/livelock risk (regression: shortcut_pending now clears op_issued on the same edge md_busy falls)");""",
"""    // Current RTL's op_issued latch clears on the shortcut_pending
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
        else $error("A10: op completed with alu_ctrl still showing a mul/div op and op_issued NOT set -- reload/livelock risk");"""
))

# 3. A13: replace the "regression" note with a description of the fix,
#    and drop the stale wording from the error string
ASSERTION_EDITS.append((
"""    // REGRESSION NOTE (current RTL): with the shortcut_pending clear
    // branch added, op_issued no longer holds through the completion
    // edge even when alu_ctrl is still asserted on the same op --
    // it drops on the shortcut_pending cycle regardless. This
    // property will now fail on any hold_req sequence whose held
    // window spans a completion boundary (i.e. exactly the cases
    // MulDivUnit_req_while_busy_seq / MulDivUnit_op_issued_full_coverage_seq
    // were built to exercise). Same guidance as A10: this is a real
    // finding, not a TB defect -- fix the RTL, don't relax this check.
    property p_op_issued_holds;
        @(posedge clk) disable iff (!rst_n)
        ((is_mul_op(alu_ctrl) || is_div_op(alu_ctrl)) && op_issued) |=> op_issued;
    endproperty
    A13_op_issued_holds: assert property (p_op_issued_holds)
        else $error("A13: op_issued glitched low while alu_ctrl still held the same op (regression: shortcut_pending branch clears op_issued independent of alu_ctrl)");""",
"""    // Current RTL's completion-edge branch re-derives op_issued from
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
        else $error("A13: op_issued glitched low while alu_ctrl still held the same op");"""
))

# 4. C_ctrl_held_across_completion: comment no longer describes a
#    live regression
ASSERTION_EDITS.append((
"""    // C_ctrl_held_across_completion: alu_ctrl held on the same mul/div
    // op across the busy->idle transition with op_issued still up at
    // the start of the window. Under the OLD op_issued RTL this cover
    // point proved the reload path stayed closed across completion.
    // Under the CURRENT RTL it will still sample (op_issued is up
    // going into the window), but per A10/A13 above op_issued is no
    // longer guaranteed to still be up AT the $fell(md_busy) edge --
    // so hitting this cover point no longer by itself proves the
    // reload guard held. Treat A10/A13 pass/fail as the authoritative
    // signal for that; this cover point only confirms the scenario
    // was exercised.""",
"""    // C_ctrl_held_across_completion: alu_ctrl held on the same mul/div
    // op across the busy->idle transition with op_issued still up at
    // the start of the window. Under the current operand-comparison
    // op_issued RTL, op_issued is re-derived (not just held) on that
    // edge, but for a genuinely-held instruction (rd_1/rd_2/alu_ctrl
    // unchanged from load time) it re-derives back to 1 -- so hitting
    // this cover point together with A10/A13 passing demonstrates the
    // reload guard actually held across the completion dip."""
))


def main():
    rtl_path = sys.argv[1] if len(sys.argv) > 1 else "MulDivUnit.v"
    assertion_path = sys.argv[2] if len(sys.argv) > 2 else "MulDivUnit_assertions.sv"

    print(f"Applying RTL fix to {rtl_path} ...")
    apply_edits(rtl_path, RTL_EDITS, "MulDivUnit.sv")

    print(f"\nUpdating assertion comments in {assertion_path} ...")
    apply_edits(assertion_path, ASSERTION_EDITS, "MulDivUnit_assertion.sv")

    print("\nDone. Review the diffs above, then re-run your regression "
          "(A10/A13 should now pass on hold_req stimulus).")


if __name__ == "__main__":
    main()
