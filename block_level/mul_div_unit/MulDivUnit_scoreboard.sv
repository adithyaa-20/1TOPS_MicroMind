// ============================================================
// muldiv_scoreboard.sv — UVM Scoreboard for MulDivUnit
// Stateful golden model — checks result AND busy latency
// ============================================================
`ifndef MULDIV_SCOREBOARD_SV
`define MULDIV_SCOREBOARD_SV

class muldiv_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(muldiv_scoreboard)

    uvm_analysis_imp #(muldiv_seq_item, muldiv_scoreboard) ap_imp;

    // Counters
    int unsigned pass_cnt  = 0;
    int unsigned fail_cnt  = 0;
    int unsigned total_cnt = 0;

    function new(string name = "muldiv_scoreboard", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap_imp = new("ap_imp", this);
    endfunction

    // --------------------------------------------------------
    // write — called by monitor's ap_port on each completed op
    // --------------------------------------------------------
    function void write(muldiv_seq_item tx);
        logic [31:0] exp_result;
        int unsigned exp_cycles;
        logic signed_overflow;
        logic div_by_zero;

        total_cnt++;

        // ---- Determine expected result using behavioral model ----
        compute_expected(tx.alu_ctrl, tx.rd_1, tx.rd_2,
                         exp_result, exp_cycles,
                         signed_overflow, div_by_zero);

        // ---- Result Check ----
        if (tx.dec_md_result !== exp_result) begin
            `uvm_error("SBD_FAIL",
                $sformatf("[TC FAIL] alu_ctrl=%0d rd_1=0x%08X rd_2=0x%08X | got=0x%08X exp=0x%08X",
                    tx.alu_ctrl, tx.rd_1, tx.rd_2, tx.dec_md_result, exp_result))
            fail_cnt++;
        end else begin
            `uvm_info("SBD_PASS",
                $sformatf("[TC PASS] alu_ctrl=%0d result=0x%08X (exp=0x%08X) busy_cycles=%0d (exp=%0d)",
                    tx.alu_ctrl, tx.dec_md_result, exp_result,
                    tx.busy_cycle_count, exp_cycles), UVM_HIGH)
            pass_cnt++;
        end

        // ---- Latency Check ----
        if (tx.busy_cycle_count !== exp_cycles) begin
            `uvm_error("SBD_LATENCY",
                $sformatf("[LATENCY FAIL] alu_ctrl=%0d rd_1=0x%08X rd_2=0x%08X | busy_cycles=%0d exp=%0d",
                    tx.alu_ctrl, tx.rd_1, tx.rd_2, tx.busy_cycle_count, exp_cycles))
        end
    endfunction

    // --------------------------------------------------------
    // compute_expected — behavioral golden model
    // Implements RISC-V RV32M specification exactly
    // --------------------------------------------------------
    function void compute_expected(
        input  logic [5:0]  alu_ctrl,
        input  logic [31:0] rd_1,
        input  logic [31:0] rd_2,
        output logic [31:0] exp_result,
        output int unsigned exp_cycles,
        output logic        signed_overflow,
        output logic        div_by_zero
    );
        logic signed [31:0] s_rd1, s_rd2;
        logic        [31:0] u_rd1, u_rd2;
        logic signed [63:0] s_product;
        logic        [63:0] u_product;

        s_rd1 = $signed(rd_1);
        s_rd2 = $signed(rd_2);
        u_rd1 = rd_1;
        u_rd2 = rd_2;

        div_by_zero     = (rd_2 == 32'd0) &&
                          (alu_ctrl inside {`ALU_DIV,`ALU_DIVU,`ALU_REM,`ALU_REMU});
        signed_overflow = (alu_ctrl inside {`ALU_DIV, `ALU_REM}) &&
                          (rd_1 == 32'h80000000) && (rd_2 == 32'hFFFFFFFF);

        // Default: normal 32-cycle latency
        exp_cycles  = 32;
        exp_result  = 32'd0;

        case (alu_ctrl)

            // ---- MULTIPLY ----
            `ALU_MUL: begin
                s_product  = $signed(s_rd1) * $signed(s_rd2);
                exp_result = s_product[31:0];
                exp_cycles = 32;
            end

            `ALU_MULH: begin
                s_product  = $signed(s_rd1) * $signed(s_rd2);
                exp_result = s_product[63:32];
                exp_cycles = 32;
            end

            `ALU_MULSU: begin
                // Signed(rs1) x Unsigned(rs2) — upper 32 bits
                logic signed [63:0] mixed;
                mixed      = $signed(s_rd1) * $signed({1'b0, u_rd2});
                exp_result = mixed[63:32];
                exp_cycles = 32;
            end

            `ALU_MULU: begin
                // Unsigned x Unsigned — upper 32 bits (MULHU in RV32M spec)
                u_product  = u_rd1 * u_rd2;
                exp_result = u_product[63:32];
                exp_cycles = 32;
            end

            // ---- DIVISION ----
            `ALU_DIV: begin
                if (div_by_zero) begin
                    exp_result = 32'hFFFFFFFF;
                    exp_cycles = 0;
                end else if (signed_overflow) begin
                    exp_result = 32'h80000000;
                    exp_cycles = 0;
                end else begin
                    exp_result = $signed(s_rd1) / $signed(s_rd2);
                    exp_cycles = 32;
                end
            end

            `ALU_DIVU: begin
                if (div_by_zero) begin
                    exp_result = 32'hFFFFFFFF;
                    exp_cycles = 0;
                end else begin
                    exp_result = u_rd1 / u_rd2;
                    exp_cycles = 32;
                end
            end

            `ALU_REM: begin
                if (div_by_zero) begin
                    exp_result = rd_1;    // Dividend returned
                    exp_cycles = 0;
                end else if (signed_overflow) begin
                    exp_result = 32'd0;
                    exp_cycles = 0;
                end else begin
                    exp_result = $signed(s_rd1) % $signed(s_rd2);
                    exp_cycles = 32;
                end
            end

            `ALU_REMU: begin
                if (div_by_zero) begin
                    exp_result = rd_1;
                    exp_cycles = 0;
                end else begin
                    exp_result = u_rd1 % u_rd2;
                    exp_cycles = 32;
                end
            end

            default: begin
                exp_result = 32'd0;
                exp_cycles = 0;
            end

        endcase
    endfunction

    // --------------------------------------------------------
    // report_phase — print pass/fail summary
    // --------------------------------------------------------
    function void report_phase(uvm_phase phase);
        `uvm_info("SBD_REPORT",
            $sformatf("===== Scoreboard Summary: TOTAL=%0d PASS=%0d FAIL=%0d =====",
                total_cnt, pass_cnt, fail_cnt), UVM_NONE)
        if (fail_cnt > 0)
            `uvm_error("SBD_REPORT", "REGRESSION FAILED — see errors above")
        else
            `uvm_info("SBD_REPORT", "ALL CHECKS PASSED", UVM_NONE)
    endfunction

endclass : muldiv_scoreboard

`endif // MULDIV_SCOREBOARD_SV
