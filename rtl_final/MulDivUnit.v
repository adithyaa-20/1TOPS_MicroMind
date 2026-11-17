`include "header.vh"

module MulDivUnit #(
    parameter DATA_WIDTH  = 32,
    parameter CTRL_WIDTH  = 6,
    parameter COUNT_WIDTH = 6
)(
    input  wire                    clk,
    input  wire                    rst_n,        // active-LOW reset
    input  wire [CTRL_WIDTH-1:0]   alu_ctrl,
    input  wire [DATA_WIDTH-1:0]   rd_1,
    input  wire [DATA_WIDTH-1:0]   rd_2,
    output reg  [DATA_WIDTH-1:0]   md_result,
    output reg                     md_busy,
    output wire                    md_req        // combinational "op wants to start"
);

    localparam DWIDTH2   = DATA_WIDTH * 2;
    localparam REM_WIDTH = DATA_WIDTH + 1;

    // ============================================================
    // MULTIPLICATION SIGNALS
    // ============================================================
    wire                  mul_en;
    reg  [DWIDTH2-1:0]    product;
    wire [DWIDTH2-1:0]    product_next;
    wire [DWIDTH2-1:0]    neg_product_next;
    reg  [DWIDTH2-1:0]    m_reg;
    reg  [DATA_WIDTH-1:0] q_reg;
    reg                   mul_active;
    reg                   negate_mul_result;

    // ============================================================
    // DIVISION SIGNALS
    // ============================================================
    wire                  div_en;
    reg  [REM_WIDTH-1:0]  remainder;
    reg  [DATA_WIDTH-1:0] quotient;
    reg  [DATA_WIDTH-1:0] divisor;
    wire [DWIDTH2:0]      shifted_value;
    wire [REM_WIDTH-1:0]  temp_remainder;
    wire [DATA_WIDTH-1:0] quotient_next;
    reg                   div_active;
    reg                   negate_quotient;
    reg                   negate_remainder;

    // ============================================================
    // COMMON SIGNALS
    // ============================================================
    reg  [COUNT_WIDTH-1:0] count;
    reg  [CTRL_WIDTH-1:0]  alu_ctrl_reg;
    reg  [DATA_WIDTH-1:0]  rd_1_reg;   // operands latched at LOAD time,
    reg  [DATA_WIDTH-1:0]  rd_2_reg;   // used only to detect on completion
                                       // whether the SAME instruction is
                                       // still parked in EX (rd_1/rd_2/alu_ctrl
                                       // unchanged) vs a NEW one now present

    // ------------------------------------------------------------

    // md_result is already valid when this is set; the only job of
    // the extra cycle is to give HazardUnit's existing md_busy stall
    // one real cycle to fire, so downstream consumers of md_result
    // don't read it before it's registered.
    // ------------------------------------------------------------
    reg                     shortcut_pending;

    // ------------------------------------------------------------
    // op_issued: latches HIGH the cycle a MUL/DIV op is accepted and
    // stays HIGH for as long as that *same* instruction sits in EX
    // (alu_ctrl keeps decoding to a mul/div op), regardless of the
    // internal md_busy/shortcut_pending timing. This is the signal
    // that must gate re-acceptance of an op -- md_busy alone dips low
    // for one cycle on completion while the finished instruction is
    // still parked in EX (pipeline hasn't advanced yet), which made
    // "mul_en && !md_busy" and "md_req = ... && !md_busy" both fire a
    // second time on the SAME instruction, causing the load logic to
    // silently restart it from count=0 -- an infinite livelock, since
    // HazardUnit's freeze (driven by md_busy || md_req) never releases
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
    reg                     op_issued;

    // ============================================================
    // OPERATION ENABLE
    // ============================================================
    assign mul_en =
            (alu_ctrl == `ALU_MUL)   ||
            (alu_ctrl == `ALU_MULU)  ||
            (alu_ctrl == `ALU_MULSU) ||
            (alu_ctrl == `ALU_MULH);

    assign div_en =
            (alu_ctrl == `ALU_DIV)  ||
            (alu_ctrl == `ALU_DIVU) ||
            (alu_ctrl == `ALU_REM)  ||
            (alu_ctrl == `ALU_REMU);

    // md_req tells HazardUnit "an op is starting" the SAME cycle it
    // starts -- one cycle earlier than md_busy (a reg) can reflect it.
    // Gated on op_issued (not md_busy) so it only pulses once per
    // instruction, even across the one-cycle md_busy dip at completion.
    assign md_req = (mul_en || div_en) && !op_issued;

    // ============================================================
    // MULTIPLICATION COMBINATORIAL PATHS
    // ============================================================
    assign product_next     = (q_reg[0]) ? (product + m_reg) : product;
    assign neg_product_next = ~product_next + 1'b1;

    // ============================================================
    // DIVISION COMBINATORIAL PATHS
    // ============================================================
    assign shifted_value  = {remainder, quotient} << 1;
    assign temp_remainder = shifted_value[DWIDTH2:DATA_WIDTH] - {1'b0, divisor};
    assign quotient_next  =
            temp_remainder[DATA_WIDTH] ?
            {shifted_value[DATA_WIDTH-1:1], 1'b0} :
            {shifted_value[DATA_WIDTH-1:1], 1'b1};

    // ============================================================
    // ABSOLUTE VALUE WIRES
    // ============================================================
    wire [DATA_WIDTH-1:0] abs_rd1 =
            rd_1[DATA_WIDTH-1] ? (~rd_1 + 1'b1) : rd_1;
    wire [DATA_WIDTH-1:0] abs_rd2 =
            rd_2[DATA_WIDTH-1] ? (~rd_2 + 1'b1) : rd_2;

    // ============================================================
    // op_issued LATCH
    // ============================================================
    always @(posedge clk or negedge rst_n)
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
    end

    // ============================================================
    // MAIN SEQUENTIAL BLOCK
    // ============================================================
    always @(posedge clk or negedge rst_n)
    begin
        if (!rst_n)    // active-LOW: reset when rst_n=0
        begin
            md_result           <= `ZERO_32;
            md_busy             <= 1'b0;
            product             <= {DWIDTH2{1'b0}};
            m_reg               <= {DWIDTH2{1'b0}};
            q_reg               <= `ZERO_32;
            remainder           <= {REM_WIDTH{1'b0}};
            quotient            <= `ZERO_32;
            divisor             <= `ZERO_32;
            count               <= {COUNT_WIDTH{1'b0}};
            alu_ctrl_reg        <= {CTRL_WIDTH{1'b0}};
            rd_1_reg            <= {DATA_WIDTH{1'b0}};
            rd_2_reg            <= {DATA_WIDTH{1'b0}};
            mul_active          <= 1'b0;
            div_active          <= 1'b0;
            negate_mul_result   <= 1'b0;
            negate_quotient     <= 1'b0;
            negate_remainder    <= 1'b0;
            shortcut_pending    <= 1'b0;
        end
        else
        begin

            // ====================================================
            // MULTIPLICATION LOAD
            // ====================================================
            if (mul_en && !op_issued)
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

                // zero-operand shortcut: anything x 0 = 0
                if (rd_1 == `ZERO_32 || rd_2 == `ZERO_32)
                begin
                    md_busy          <= 1'b1;
                    shortcut_pending <= 1'b1;
                    mul_active       <= 1'b0;
                    div_active       <= 1'b0;
                    md_result        <= `ZERO_32;
                end
                // identity shortcut: rd_2 == 1
                else if (alu_ctrl == `ALU_MUL && rd_2 == `ONE_32)
                begin
                    md_busy          <= 1'b1;
                    shortcut_pending <= 1'b1;
                    mul_active       <= 1'b0;
                    div_active       <= 1'b0;
                    md_result        <= rd_1;
                end
                // identity shortcut: rd_1 == 1
                else if (alu_ctrl == `ALU_MUL && rd_1 == `ONE_32)
                begin
                    md_busy          <= 1'b1;
                    shortcut_pending <= 1'b1;
                    mul_active       <= 1'b0;
                    div_active       <= 1'b0;
                    md_result        <= rd_2;
                end
                // negation shortcut: rd_2 == -1
                else if (alu_ctrl == `ALU_MUL && rd_2 == `NEG_ONE_32)
                begin
                    md_busy          <= 1'b1;
                    shortcut_pending <= 1'b1;
                    mul_active       <= 1'b0;
                    div_active       <= 1'b0;
                    md_result        <= (~rd_1 + 1'b1);
                end
                // negation shortcut: rd_1 == -1
                else if (alu_ctrl == `ALU_MUL && rd_1 == `NEG_ONE_32)
                begin
                    md_busy          <= 1'b1;
                    shortcut_pending <= 1'b1;
                    mul_active       <= 1'b0;
                    div_active       <= 1'b0;
                    md_result        <= (~rd_2 + 1'b1);
                end
                // sign-extension shortcut: MULH, rd_2 == -1
                else if (alu_ctrl == `ALU_MULH && rd_2 == `NEG_ONE_32)
                begin
                    md_busy          <= 1'b1;
                    shortcut_pending <= 1'b1;
                    mul_active       <= 1'b0;
                    div_active       <= 1'b0;
                    md_result        <= rd_1[DATA_WIDTH-1] ? `ZERO_32 : `NEG_ONE_32;
                end
                // sign-extension shortcut: MULH, rd_1 == -1
                else if (alu_ctrl == `ALU_MULH && rd_1 == `NEG_ONE_32)
                begin
                    md_busy          <= 1'b1;
                    shortcut_pending <= 1'b1;
                    mul_active       <= 1'b0;
                    div_active       <= 1'b0;
                    md_result        <= rd_2[DATA_WIDTH-1] ? `ZERO_32 : `NEG_ONE_32;
                end
                // sign-extension shortcut: MULH/MULU/MULSU, operand == 1
                else if ((alu_ctrl == `ALU_MULH  ||
                          alu_ctrl == `ALU_MULU  ||
                          alu_ctrl == `ALU_MULSU) &&
                         (rd_1 == `ONE_32 || rd_2 == `ONE_32))
                begin
                    md_busy          <= 1'b1;
                    shortcut_pending <= 1'b1;
                    mul_active       <= 1'b0;
                    div_active       <= 1'b0;
                    if (alu_ctrl == `ALU_MULU)
                        // unsigned x unsigned, one operand is 1:
                        // upper 32 bits always 0
                        md_result <= `ZERO_32;
                    else if (alu_ctrl == `ALU_MULH) begin
                        // signed x signed, one operand is 1:
                        // upper 32 bits = sign extension of the other operand
                        if (rd_1 == `ONE_32)
                            md_result <= {32{rd_2[DATA_WIDTH-1]}};
                        else
                            md_result <= {32{rd_1[DATA_WIDTH-1]}};
                    end else begin
                        // MULSU: signed rd_1 x unsigned rd_2, one operand is 1:
                        if (rd_2 == `ONE_32)
                            // upper bits = sign extension of signed rd_1
                            md_result <= {32{rd_1[DATA_WIDTH-1]}};
                        else
                            // rd_1 == 1 (positive): upper bits = 0
                            md_result <= `ZERO_32;
                    end
                end
                else
                begin
                    if ((alu_ctrl == `ALU_MUL  ||
                         alu_ctrl == `ALU_MULH ||
                         alu_ctrl == `ALU_MULSU) && rd_1[DATA_WIDTH-1])
                        m_reg <= {{DATA_WIDTH{1'b0}}, (~rd_1 + 1'b1)};
                    else
                        m_reg <= {{DATA_WIDTH{1'b0}}, rd_1};

                    if ((alu_ctrl == `ALU_MUL ||
                         alu_ctrl == `ALU_MULH) && rd_2[DATA_WIDTH-1])
                        q_reg <= (~rd_2 + 1'b1);
                    else
                        q_reg <= rd_2;

                    if (alu_ctrl == `ALU_MUL ||
                        alu_ctrl == `ALU_MULH)
                        negate_mul_result <= rd_1[DATA_WIDTH-1] ^ rd_2[DATA_WIDTH-1];
                    else if (alu_ctrl == `ALU_MULSU)
                        negate_mul_result <= rd_1[DATA_WIDTH-1];
                    else
                        negate_mul_result <= 1'b0;

                    product          <= {DWIDTH2{1'b0}};
                    count            <= {COUNT_WIDTH{1'b0}};
                    md_busy          <= 1'b1;
                    mul_active       <= 1'b1;
                    div_active       <= 1'b0;
                    shortcut_pending <= 1'b0;
                end
            end

            // ====================================================
            // DIVISION LOAD
            // ====================================================
            else if (div_en && !op_issued)
            begin
                // Latch unconditionally here (covers every branch below,
                // shortcut and full-path alike) -- same reasoning as the
                // MUL load block above.
                alu_ctrl_reg <= alu_ctrl;
                rd_1_reg     <= rd_1;
                rd_2_reg     <= rd_2;

                // divide-by-zero shortcut (architectural fixed result)
                if (rd_2 == `ZERO_32)
                begin
                    md_busy          <= 1'b1;
                    shortcut_pending <= 1'b1;
                    mul_active       <= 1'b0;
                    div_active       <= 1'b0;
                    case (alu_ctrl)
                        `ALU_DIV  : md_result <= `NEG_ONE_32;
                        `ALU_DIVU : md_result <= `NEG_ONE_32;
                        `ALU_REM  : md_result <= rd_1;
                        `ALU_REMU : md_result <= rd_1;
                        default   : md_result <= `ZERO_32;
                    endcase
                end
                // signed-overflow shortcut: INT_MIN / -1 (architectural fixed result)
                else if ((alu_ctrl == `ALU_DIV || alu_ctrl == `ALU_REM) &&
                         (rd_1 == `INT_MIN_32) && (rd_2 == `NEG_ONE_32))
                begin
                    md_busy          <= 1'b1;
                    shortcut_pending <= 1'b1;
                    mul_active       <= 1'b0;
                    div_active       <= 1'b0;
                    case (alu_ctrl)
                        `ALU_DIV : md_result <= `INT_MIN_32;
                        `ALU_REM : md_result <= `ZERO_32;
                        default  : md_result <= `ZERO_32;
                    endcase
                end
                // zero-dividend shortcut: 0 / anything = 0
                else if (rd_1 == `ZERO_32)
                begin
                    md_busy          <= 1'b1;
                    shortcut_pending <= 1'b1;
                    mul_active       <= 1'b0;
                    div_active       <= 1'b0;
                    md_result        <= `ZERO_32;
                end
                // identity shortcut: divisor == 1
                else if (rd_2 == `ONE_32)
                begin
                    md_busy          <= 1'b1;
                    shortcut_pending <= 1'b1;
                    mul_active       <= 1'b0;
                    div_active       <= 1'b0;
                    case (alu_ctrl)
                        `ALU_DIV  : md_result <= rd_1;
                        `ALU_DIVU : md_result <= rd_1;
                        `ALU_REM  : md_result <= `ZERO_32;
                        `ALU_REMU : md_result <= `ZERO_32;
                        default   : md_result <= `ZERO_32;
                    endcase
                end
                // equal-operand shortcut: rd_1 == rd_2
                else if (rd_1 == rd_2)
                begin
                    md_busy          <= 1'b1;
                    shortcut_pending <= 1'b1;
                    mul_active       <= 1'b0;
                    div_active       <= 1'b0;
                    case (alu_ctrl)
                        `ALU_DIV  : md_result <= `ONE_32;
                        `ALU_DIVU : md_result <= `ONE_32;
                        `ALU_REM  : md_result <= `ZERO_32;
                        `ALU_REMU : md_result <= `ZERO_32;
                        default   : md_result <= `ZERO_32;
                    endcase
                end
                // magnitude-comparison shortcut (unsigned): rd_1 < rd_2
                else if ((alu_ctrl == `ALU_DIVU || alu_ctrl == `ALU_REMU) &&
                         (rd_1 < rd_2))
                begin
                    md_busy          <= 1'b1;
                    shortcut_pending <= 1'b1;
                    mul_active       <= 1'b0;
                    div_active       <= 1'b0;
                    case (alu_ctrl)
                        `ALU_DIVU : md_result <= `ZERO_32;
                        `ALU_REMU : md_result <= rd_1;
                        default   : md_result <= `ZERO_32;
                    endcase
                end
                // magnitude-comparison shortcut (signed): |rd_1| < |rd_2|
                else if ((alu_ctrl == `ALU_DIV || alu_ctrl == `ALU_REM) &&
                         (abs_rd1 < abs_rd2))
                begin
                    md_busy          <= 1'b1;
                    shortcut_pending <= 1'b1;
                    mul_active       <= 1'b0;
                    div_active       <= 1'b0;
                    case (alu_ctrl)
                        `ALU_DIV : md_result <= `ZERO_32;
                        `ALU_REM : md_result <= rd_1;
                        default  : md_result <= `ZERO_32;
                    endcase
                end
                else
                begin
                    if ((alu_ctrl == `ALU_DIV ||
                         alu_ctrl == `ALU_REM) && rd_1[DATA_WIDTH-1])
                        quotient <= (~rd_1 + 1'b1);
                    else
                        quotient <= rd_1;

                    if ((alu_ctrl == `ALU_DIV ||
                         alu_ctrl == `ALU_REM) && rd_2[DATA_WIDTH-1])
                        divisor <= (~rd_2 + 1'b1);
                    else
                        divisor <= rd_2;

                    negate_quotient <=
                            (alu_ctrl == `ALU_DIV) &&
                            (rd_1[DATA_WIDTH-1] ^ rd_2[DATA_WIDTH-1]);

                    negate_remainder <=
                            (alu_ctrl == `ALU_REM) &&
                            rd_1[DATA_WIDTH-1];

                    remainder        <= {REM_WIDTH{1'b0}};
                    count            <= {COUNT_WIDTH{1'b0}};
                    md_busy          <= 1'b1;
                    div_active       <= 1'b1;
                    mul_active       <= 1'b0;
                    shortcut_pending <= 1'b0;
                end
            end

            // ====================================================
            // EXECUTION
            // ====================================================
            else if (md_busy)
            begin
                // --------------------------------------------------

                // load cycle. This cycle just releases md_busy so
                // HazardUnit's existing (md_busy) stall condition
                // has covered exactly one cycle for the consumer.
                // Do NOT touch md_result here -- it's already correct.
                // --------------------------------------------------
                if (shortcut_pending)
                begin
                    md_busy          <= 1'b0;
                    shortcut_pending <= 1'b0;
                end

                else if (mul_active)
                begin
                    if (count == (DATA_WIDTH - 1))   // count==31
                    begin
                        shortcut_pending <= 1'b1;
                        mul_active <= 1'b0;
                        case (alu_ctrl_reg)
                            `ALU_MUL:
                            begin
                                if (negate_mul_result)
                                    md_result <= neg_product_next[DATA_WIDTH-1:0];
                                else
                                    md_result <= product_next[DATA_WIDTH-1:0];
                            end
                            `ALU_MULU:
                            begin
                                md_result <= product_next[DWIDTH2-1:DATA_WIDTH];
                            end
                            `ALU_MULSU:
                            begin
                                if (negate_mul_result)
                                    md_result <= neg_product_next[DWIDTH2-1:DATA_WIDTH];
                                else
                                    md_result <= product_next[DWIDTH2-1:DATA_WIDTH];
                            end
                            `ALU_MULH:
                            begin
                                if (negate_mul_result)
                                    md_result <= neg_product_next[DWIDTH2-1:DATA_WIDTH];
                                else
                                    md_result <= product_next[DWIDTH2-1:DATA_WIDTH];
                            end
                            default:
                                md_result <= `ZERO_32;
                        endcase
                    end
                    else
                    begin
                        product <= product_next;
                        m_reg   <= m_reg << 1;
                        q_reg   <= q_reg >> 1;
                        count   <= count + 1'b1;
                    end
                end

                else if (div_active)
                begin
                    if (count == (DATA_WIDTH - 1))   // count==31
                    begin
                        shortcut_pending <= 1'b1;
                        div_active <= 1'b0;
                        quotient   <= quotient_next;

                        if (temp_remainder[DATA_WIDTH])
                            remainder <= shifted_value[DWIDTH2:DATA_WIDTH];
                        else
                            remainder <= temp_remainder;

                        case (alu_ctrl_reg)
                            `ALU_DIV:
                            begin
                                if (negate_quotient)
                                    md_result <= ~quotient_next + 1'b1;
                                else
                                    md_result <= quotient_next;
                            end
                            `ALU_DIVU:
                            begin
                                md_result <= quotient_next;
                            end
                            `ALU_REM:
                            begin
                                if (negate_remainder)
                                begin
                                    if (temp_remainder[DATA_WIDTH])
                                        md_result <= ~shifted_value[DWIDTH2-1:DATA_WIDTH] + 1'b1;
                                    else
                                        md_result <= ~temp_remainder[DATA_WIDTH-1:0] + 1'b1;
                                end
                                else
                                begin
                                    if (temp_remainder[DATA_WIDTH])
                                        md_result <= shifted_value[DWIDTH2-1:DATA_WIDTH];
                                    else
                                        md_result <= temp_remainder[DATA_WIDTH-1:0];
                                end
                            end
                            `ALU_REMU:
                            begin
                                if (temp_remainder[DATA_WIDTH])
                                    md_result <= shifted_value[DWIDTH2-1:DATA_WIDTH];
                                else
                                    md_result <= temp_remainder[DATA_WIDTH-1:0];
                            end
                            default:
                                md_result <= `ZERO_32;
                        endcase
                    end
                    else
                    begin
                        remainder <= temp_remainder[DATA_WIDTH] ?
                                     shifted_value[DWIDTH2:DATA_WIDTH] :
                                     temp_remainder;
                        quotient  <= quotient_next;
                        count     <= count + 1'b1;
                    end
                end
            end
        end
    end

endmodule
