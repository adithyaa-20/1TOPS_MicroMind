
`ifndef IFIDREGISTER_COVERAGE_SV
`define IFIDREGISTER_COVERAGE_SV

// ============================================================
// FILE    : IfIdRegister_coverage.sv
// DUT     : IfIdRegister
// PURPOSE : Functional coverage — 10 covergroups mapped to
//           IfIdRegister signals and behaviours.
//
// CG-01 : Control inputs — rst_n × flush × stall (all combos)
// CG-02 : Operational modes (RESET/FLUSH/STALL/NORMAL)
// CG-03 : instr_out_in[6:0] — opcode class coverage
// CG-04 : instr_19_15 — rs1 field (all 32 register addresses)
// CG-05 : instr_24_20 — rs2 field (all 32 register addresses)
// CG-06 : PC fields — zero, max, typical, boundary
// CG-07 : buffer_empty_in — both values in each mode
// CG-08 : Flush sequence patterns (single/burst/sustained)
// CG-09 : Reset sequence transitions
// CG-10 : Stall duration and post-stall capture
// ============================================================

class IfIdRegister_coverage extends uvm_subscriber #(IfIdRegister_seq_item);

    `uvm_component_utils(IfIdRegister_coverage)

    IfIdRegister_seq_item tx;

    // State variables for CG-08 / CG-09 / CG-10
    int unsigned flush_run;
    int unsigned stall_run;
    bit          prev_flush;
    bit          prev_stall;
    ifid_mode_e  prev_mode;
    int unsigned sample_count;

    // ─────────────────────────────────────────────────────────
    // CG-01 : rst_n × flush × stall — all 8 combinations
    // ─────────────────────────────────────────────────────────
    covergroup cg_control_inputs;
        cp_rst: coverpoint tx.rst_n_val {
            bins rst_lo = {1'b0};
            bins rst_hi = {1'b1};
        }
        cp_flush: coverpoint tx.if_id_flush_mux {
            bins flush_on  = {1'b1};
            bins flush_off = {1'b0};
        }
        cp_stall: coverpoint tx.if_id_stall {
            bins stall_on  = {1'b1};
            bins stall_off = {1'b0};
        }
        cx_all: cross cp_rst, cp_flush, cp_stall;
    endgroup

    // ─────────────────────────────────────────────────────────
    // CG-02 : Operational modes × buffer_empty_in
    // ─────────────────────────────────────────────────────────
    covergroup cg_op_modes;
        cp_mode: coverpoint tx.op_mode {
            bins reset_mode  = {IFID_RESET};
            bins flush_mode  = {IFID_FLUSH};
            bins stall_mode  = {IFID_STALL};
            bins normal_mode = {IFID_NORMAL};
        }
        cp_buf: coverpoint tx.buffer_empty_in {
            bins buf_has_data  = {1'b0};
            bins buf_empty     = {1'b1};
        }
        cx_mode_buf: cross cp_mode, cp_buf;
    endgroup

    // ─────────────────────────────────────────────────────────
    // CG-03 : Instruction opcode class coverage
    // ─────────────────────────────────────────────────────────
    covergroup cg_opcode;
        cp_opc: coverpoint tx.instr_out_in[6:0] {
            bins r_type   = {7'b011_0011};
            bins i_arith  = {7'b001_0011};
            bins load     = {7'b000_0011};
            bins store    = {7'b010_0011};
            bins branch   = {7'b110_0011};
            bins jal      = {7'b110_1111};
            bins jalr     = {7'b110_0111};
            bins lui      = {7'b011_0111};
            bins auipc    = {7'b001_0111};
            bins system   = {7'b111_0011};
            bins other    = default;
        }
        cp_mode: coverpoint tx.op_mode {
            bins normal = {IFID_NORMAL};
            bins flush  = {IFID_FLUSH};
        }
        cx_opc_mode: cross cp_opc, cp_mode;
    endgroup

    // ─────────────────────────────────────────────────────────
    // CG-04 : instr_19_15 — rs1 field extraction
    //         All 32 register addresses must be covered
    // ─────────────────────────────────────────────────────────
    covergroup cg_rs1_field;
        cp_rs1: coverpoint tx.instr_19_15 {
            bins x0        = {5'd0};
            bins lo        = {[5'd1  : 5'd15]};
            bins hi        = {[5'd16 : 5'd31]};
            bins all_val[] = {[5'd0  : 5'd31]};
        }
    endgroup

    // ─────────────────────────────────────────────────────────
    // CG-05 : instr_24_20 — rs2 field extraction
    //         All 32 register addresses must be covered
    // ─────────────────────────────────────────────────────────
    covergroup cg_rs2_field;
        cp_rs2: coverpoint tx.instr_24_20 {
            bins x0        = {5'd0};
            bins lo        = {[5'd1  : 5'd15]};
            bins hi        = {[5'd16 : 5'd31]};
            bins all_val[] = {[5'd0  : 5'd31]};
        }
    endgroup

    // ─────────────────────────────────────────────────────────
    // CG-06 : PC fields — representative address ranges
    // ─────────────────────────────────────────────────────────
    covergroup cg_pc_fields;
        cp_pc_out: coverpoint tx.pc_out_in {
            bins zero    = {32'h0000_0000};
            bins max_pc  = {32'hFFFF_FFFC};
            bins typical = {[32'h0040_0000 : 32'h0080_0000]};
            bins other   = default;
        }
        cp_pc_next: coverpoint tx.pc_next_in {
            bins zero    = {32'h0000_0000};
            bins max_pc  = {32'hFFFF_FFFF};
            bins typical = {[32'h0040_0004 : 32'h0080_0004]};
            bins other   = default;
        }
        cx_pc: cross cp_pc_out, cp_pc_next;
    endgroup

    // ─────────────────────────────────────────────────────────
    // CG-07 : buffer_empty_in in each mode
    // ─────────────────────────────────────────────────────────
    covergroup cg_buffer_empty;
        cp_be: coverpoint tx.buffer_empty_in {
            bins has_data = {1'b0};
            bins empty    = {1'b1};
        }
        cp_mode: coverpoint tx.op_mode {
            bins reset  = {IFID_RESET};
            bins flush  = {IFID_FLUSH};
            bins stall  = {IFID_STALL};
            bins normal = {IFID_NORMAL};
        }
        cx_be_mode: cross cp_be, cp_mode;
    endgroup

    // ─────────────────────────────────────────────────────────
    // CG-08 : Flush sequence patterns
    // ─────────────────────────────────────────────────────────
    covergroup cg_flush_sequence;
        cp_dur: coverpoint flush_run {
            bins single    = {1};
            bins burst     = {[2:5]};
            bins sustained = {[6:$]};
        }
        cp_post: coverpoint tx.op_mode {
            bins post_flush_normal = {IFID_NORMAL};
            bins other             = default;
        }
        cx_flush: cross cp_dur, cp_post;
    endgroup

    // ─────────────────────────────────────────────────────────
    // CG-09 : Reset sequence transitions
    // ─────────────────────────────────────────────────────────
    covergroup cg_reset_sequence;
        cp_prev: coverpoint prev_mode {
            bins was_reset  = {IFID_RESET};
            bins was_flush  = {IFID_FLUSH};
            bins was_stall  = {IFID_STALL};
            bins was_normal = {IFID_NORMAL};
        }
        cp_curr: coverpoint tx.op_mode {
            bins to_reset  = {IFID_RESET};
            bins to_flush  = {IFID_FLUSH};
            bins to_stall  = {IFID_STALL};
            bins to_normal = {IFID_NORMAL};
        }
        cx_transition: cross cp_prev, cp_curr;
    endgroup

    // ─────────────────────────────────────────────────────────
    // CG-10 : Stall duration and post-stall capture
    // ─────────────────────────────────────────────────────────
    covergroup cg_stall_sequence;
        cp_stall_dur: coverpoint stall_run {
            bins single_stall = {1};
            bins short_stall  = {[2:4]};
            bins long_stall   = {[5:$]};
        }
        cp_post_stall: coverpoint tx.op_mode {
            bins post_stall_normal = {IFID_NORMAL};
            bins post_stall_flush  = {IFID_FLUSH};
            bins other             = default;
        }
        cx_stall: cross cp_stall_dur, cp_post_stall;
    endgroup

    // ─────────────────────────────────────────────────────────
    // CONSTRUCTOR
    // ─────────────────────────────────────────────────────────
    function new(string name = "IfIdRegister_coverage",
                 uvm_component parent = null);
        super.new(name, parent);
        cg_control_inputs = new();
        cg_op_modes       = new();
        cg_opcode         = new();
        cg_rs1_field      = new();
        cg_rs2_field      = new();
        cg_pc_fields      = new();
        cg_buffer_empty   = new();
        cg_flush_sequence = new();
        cg_reset_sequence = new();
        cg_stall_sequence = new();
        flush_run    = 0;
        stall_run    = 0;
        prev_flush   = 0;
        prev_stall   = 0;
        prev_mode    = IFID_RESET;
        sample_count = 0;
    endfunction

    // ─────────────────────────────────────────────────────────
    // WRITE — called by monitor's ap_port.write()
    // ─────────────────────────────────────────────────────────
    function void write(IfIdRegister_seq_item t);
    $cast(tx, t);

    // ── Sample flush sequence AFTER flush ends ──────────────
    // When previous cycle was flush and current is not flush,
    // sample with the run length from the completed flush burst
    if (prev_flush && !tx.if_id_flush_mux) begin
        // flush just ended — sample with completed run length
        // flush_run still holds the final count from last cycle
        cg_flush_sequence.sample();
    end

    // ── Sample stall sequence AFTER stall ends ──────────────
    if (prev_stall && !tx.if_id_stall) begin
        // stall just ended — sample with completed run length
        cg_stall_sequence.sample();
    end

    // Track flush run length for CG-08
    if (tx.if_id_flush_mux && !prev_flush)       flush_run = 1;
    else if (tx.if_id_flush_mux && prev_flush)   flush_run++;
    else                                          flush_run = 0;
    prev_flush = tx.if_id_flush_mux;

    // Track stall run length for CG-10
    if (tx.if_id_stall && !prev_stall)           stall_run = 1;
    else if (tx.if_id_stall && prev_stall)        stall_run++;
    else                                          stall_run = 0;
    prev_stall = tx.if_id_stall;

    // Sample all other covergroups
    cg_control_inputs.sample();
    cg_op_modes.sample();
    if (tx.op_mode == IFID_NORMAL || tx.op_mode == IFID_FLUSH)
        cg_opcode.sample();
    if (tx.op_mode == IFID_NORMAL || tx.op_mode == IFID_STALL) begin
        cg_rs1_field.sample();
        cg_rs2_field.sample();
    end
    cg_pc_fields.sample();
    cg_buffer_empty.sample();
    cg_reset_sequence.sample();

    prev_mode = tx.op_mode;
    sample_count++;
    endfunction

    // ─────────────────────────────────────────────────────────
    // REPORT PHASE
    // ─────────────────────────────────────────────────────────
    function void report_phase(uvm_phase phase);
        `uvm_info("IFID_COV_RPT", $sformatf(
            "\n╔══════════════════════════════════════════╗\
             \n║  COVERAGE  :  IfIdRegister               ║\
             \n║  Samples   : %-27d  ║\
             \n║  CG-01 Control inputs  : %6.2f%%         ║\
             \n║  CG-02 Op modes        : %6.2f%%         ║\
             \n║  CG-03 Opcode class    : %6.2f%%         ║\
             \n║  CG-04 rs1 field       : %6.2f%%         ║\
             \n║  CG-05 rs2 field       : %6.2f%%         ║\
             \n║  CG-06 PC fields       : %6.2f%%         ║\
             \n║  CG-07 buffer_empty    : %6.2f%%         ║\
             \n║  CG-08 Flush sequence  : %6.2f%%         ║\
             \n║  CG-09 Reset sequence  : %6.2f%%         ║\
             \n║  CG-10 Stall sequence  : %6.2f%%         ║\
             \n║  Overall               : %6.2f%%         ║\
             \n╚══════════════════════════════════════════╝",
            sample_count,
            cg_control_inputs.get_inst_coverage(),
            cg_op_modes.get_inst_coverage(),
            cg_opcode.get_inst_coverage(),
            cg_rs1_field.get_inst_coverage(),
            cg_rs2_field.get_inst_coverage(),
            cg_pc_fields.get_inst_coverage(),
            cg_buffer_empty.get_inst_coverage(),
            cg_flush_sequence.get_inst_coverage(),
            cg_reset_sequence.get_inst_coverage(),
            cg_stall_sequence.get_inst_coverage(),
            $get_coverage()
        ), UVM_LOW)
    endfunction

endclass : IfIdRegister_coverage

`endif // IFIDREGISTER_COVERAGE_SV
