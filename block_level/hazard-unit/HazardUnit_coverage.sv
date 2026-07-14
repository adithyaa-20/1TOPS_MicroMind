`ifndef HAZARD_COVERAGE_SV
`define HAZARD_COVERAGE_SV

// ============================================================
// FILE    : HazardUnit_coverage.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// BLOCK   : Hazard Unit
// PURPOSE : Functional coverage for the HazardUnit.
//           Implements covergroups CG01 through CG10 as
//           defined in the verification plan Section 7.2.
//
//  CG01  pc_src distribution × trap_flush
//  CG02  trap_flush × pc_src cross
//  CG03  md_busy × load_use_condition cross
//  CG04  mem_r × reg_wr × rd_ie_zero cross
//  CG05  use_rs1 × use_rs2 × rs1_match × rs2_match cross
//  CG06  rd_ie bins × mem_r cross
//  CG07  stall_i × stall_d cross
//  CG08  buffer_empty × stall_d cross
//  CG09  Priority chain — all 6 levels exercised
//  CG10  fw_1 × fw_2 × flush_active cross
// ============================================================

`include "uvm_macros.svh"
import uvm_pkg::*;

class hazard_coverage extends uvm_subscriber #(hazard_seq_item);

    `uvm_component_utils(hazard_coverage)

    hazard_seq_item tx;

    int unsigned sample_count;

    // ─────────────────────────────────────────────────────────
    // CG01 — pc_src distribution × trap_flush
    // Goal: all 8 pc_src values hit; both trap_flush values hit
    // ─────────────────────────────────────────────────────────
    covergroup cg_pc_src_trap;
        cp_pc_src: coverpoint tx.pc_src {
            bins pc_next_in = {`PC_NEXT_IN};     // 3'b000
            bins pc_branch  = {3'b001};
            bins pc_jump    = {3'b010};
            bins pc_trap    = {3'b100};
            bins pc_other   = default;
        }
        cp_trap_flush: coverpoint tx.trap_flush {
            bins not_flush = {1'b0};
            bins flush     = {1'b1};
        }
        cx_pc_trap: cross cp_pc_src, cp_trap_flush;
    endgroup

    // ─────────────────────────────────────────────────────────
    // CG02 — trap_flush distribution (explicit; verifies both values)
    // ─────────────────────────────────────────────────────────
    covergroup cg_trap_flush;
        cp_tf: coverpoint tx.trap_flush {
            bins no_trap = {1'b0};
            bins trap    = {1'b1};
        }
    endgroup

    // ─────────────────────────────────────────────────────────
    // CG03 — md_busy × load_use_condition cross
    // ─────────────────────────────────────────────────────────
    covergroup cg_mdbusy_loaduse;
        cp_mdbusy: coverpoint tx.md_busy {
            bins idle = {1'b0};
            bins busy = {1'b1};
        }
        // Load-use condition derived: mem_r && reg_wr && rd_ie≠0 && addr match
        cp_loaduse: coverpoint (tx.mem_r && tx.reg_wr &&
                                (tx.rd_ie != 5'b00000) &&
                                ((tx.use_rs1 && (tx.inst_19_15 == tx.rd_ie)) ||
                                 (tx.use_rs2 && (tx.inst_24_20 == tx.rd_ie)))) {
            bins no_hazard = {1'b0};
            bins hazard    = {1'b1};
        }
        cx_mdbusy_loaduse: cross cp_mdbusy, cp_loaduse;
    endgroup

    // ─────────────────────────────────────────────────────────
    // CG04 — mem_r × reg_wr × rd_ie_zero cross
    // ─────────────────────────────────────────────────────────
    covergroup cg_mem_regwr_x0;
        cp_mem_r: coverpoint tx.mem_r {
            bins no_load = {1'b0};
            bins load    = {1'b1};
        }
        cp_reg_wr: coverpoint tx.reg_wr {
            bins no_wr = {1'b0};
            bins wr    = {1'b1};
        }
        cp_rd_ie_zero: coverpoint (tx.rd_ie == 5'b00000) {
            bins not_x0 = {1'b0};
            bins is_x0  = {1'b1};
        }
        cx_mem_regwr_x0: cross cp_mem_r, cp_reg_wr, cp_rd_ie_zero;
    endgroup

    // ─────────────────────────────────────────────────────────
    // CG05 — use_rs1 × use_rs2 × rs1_match × rs2_match
    // ─────────────────────────────────────────────────────────
    covergroup cg_use_rs_match;
        cp_use_rs1: coverpoint tx.use_rs1 {
            bins no_rs1 = {1'b0};
            bins use    = {1'b1};
        }
        cp_use_rs2: coverpoint tx.use_rs2 {
            bins no_rs2 = {1'b0};
            bins use    = {1'b1};
        }
        cp_rs1_match: coverpoint (tx.inst_19_15 == tx.rd_ie) {
            bins no_match = {1'b0};
            bins match    = {1'b1};
        }
        cp_rs2_match: coverpoint (tx.inst_24_20 == tx.rd_ie) {
            bins no_match = {1'b0};
            bins match    = {1'b1};
        }
        cx_use_match: cross cp_use_rs1, cp_use_rs2, cp_rs1_match, cp_rs2_match;
    endgroup

    // ─────────────────────────────────────────────────────────
    // CG06 — rd_ie address bins × mem_r
    // ─────────────────────────────────────────────────────────
    covergroup cg_rd_ie_range;
        cp_rd_ie: coverpoint tx.rd_ie {
            bins x0      = {5'b00000};
            bins low     = {[5'b00001 : 5'b01111]};
            bins high    = {[5'b10000 : 5'b11111]};
        }
        cp_mem_r: coverpoint tx.mem_r {
            bins no_load = {1'b0};
            bins load    = {1'b1};
        }
        cx_rd_ie_memr: cross cp_rd_ie, cp_mem_r;
    endgroup

    // ─────────────────────────────────────────────────────────
    // CG07 — stall_i × stall_d cross
    // ─────────────────────────────────────────────────────────
    covergroup cg_stalls;
        cp_stall_i: coverpoint tx.stall_i {
            bins no_stall = {1'b0};
            bins stall    = {1'b1};
        }
        cp_stall_d: coverpoint tx.stall_d {
            bins no_stall = {1'b0};
            bins stall    = {1'b1};
        }
        cx_stall_id: cross cp_stall_i, cp_stall_d;
    endgroup

    // ─────────────────────────────────────────────────────────
    // CG08 — buffer_empty × stall_d cross
    // ─────────────────────────────────────────────────────────
    covergroup cg_buffer_stalld;
        cp_buf_empty: coverpoint tx.buffer_empty {
            bins not_empty = {1'b0};
            bins empty     = {1'b1};
        }
        cp_stall_d: coverpoint tx.stall_d {
            bins no_stall = {1'b0};
            bins stall    = {1'b1};
        }
        cx_buf_stalld: cross cp_buf_empty, cp_stall_d;
    endgroup

    // ─────────────────────────────────────────────────────────
    // CG09 — Priority chain: all 6 priority levels exercised
    // Encodes which priority level fired this cycle
    // ─────────────────────────────────────────────────────────
    covergroup cg_priority_chain;
        cp_prio: coverpoint (
            // Encode the active priority level as an integer
            (tx.trap_flush || tx.branch_taken || (tx.pc_src == `PC_MRET)) ? 3'd1 :
            tx.md_busy                                     ? 3'd2 :
            (((tx.use_rs1 && (tx.inst_19_15 == tx.rd_ie)) ||
              (tx.use_rs2 && (tx.inst_24_20 == tx.rd_ie))) &&
             (tx.rd_ie != 5'b00000) && tx.reg_wr && tx.mem_r) ? 3'd3 :
            tx.stall_i    ? 3'd4 :
            tx.stall_d    ? 3'd5 :
            tx.buffer_empty ? 3'd6 :
            3'd0
        ) {
            bins level_0_idle    = {3'd0};   // No condition
            bins level_1_flush   = {3'd1};   // Control hazard / trap
            bins level_2_mdbusy  = {3'd2};   // MUL/DIV busy
            bins level_3_loaduse = {3'd3};   // Load-use hazard
            bins level_4_stalli  = {3'd4};   // Instruction stall
            bins level_5_stalld  = {3'd5};   // Data stall
            bins level_6_buffer  = {3'd6};   // Buffer empty
        }
    endgroup

    // ─────────────────────────────────────────────────────────
    // CG10 — fw_1 × fw_2 × flush_active cross
    // ─────────────────────────────────────────────────────────
    covergroup cg_forwarding;
        cp_fw1: coverpoint tx.dut_fw_1 {
            bins no_fwd = {1'b0};
            bins fwd    = {1'b1};
        }
        cp_fw2: coverpoint tx.dut_fw_2 {
            bins no_fwd = {1'b0};
            bins fwd    = {1'b1};
        }
        cp_flush: coverpoint (tx.trap_flush || tx.branch_taken || (tx.pc_src == `PC_MRET)) {
            bins no_flush = {1'b0};
            bins flush    = {1'b1};
        }
        cx_fw_flush: cross cp_fw1, cp_fw2, cp_flush{

    		ignore_bins impossible1 =
        		binsof(cp_fw1.fwd) &&
        		binsof(cp_fw2.no_fwd) &&
        		binsof(cp_flush.flush);

    		ignore_bins impossible2 =
        		binsof(cp_fw1.no_fwd) &&
        		binsof(cp_fw2.fwd) &&
        		binsof(cp_flush.flush);

    		ignore_bins impossible3 =
        		binsof(cp_fw1.fwd) &&
        		binsof(cp_fw2.fwd) &&
        		binsof(cp_flush.flush);
	}
    endgroup

    // ─────────────────────────────────────────────────────────
    // CONSTRUCTOR — instantiate all covergroups
    // ─────────────────────────────────────────────────────────
    function new(string name = "hazard_coverage",
                 uvm_component parent = null);
        super.new(name, parent);
        cg_pc_src_trap    = new();
        cg_trap_flush     = new();
        cg_mdbusy_loaduse = new();
        cg_mem_regwr_x0   = new();
        cg_use_rs_match   = new();
        cg_rd_ie_range    = new();
        cg_stalls         = new();
        cg_buffer_stalld  = new();
        cg_priority_chain = new();
        cg_forwarding     = new();
        sample_count      = 0;
    endfunction

    // ─────────────────────────────────────────────────────────
    // WRITE — called by UVM subscriber on every transaction
    // ─────────────────────────────────────────────────────────
    function void write(hazard_seq_item t);
        tx = t;
        sample_coverage();
        sample_count++;
    endfunction

    // ─────────────────────────────────────────────────────────
    // SAMPLE_COVERAGE — sample all covergroups each transaction
    // ─────────────────────────────────────────────────────────
    virtual function void sample_coverage();
        cg_pc_src_trap.sample();
        cg_trap_flush.sample();
        cg_mdbusy_loaduse.sample();
        cg_mem_regwr_x0.sample();
        cg_use_rs_match.sample();
        cg_rd_ie_range.sample();
        cg_stalls.sample();
        cg_buffer_stalld.sample();
        cg_priority_chain.sample();
        cg_forwarding.sample();
    endfunction

    // ─────────────────────────────────────────────────────────
    // REPORT PHASE — per-CG coverage breakdown
    // ─────────────────────────────────────────────────────────
    function void report_phase(uvm_phase phase);
        `uvm_info("COV_REPORT", $sformatf(
            "\n╔══════════════════════════════════════════════╗\
             \n║  HAZARD UNIT COVERAGE REPORT                 ║\
             \n╠══════════════════════════════════════════════╣\
             \n║  Samples taken      : %-6d                  ║\
             \n║  Overall Coverage   : %0.2f%%                 ║\
             \n╠══════════════════════════════════════════════╣\
             \n║  CG01 pc_src×trap_flush  : %0.2f%%            ║\
             \n║  CG02 trap_flush         : %0.2f%%            ║\
             \n║  CG03 mdbusy×load_use    : %0.2f%%            ║\
             \n║  CG04 mem_r×reg_wr×x0   : %0.2f%%            ║\
             \n║  CG05 use_rs×match       : %0.2f%%            ║\
             \n║  CG06 rd_ie range×mem_r  : %0.2f%%            ║\
             \n║  CG07 stall_i×stall_d    : %0.2f%%            ║\
             \n║  CG08 buffer×stall_d     : %0.2f%%            ║\
             \n║  CG09 priority chain     : %0.2f%%            ║\
             \n║  CG10 fw1×fw2×flush      : %0.2f%%            ║\
             \n╚══════════════════════════════════════════════╝",
            sample_count,
            $get_coverage(),
            cg_pc_src_trap.get_coverage(),
            cg_trap_flush.get_coverage(),
            cg_mdbusy_loaduse.get_coverage(),
            cg_mem_regwr_x0.get_coverage(),
            cg_use_rs_match.get_coverage(),
            cg_rd_ie_range.get_coverage(),
            cg_stalls.get_coverage(),
            cg_buffer_stalld.get_coverage(),
            cg_priority_chain.get_coverage(),
            cg_forwarding.get_coverage()
        ), UVM_LOW)
    endfunction

endclass : hazard_coverage

`endif // HAZARD_COVERAGE_SV
