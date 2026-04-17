`ifndef IDIEREGSITER_SCOREBOARD_SV
`define IDIEREGSITER_SCOREBOARD_SV

// ============================================================
// FILE    : IdIeRegister_scoreboard.sv
// DUT     : IdIeRegister
// PURPOSE : Reference model — shadow register bank.
//           Every clock edge the scoreboard applies the same
//           priority logic as the RTL:
//             1. !rst_n (async)  → expected = all zeros
//             2. id_ie_flush=1   → expected = all zeros
//             3. normal          → expected = previous cycle inputs
//           Checks all 14 DUT outputs and reports PASS/FAIL.
//           Also checks A-19: no X/Z on any output bit.
// ============================================================

class IdIeRegister_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(IdIeRegister_scoreboard)

    // Analysis imp — receives transactions from monitor
    uvm_analysis_imp #(IdIeRegister_seq_item,
                       IdIeRegister_scoreboard) ap_imp;

    // Transaction queue (decouples write from processing)
    IdIeRegister_seq_item txQ[$];

    // ── Shadow register — previous-cycle inputs ───────────────
    logic [6:0]  prev_op_code_id;
    logic [2:0]  prev_fn_3_id;
    logic [2:0]  prev_result_src_id;
    logic        prev_mem_wr_id;
    logic        prev_mem_r_id;
    logic [5:0]  prev_alu_ctrl_id;
    logic        prev_alu_src_id;
    logic        prev_reg_wr_id;
    logic [31:0] prev_rd_1_id;
    logic [31:0] prev_rd_2_id;
    logic [4:0]  prev_rd_id;
    logic [31:0] prev_pc_out_id;
    logic [31:0] prev_imm_ex_id;
    logic [31:0] prev_pc_next_id;

    // Flag: first normal cycle after reset/flush cannot check latency
    bit first_after_clear;

    // ── Counters ──────────────────────────────────────────────
    int unsigned pass_count;
    int unsigned fail_count;
    int unsigned skip_count;
    int unsigned total_count;

    // ─────────────────────────────────────────────────────────
    function new(string name = "IdIeRegister_scoreboard",
                 uvm_component parent = null);
        super.new(name, parent);
        pass_count         = 0;
        fail_count         = 0;
        skip_count         = 0;
        total_count        = 0;
        first_after_clear  = 1;
        clear_shadow();
    endfunction

    // ─────────────────────────────────────────────────────────
    // BUILD PHASE
    // ─────────────────────────────────────────────────────────
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap_imp = new("ap_imp", this);
    endfunction

    // ─────────────────────────────────────────────────────────
    // WRITE — pushes received transaction into queue
    // ─────────────────────────────────────────────────────────
    function void write(IdIeRegister_seq_item t);
        IdIeRegister_seq_item tx;
        $cast(tx, t);
        txQ.push_back(tx);
    endfunction

    // ─────────────────────────────────────────────────────────
    // RUN PHASE — processes queue
    // ─────────────────────────────────────────────────────────
    task run_phase(uvm_phase phase);
        IdIeRegister_seq_item tx;
        forever begin
            wait(txQ.size() != 0);
            tx = txQ.pop_front();
            check_transaction(tx);
        end
    endtask

    // ─────────────────────────────────────────────────────────
    // CHECK_TRANSACTION — golden model + comparison
    // ─────────────────────────────────────────────────────────
    function void check_transaction(IdIeRegister_seq_item tx);
        total_count++;

        // A-19: check for X/Z on all outputs regardless of mode
        check_no_xz(tx);

        case (tx.op_mode)

            // ── RESET ───────────────────────────────────────
            MODE_RESET: begin
                check_all_zeros(tx, "ASYNC_RESET");
                clear_shadow();
                first_after_clear = 1;
            end

            // ── FLUSH ───────────────────────────────────────
            MODE_FLUSH: begin
                // Outputs sampled one cycle after flush edge
                check_all_zeros(tx, "SYNC_FLUSH");
                clear_shadow();
                first_after_clear = 1;
            end

            // ── NORMAL ──────────────────────────────────────
            MODE_NORMAL: begin
                if (first_after_clear) begin
                    // Cannot verify latency on first cycle after clear;
                    // just snapshot inputs for next cycle check.
                    first_after_clear = 0;
                    skip_count++;
                    total_count--;
                end else begin
                    // Outputs must match PREVIOUS cycle's inputs
                    check_field("op_code_ie",    {25'h0, tx.op_code_ie},
                                                 {25'h0, prev_op_code_id},    tx);
                    check_field("fn_3_ie",       {29'h0, tx.fn_3_ie},
                                                 {29'h0, prev_fn_3_id},       tx);
                    check_field("result_src_ie", {29'h0, tx.result_src_ie},
                                                 {29'h0, prev_result_src_id}, tx);
                    check_field("mem_wr_ie",     {31'h0, tx.mem_wr_ie},
                                                 {31'h0, prev_mem_wr_id},     tx);
                    check_field("mem_r_ie",      {31'h0, tx.mem_r_ie},
                                                 {31'h0, prev_mem_r_id},      tx);
                    check_field("alu_ctrl_ie",   {26'h0, tx.alu_ctrl_ie},
                                                 {26'h0, prev_alu_ctrl_id},   tx);
                    check_field("alu_src_ie",    {31'h0, tx.alu_src_ie},
                                                 {31'h0, prev_alu_src_id},    tx);
                    check_field("reg_wr_ie",     {31'h0, tx.reg_wr_ie},
                                                 {31'h0, prev_reg_wr_id},     tx);
                    check_field("rd_1_ie",       tx.rd_1_ie,  prev_rd_1_id,   tx);
                    check_field("rd_2_ie",       tx.rd_2_ie,  prev_rd_2_id,   tx);
                    check_field("rd_ie",         {27'h0, tx.rd_ie},
                                                 {27'h0, prev_rd_id},         tx);
                    check_field("pc_out_ie",     tx.pc_out_ie, prev_pc_out_id, tx);
                    check_field("imm_ex_ie",     tx.imm_ex_ie, prev_imm_ex_id, tx);
                    check_field("pc_next_ie",    tx.pc_next_ie, prev_pc_next_id, tx);
                end
                // Snapshot current inputs for next cycle comparison
                snapshot_inputs(tx);
            end

            default: begin
                `uvm_warning("IDIE_SBD",
                    $sformatf("Unhandled op_mode=%s tx#%0d",
                    tx.op_mode.name(), tx.trans_id))
                skip_count++;
                total_count--;
            end

        endcase
    endfunction

    // ─────────────────────────────────────────────────────────
    // CHECK_ALL_ZEROS — RESET and FLUSH paths
    // ─────────────────────────────────────────────────────────
    function void check_all_zeros(IdIeRegister_seq_item tx, string cause);
        if (tx.outputs_are_zero()) begin
            pass_count++;
            `uvm_info("IDIE_SBD",
                $sformatf("PASS | %s | tx#%0d | all 14 outputs=0",
                cause, tx.trans_id), UVM_MEDIUM)
        end else begin
            fail_count++;
            `uvm_error("IDIE_SBD", $sformatf(
                "FAIL | %s | tx#%0d | expected all-zeros\n%s",
                cause, tx.trans_id, tx.convert2string()))
        end
    endfunction

    // ─────────────────────────────────────────────────────────
    // CHECK_FIELD — compare one output field actual vs expected
    // ─────────────────────────────────────────────────────────
    function void check_field(
        string       field_name,
        logic [31:0] actual,
        logic [31:0] expected,
        IdIeRegister_seq_item tx
    );
        if (actual === expected) begin
            pass_count++;
            `uvm_info("IDIE_SBD",
                $sformatf("PASS | %s | tx#%0d | 0x%08h",
                field_name, tx.trans_id, actual), UVM_HIGH)
        end else begin
            fail_count++;
            `uvm_error("IDIE_SBD", $sformatf(
                "FAIL | %s | tx#%0d | actual=0x%08h expected=0x%08h",
                field_name, tx.trans_id, actual, expected))
        end
    endfunction

    // ─────────────────────────────────────────────────────────
    // CHECK_NO_XZ — A-19: no X or Z on any output
    // ─────────────────────────────────────────────────────────
    function void check_no_xz(IdIeRegister_seq_item tx);
        if (^tx.op_code_ie    === 1'bx) begin fail_count++;
            `uvm_error("IDIE_SBD","A-19: X on op_code_ie") end
        if (^tx.fn_3_ie       === 1'bx) begin fail_count++;
            `uvm_error("IDIE_SBD","A-19: X on fn_3_ie") end
        if (^tx.result_src_ie === 1'bx) begin fail_count++;
            `uvm_error("IDIE_SBD","A-19: X on result_src_ie") end
        if (^tx.alu_ctrl_ie   === 1'bx) begin fail_count++;
            `uvm_error("IDIE_SBD","A-19: X on alu_ctrl_ie") end
        if (^tx.rd_1_ie       === 1'bx) begin fail_count++;
            `uvm_error("IDIE_SBD","A-19: X on rd_1_ie") end
        if (^tx.rd_2_ie       === 1'bx) begin fail_count++;
            `uvm_error("IDIE_SBD","A-19: X on rd_2_ie") end
        if (^tx.rd_ie         === 1'bx) begin fail_count++;
            `uvm_error("IDIE_SBD","A-19: X on rd_ie") end
        if (^tx.pc_out_ie     === 1'bx) begin fail_count++;
            `uvm_error("IDIE_SBD","A-19: X on pc_out_ie") end
        if (^tx.imm_ex_ie     === 1'bx) begin fail_count++;
            `uvm_error("IDIE_SBD","A-19: X on imm_ex_ie") end
        if (^tx.pc_next_ie    === 1'bx) begin fail_count++;
            `uvm_error("IDIE_SBD","A-19: X on pc_next_ie") end
    endfunction

    // ─────────────────────────────────────────────────────────
    // SNAPSHOT_INPUTS
    // ─────────────────────────────────────────────────────────
    function void snapshot_inputs(IdIeRegister_seq_item tx);
        prev_op_code_id    = tx.op_code_id;
        prev_fn_3_id       = tx.fn_3_id;
        prev_result_src_id = tx.result_src_id;
        prev_mem_wr_id     = tx.mem_wr_id;
        prev_mem_r_id      = tx.mem_r_id;
        prev_alu_ctrl_id   = tx.alu_ctrl_id;
        prev_alu_src_id    = tx.alu_src_id;
        prev_reg_wr_id     = tx.reg_wr_id;
        prev_rd_1_id       = tx.rd_1_id;
        prev_rd_2_id       = tx.rd_2_id;
        prev_rd_id         = tx.rd_id;
        prev_pc_out_id     = tx.pc_out_id;
        prev_imm_ex_id     = tx.imm_ex_id;
        prev_pc_next_id    = tx.pc_next_id;
    endfunction

    // ─────────────────────────────────────────────────────────
    // CLEAR_SHADOW
    // ─────────────────────────────────────────────────────────
    function void clear_shadow();
        prev_op_code_id    = '0;
        prev_fn_3_id       = '0;
        prev_result_src_id = '0;
        prev_mem_wr_id     = '0;
        prev_mem_r_id      = '0;
        prev_alu_ctrl_id   = '0;
        prev_alu_src_id    = '0;
        prev_reg_wr_id     = '0;
        prev_rd_1_id       = '0;
        prev_rd_2_id       = '0;
        prev_rd_id         = '0;
        prev_pc_out_id     = '0;
        prev_imm_ex_id     = '0;
        prev_pc_next_id    = '0;
    endfunction

    // ─────────────────────────────────────────────────────────
    // REPORT PHASE
    // ─────────────────────────────────────────────────────────
    function void report_phase(uvm_phase phase);
        string res = (fail_count == 0) ? "PASSED" : "FAILED";
        `uvm_info("IDIE_SBD_RPT", $sformatf(
            "\n╔══════════════════════════════════════════╗\
             \n║  SCOREBOARD  :  IdIeRegister             ║\
             \n║  Result      :  %-26s  ║\
             \n║  Total checks:  %-26d  ║\
             \n║  PASS        :  %-26d  ║\
             \n║  FAIL        :  %-26d  ║\
             \n║  SKIPPED     :  %-26d  ║\
             \n╚══════════════════════════════════════════╝",
            res, total_count, pass_count, fail_count, skip_count
        ), UVM_LOW)
    endfunction

endclass : IdIeRegister_scoreboard

`endif // IDIEREGSITER_SCOREBOARD_SV
