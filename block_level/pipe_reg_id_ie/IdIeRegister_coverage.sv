`ifndef IDIEREGSITER_COVERAGE_SV
`define IDIEREGSITER_COVERAGE_SV

// ============================================================
// FILE    : IdIeRegister_coverage.sv
// DUT     : IdIeRegister
// PURPOSE : Functional coverage — 10 covergroups per plan
//           Section 7.2 (CG-01 .. CG-10).
//           Extends uvm_subscriber so analysis_export is
//           created automatically; overrides write().
// ============================================================

class IdIeRegister_coverage extends uvm_subscriber #(IdIeRegister_seq_item);

    `uvm_component_utils(IdIeRegister_coverage)

    // Current transaction handle — used inside covergroups
    IdIeRegister_seq_item tx;

    // Flush run-length state for CG-08
    int unsigned flush_run;
    bit          prev_flush;

    // Previous mode for CG-09 reset sequence tracking
    idiereq_mode_e prev_mode;

    // Sample counter
    int unsigned sample_count;

    // ──────────────────────────────────────────────────────
    // CG-01 : rst_n × id_ie_flush — all 4 combinations
    // ──────────────────────────────────────────────────────
    covergroup cg_control_inputs;
        cp_rst: coverpoint tx.rst_n_val {
            bins rst_assert   = {1'b0};
            bins rst_deassert = {1'b1};
        }
        cp_flush: coverpoint tx.id_ie_flush {
            bins flush_active   = {1'b1};
            bins flush_inactive = {1'b0};
        }
        cx_rst_flush: cross cp_rst, cp_flush;
    endgroup

    // ──────────────────────────────────────────────────────
    // CG-02 : Operational modes × zero vs non-zero input data
    // ──────────────────────────────────────────────────────
    covergroup cg_op_modes;
        cp_mode: coverpoint tx.op_mode {
            bins reset_mode   = {MODE_RESET};
            bins flush_mode   = {MODE_FLUSH};
            bins normal_mode  = {MODE_NORMAL};
        }
        cp_data: coverpoint (tx.rd_1_id != 0 || tx.rd_2_id != 0) {
            bins has_nonzero = {1'b1};
            bins all_zero    = {1'b0};
        }
        cx_mode_data: cross cp_mode, cp_data;
    endgroup

    // ──────────────────────────────────────────────────────
    // CG-03 : rd_id — x0, lo (1..15), hi (16..31), all 32
    // ──────────────────────────────────────────────────────
    covergroup cg_rd_id;
        cp_rd: coverpoint tx.rd_id {
            bins x0      = {5'd0};
            bins lo      = {[5'd1  : 5'd15]};
            bins hi      = {[5'd16 : 5'd31]};
            bins all_val[] = {[5'd0 : 5'd31]};
        }
        cp_mode: coverpoint tx.op_mode {
            bins reset  = {MODE_RESET};
            bins flush  = {MODE_FLUSH};
            bins normal = {MODE_NORMAL};
        }
        cx_rd_mode: cross cp_rd, cp_mode;
    endgroup

    // ──────────────────────────────────────────────────────
    // CG-04 : alu_ctrl — all 64 six-bit values
    // ──────────────────────────────────────────────────────
    covergroup cg_alu_ctrl;
        cp_alu: coverpoint tx.alu_ctrl_id {
            bins arith[]   = {[6'h00 : 6'h0F]};
            bins logical[] = {[6'h10 : 6'h1F]};
            bins shift[]   = {[6'h20 : 6'h2F]};
            bins mext[]    = {[6'h30 : 6'h3F]};
        }
        cp_flush: coverpoint tx.id_ie_flush {
            bins on  = {1'b1};
            bins off = {1'b0};
        }
        cx_alu_flush: cross cp_alu, cp_flush;
    endgroup

    // ──────────────────────────────────────────────────────
    // CG-05 : Data words rd_1 / rd_2 — pattern bins
    // ──────────────────────────────────────────────────────
    covergroup cg_data_words;
        cp_rd1: coverpoint tx.rd_1_id {
            bins all_zero = {32'h0000_0000};
            bins all_ones = {32'hFFFF_FFFF};
            bins msb_set  = {[32'h8000_0000 : 32'hFFFF_FFFF]};
            bins lsb_set  = {32'h0000_0001};
            bins typical  = default;
        }
        cp_rd2: coverpoint tx.rd_2_id {
            bins all_zero = {32'h0000_0000};
            bins all_ones = {32'hFFFF_FFFF};
            bins msb_set  = {[32'h8000_0000 : 32'hFFFF_FFFF]};
            bins lsb_set  = {32'h0000_0001};
            bins typical  = default;
        }
        cx_rd1_rd2: cross cp_rd1, cp_rd2;
    endgroup

    // ──────────────────────────────────────────────────────
    // CG-06 : PC fields — zero, max, typical, LSB-set
    // ──────────────────────────────────────────────────────
    covergroup cg_pc_fields;
        cp_pc_out: coverpoint tx.pc_out_id {
            bins zero     = {32'h0000_0000};
            bins max_pc   = {32'hFFFF_FFFC};
            bins typical  = {[32'h0040_0000 : 32'h0080_0000]};
            bins other    = default;
        }
        cp_pc_next: coverpoint tx.pc_next_id {
            bins zero     = {32'h0000_0000};
            bins max_pc   = {32'hFFFF_FFFF};
            bins typical  = {[32'h0040_0004 : 32'h0080_0004]};
            bins other    = default;
        }
        cx_pc: cross cp_pc_out, cp_pc_next;
    endgroup

    // ──────────────────────────────────────────────────────
    // CG-07 : 4-bit control bus — all 16 combinations
    // ──────────────────────────────────────────────────────
    covergroup cg_control_bits;
        cp_mw: coverpoint tx.mem_wr_id { bins hi={1}; bins lo={0}; }
        cp_mr: coverpoint tx.mem_r_id  { bins hi={1}; bins lo={0}; }
        cp_as: coverpoint tx.alu_src_id{ bins hi={1}; bins lo={0}; }
        cp_rw: coverpoint tx.reg_wr_id { bins hi={1}; bins lo={0}; }
        cx_all4: cross cp_mw, cp_mr, cp_as, cp_rw;
    endgroup

    // ──────────────────────────────────────────────────────
    // CG-08 : Flush sequence patterns
    // ──────────────────────────────────────────────────────
    covergroup cg_flush_sequence;
        cp_dur: coverpoint flush_run {
            bins single    = {1};
            bins burst     = {[2:5]};
            bins sustained = {[6:$]};
        }
        cp_post: coverpoint tx.op_mode {
            bins post_flush_capture = {MODE_NORMAL};
            bins other              = default;
        }
        cx_dur_post: cross cp_dur, cp_post;
    endgroup

    // ──────────────────────────────────────────────────────
    // CG-09 : Reset sequence patterns
    // ──────────────────────────────────────────────────────
    covergroup cg_reset_sequence;
        cp_prev: coverpoint prev_mode {
            bins was_reset  = {MODE_RESET};
            bins was_flush  = {MODE_FLUSH};
            bins was_normal = {MODE_NORMAL};
        }
        cp_curr: coverpoint tx.op_mode {
            bins to_normal  = {MODE_NORMAL};
            bins to_flush   = {MODE_FLUSH};
            bins to_reset   = {MODE_RESET};
        }
        cx_transition: cross cp_prev, cp_curr;
    endgroup

    // ──────────────────────────────────────────────────────
    // CG-10 : imm_ex — zero, max-pos, min-neg, typical ranges
    // ──────────────────────────────────────────────────────
    covergroup cg_imm_ex;
        cp_imm: coverpoint tx.imm_ex_id {
            bins zero         = {32'h0000_0000};
            bins positive_max = {32'h7FFF_FFFF};
            bins negative_min = {32'h8000_0000};
            bins typical_pos  = {[32'h0000_0001 : 32'h7FFF_FFFE]};
            bins typical_neg  = {[32'h8000_0001 : 32'hFFFF_FFFF]};
        }
        cp_mode: coverpoint tx.op_mode {
            bins reset  = {MODE_RESET};
            bins flush  = {MODE_FLUSH};
            bins normal = {MODE_NORMAL};
        }
        cx_imm_mode: cross cp_imm, cp_mode;
    endgroup

    // ─────────────────────────────────────────────────────────
    // CONSTRUCTOR — instantiate all 10 covergroups
    // ─────────────────────────────────────────────────────────
    function new(string name = "IdIeRegister_coverage",
                 uvm_component parent = null);
        super.new(name, parent);
        cg_control_inputs = new();
        cg_op_modes       = new();
        cg_rd_id          = new();
        cg_alu_ctrl       = new();
        cg_data_words     = new();
        cg_pc_fields      = new();
        cg_control_bits   = new();
        cg_flush_sequence = new();
        cg_reset_sequence = new();
        cg_imm_ex         = new();
        flush_run    = 0;
        prev_flush   = 0;
        prev_mode    = MODE_RESET;
        sample_count = 0;
    endfunction

    // ─────────────────────────────────────────────────────────
    // WRITE — called by monitor's ap_port.write()
    // ─────────────────────────────────────────────────────────
    function void write(IdIeRegister_seq_item t);
    $cast(tx, t);

    // ── 1. Update run-length FIRST ──────────────────────────
    if (tx.id_ie_flush && !prev_flush)       flush_run = 1;
    else if (tx.id_ie_flush &&  prev_flush)  flush_run++;
    // Do NOT reset here — preserve count for sampling below

    // ── 2. Sample flush covergroup at end-of-flush transition
    //       flush_run still holds the completed run's length   
    if (prev_flush && !tx.id_ie_flush)
        cg_flush_sequence.sample();

    // ── 3. NOW reset — after sample has consumed the count ──
    if (!tx.id_ie_flush)
        flush_run = 0;

    prev_flush = tx.id_ie_flush;

    // ── 4. All other covergroups (unchanged) ────────────────
    cg_control_inputs.sample();
    cg_op_modes.sample();
    cg_rd_id.sample();
    cg_alu_ctrl.sample();
    cg_data_words.sample();
    cg_pc_fields.sample();
    cg_control_bits.sample();
    cg_reset_sequence.sample();
    cg_imm_ex.sample();

    prev_mode = tx.op_mode;
    sample_count++;
endfunction

    // ─────────────────────────────────────────────────────────
    // REPORT PHASE
    // ─────────────────────────────────────────────────────────
    function void report_phase(uvm_phase phase);
        `uvm_info("IDIE_COV_RPT", $sformatf(
            "\n╔══════════════════════════════════════════╗\
             \n║  COVERAGE  :  IdIeRegister               ║\
             \n║  Samples   : %-27d  ║\
             \n║  CG-01 Control inputs : %6.2f%%          ║\
             \n║  CG-02 Op modes       : %6.2f%%          ║\
             \n║  CG-03 rd_id          : %6.2f%%          ║\
             \n║  CG-04 alu_ctrl       : %6.2f%%          ║\
             \n║  CG-05 Data words     : %6.2f%%          ║\
             \n║  CG-06 PC fields      : %6.2f%%          ║\
             \n║  CG-07 Control bits   : %6.2f%%          ║\
             \n║  CG-08 Flush sequence : %6.2f%%          ║\
             \n║  CG-09 Reset sequence : %6.2f%%          ║\
             \n║  CG-10 imm_ex         : %6.2f%%          ║\
             \n║  Overall              : %6.2f%%          ║\
             \n╚══════════════════════════════════════════╝",
            sample_count,
            cg_control_inputs.get_inst_coverage(),
            cg_op_modes.get_inst_coverage(),
            cg_rd_id.get_inst_coverage(),
            cg_alu_ctrl.get_inst_coverage(),
            cg_data_words.get_inst_coverage(),
            cg_pc_fields.get_inst_coverage(),
            cg_control_bits.get_inst_coverage(),
            cg_flush_sequence.get_inst_coverage(),
            cg_reset_sequence.get_inst_coverage(),
            cg_imm_ex.get_inst_coverage(),
            $get_coverage()
        ), UVM_LOW)
    endfunction

endclass : IdIeRegister_coverage

`endif // IDIEREGSITER_COVERAGE_SV
