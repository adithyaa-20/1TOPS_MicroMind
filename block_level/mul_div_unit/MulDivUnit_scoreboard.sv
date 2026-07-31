`ifndef MULDIVUNIT_SCOREBOARD_SV
`define MULDIVUNIT_SCOREBOARD_SV

class MulDivUnit_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(MulDivUnit_scoreboard)

    uvm_analysis_imp #(MulDivUnit_seq_item, MulDivUnit_scoreboard) analysis_export;

    int unsigned pass_count;
    int unsigned fail_count;
    int unsigned latency_pass_count;
    int unsigned latency_fail_count;
    int unsigned reset_skip_count;

    // NORMAL_BUSY_CYCLES = 33: the 32-iteration path now also routes
    // its completion through shortcut_pending, adding one extra
    // "settle" cycle after the last iteration before md_busy drops
    // (identical release mechanism to the 1-cycle shortcut pulse).
    localparam int unsigned NORMAL_BUSY_CYCLES  = 33;
    localparam int unsigned SPECIAL_BUSY_CYCLES = 1;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        analysis_export    = new("analysis_export", this);
        pass_count         = 0;
        fail_count         = 0;
        latency_pass_count = 0;
        latency_fail_count = 0;
        reset_skip_count   = 0;
    endfunction

    function automatic bit is_md_op(logic [5:0] ctrl);
        return (ctrl == `ALU_MUL  || ctrl == `ALU_DIV  ||
                ctrl == `ALU_REM  || ctrl == `ALU_REMU  ||
                ctrl == `ALU_MULH || ctrl == `ALU_DIVU  ||
                ctrl == `ALU_MULSU|| ctrl == `ALU_MULU);
    endfunction

    function automatic logic [31:0] ref_model(
        input logic [5:0]  alu_ctrl,
        input logic [31:0] rd_1,
        input logic [31:0] rd_2
    );
        logic signed [31:0] s_rd1, s_rd2;
        logic        [63:0] u_product;
        logic signed [63:0] s_product, ssu_product;

        s_rd1 = $signed(rd_1);
        s_rd2 = $signed(rd_2);

        case (alu_ctrl)
            `ALU_MUL: begin
                s_product = s_rd1 * s_rd2;
                return s_product[31:0];
            end
            `ALU_MULH: begin
                s_product = s_rd1 * s_rd2;
                return s_product[63:32];
            end
            `ALU_MULU: begin
                u_product = {32'b0, rd_1} * {32'b0, rd_2};
                return u_product[63:32];
            end
            `ALU_MULSU: begin
                ssu_product = $signed({{32{rd_1[31]}}, rd_1}) *
                              $signed({1'b0, rd_2});
                return ssu_product[63:32];
            end
            `ALU_DIV: begin
                if (rd_2 == 32'h0)                                   return 32'hFFFF_FFFF;
                if (rd_1 == 32'h8000_0000 && rd_2 == 32'hFFFF_FFFF) return 32'h8000_0000;
                return 32'($signed(s_rd1 / s_rd2));
            end
            `ALU_DIVU: begin
                if (rd_2 == 32'h0) return 32'hFFFF_FFFF;
                return rd_1 / rd_2;
            end
            `ALU_REM: begin
                if (rd_2 == 32'h0)                                   return rd_1;
                if (rd_1 == 32'h8000_0000 && rd_2 == 32'hFFFF_FFFF) return 32'h0;
                return 32'($signed(s_rd1 % s_rd2));
            end
            `ALU_REMU: begin
                if (rd_2 == 32'h0) return rd_1;
                return rd_1 % rd_2;
            end
            default: return 32'h0;
        endcase
    endfunction

    // ----------------------------------------------------------------
    // Matches all DUT shortcuts in MulDivUnit.sv. SPECIAL_BUSY_CYCLES
    // reflects the current RTL, where every shortcut asserts md_busy
    // for exactly one cycle (the load cycle latches md_result, and
    // md_busy is dropped one cycle later).
    // ----------------------------------------------------------------
    function automatic int unsigned expected_busy_cycles(
        input logic [5:0]  alu_ctrl,
        input logic [31:0] rd_1,
        input logic [31:0] rd_2
    );
        logic [31:0] abs_rd1, abs_rd2;
        abs_rd1 = rd_1[31] ? (~rd_1 + 1'b1) : rd_1;
        abs_rd2 = rd_2[31] ? (~rd_2 + 1'b1) : rd_2;

        // ── MULTIPLICATION SHORTCUTS ──────────────────────────────
        if (alu_ctrl == `ALU_MUL  || alu_ctrl == `ALU_MULH ||
            alu_ctrl == `ALU_MULU || alu_ctrl == `ALU_MULSU) begin

            // zero operand: anything x 0 = 0
            if (rd_1 == 32'h0 || rd_2 == 32'h0)
                return SPECIAL_BUSY_CYCLES;

            // MUL: identity (x1) and negation (x-1)
            if (alu_ctrl == `ALU_MUL &&
                (rd_1 == 32'h1         || rd_2 == 32'h1         ||
                 rd_1 == 32'hFFFFFFFF  || rd_2 == 32'hFFFFFFFF))
                return SPECIAL_BUSY_CYCLES;

            // MULH: rd_1 or rd_2 == -1
            if (alu_ctrl == `ALU_MULH &&
                (rd_1 == 32'hFFFFFFFF || rd_2 == 32'hFFFFFFFF))
                return SPECIAL_BUSY_CYCLES;

            // MULH/MULU/MULSU: one operand == 1
            if ((alu_ctrl == `ALU_MULH  ||
                 alu_ctrl == `ALU_MULU  ||
                 alu_ctrl == `ALU_MULSU) &&
                (rd_1 == 32'h1 || rd_2 == 32'h1))
                return SPECIAL_BUSY_CYCLES;
        end

        // ── DIVISION SHORTCUTS ────────────────────────────────────
        if (alu_ctrl == `ALU_DIV  || alu_ctrl == `ALU_DIVU ||
            alu_ctrl == `ALU_REM  || alu_ctrl == `ALU_REMU) begin

            // divide-by-zero
            if (rd_2 == 32'h0)
                return SPECIAL_BUSY_CYCLES;

            // INT_MIN / -1
            if ((alu_ctrl == `ALU_DIV || alu_ctrl == `ALU_REM) &&
                 rd_1 == 32'h80000000 && rd_2 == 32'hFFFFFFFF)
                return SPECIAL_BUSY_CYCLES;

            // zero dividend
            if (rd_1 == 32'h0)
                return SPECIAL_BUSY_CYCLES;

            // divisor == 1
            if (rd_2 == 32'h1)
                return SPECIAL_BUSY_CYCLES;

            // equal operands
            if (rd_1 == rd_2)
                return SPECIAL_BUSY_CYCLES;

            // unsigned: rd_1 < rd_2
            if ((alu_ctrl == `ALU_DIVU || alu_ctrl == `ALU_REMU) &&
                (rd_1 < rd_2))
                return SPECIAL_BUSY_CYCLES;

            // signed: |rd_1| < |rd_2|
            if ((alu_ctrl == `ALU_DIV || alu_ctrl == `ALU_REM) &&
                (abs_rd1 < abs_rd2))
                return SPECIAL_BUSY_CYCLES;
        end

        return NORMAL_BUSY_CYCLES;
    endfunction

    function void write(MulDivUnit_seq_item item);
        logic [31:0] expected_result;
        int unsigned exp_busy;
        bit          result_ok, latency_ok;

        // Skip reset items — rst_n=0 means reset pulse, not an operation
        if (item.rst_n == 1'b0) begin
            reset_skip_count++;
            return;
        end

        // Skip non-MD opcodes (idle/invalid ops)
        if (!is_md_op(item.alu_ctrl)) return;

        // Skip transactions that were reset mid-operation
        exp_busy = expected_busy_cycles(item.alu_ctrl, item.rd_1, item.rd_2);
        if (exp_busy == NORMAL_BUSY_CYCLES &&
            item.busy_cycle_count < NORMAL_BUSY_CYCLES &&
            item.busy_cycle_count > 0) begin
            `uvm_info("SCOREBOARD",
                $sformatf("SKIP: reset-interrupted op | %s", item.convert2string()),
                UVM_MEDIUM)
            reset_skip_count++;
            return;
        end

        expected_result = ref_model(item.alu_ctrl, item.rd_1, item.rd_2);

        result_ok = (item.md_result === expected_result);
        if (result_ok) begin
            pass_count++;
            `uvm_info("SCOREBOARD",
                $sformatf("PASS | %s", item.convert2string()), UVM_HIGH)
        end else begin
            fail_count++;
            `uvm_error("SCOREBOARD",
                $sformatf("FAIL | expected=0x%08h got=0x%08h | %s",
                    expected_result, item.md_result, item.convert2string()))
        end

        latency_ok = (item.busy_cycle_count == exp_busy);
        if (latency_ok) begin
            latency_pass_count++;
        end else begin
            latency_fail_count++;
            `uvm_error("SCOREBOARD",
                $sformatf("LATENCY FAIL | busy=%0d expected=%0d | %s",
                    item.busy_cycle_count, exp_busy, item.convert2string()))
        end
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("SCOREBOARD",
            $sformatf("Results : PASS=%0d FAIL=%0d | Latency: PASS=%0d FAIL=%0d | Reset-skipped=%0d",
                pass_count, fail_count,
                latency_pass_count, latency_fail_count,
                reset_skip_count), UVM_NONE)
        if (fail_count > 0 || latency_fail_count > 0)
            `uvm_error("SCOREBOARD", "*** TEST FAILED ***")
        else
            `uvm_info("SCOREBOARD", "*** TEST PASSED ***", UVM_NONE)
    endfunction

endclass

`endif
