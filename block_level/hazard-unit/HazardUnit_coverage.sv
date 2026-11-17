`ifndef HAZARD_COVERAGE_SV
`define HAZARD_COVERAGE_SV

// ============================================================
// FILE    : HazardUnit_coverage.sv
// BLOCK   : Hazard Unit
// PURPOSE : Functional coverage for the HazardUnit.
//   CG01 pc_src x trap_flush       CG07 stall_i x stall_d
//   CG02 trap_flush                CG08 buffer_empty x stall_d
//   CG03 md_busy x load_use / md_req  CG09 priority chain (8 levels)
//   CG04 mem_r x reg_wr x rd_ie==0 CG10 fw_1 x fw_2 x flush
//   CG05 use_rs x rs_match         CG11 load_use x stall_d
//   CG06 rd_ie range x mem_r       CG12 CSR address / GPR hazard (NEW)
// ============================================================

`include "uvm_macros.svh"
import uvm_pkg::*;

class hazard_coverage extends uvm_subscriber #(hazard_seq_item);

    `uvm_component_utils(hazard_coverage)

    hazard_seq_item tx;
    int unsigned    sample_count;
    bit [3:0]       prio_lvl;      // computed before sampling

    // CG01
    covergroup cg_pc_src_trap;
        cp_pc_src: coverpoint tx.pc_src {
            bins pc_next_in = {`PC_NEXT_IN};
            bins pc_target  = {`PC_TARGET};
            bins pc_jalr    = {`JALR_PC};
            bins pc_mret    = {`MRET_PC};
            bins pc_trap    = {`TRAP_PC};
            bins pc_other   = default;
        }
        cp_trap_flush: coverpoint tx.trap_flush {
            bins not_flush = {1'b0};
            bins flush     = {1'b1};
        }
        cx_pc_trap: cross cp_pc_src, cp_trap_flush;
    endgroup

    // CG02
    covergroup cg_trap_flush;
        cp_tf: coverpoint tx.trap_flush {
            bins no_trap = {1'b0};
            bins trap    = {1'b1};
        }
    endgroup

    // CG03
    covergroup cg_mdbusy_loaduse;
        cp_mdbusy: coverpoint tx.md_busy {
            bins idle = {1'b0};
            bins busy = {1'b1};
        }
        cp_loaduse: coverpoint (tx.mem_r && tx.reg_wr && (tx.rd_ie != 5'b00000) &&
                                ((tx.use_rs1 && (tx.inst_19_15 == tx.rd_ie)) ||
                                 (tx.use_rs2 && (tx.inst_24_20 == tx.rd_ie)))) {
            bins no_hazard = {1'b0};
            bins hazard    = {1'b1};
        }
        cx_mdbusy_loaduse: cross cp_mdbusy, cp_loaduse;
        cp_mdreq: coverpoint tx.md_req {
            bins idle = {1'b0};
            bins req  = {1'b1};
        }
        cx_mdreq_mdbusy: cross cp_mdreq, cp_mdbusy;
    endgroup

    // CG04
    covergroup cg_mem_regwr_x0;
        cp_mem_r:  coverpoint tx.mem_r  { bins no_load = {1'b0}; bins load = {1'b1}; }
        cp_reg_wr: coverpoint tx.reg_wr { bins no_wr   = {1'b0}; bins wr   = {1'b1}; }
        cp_rd_ie_zero: coverpoint (tx.rd_ie == 5'b00000) { bins not_x0 = {1'b0}; bins is_x0 = {1'b1}; }
        cx_mem_regwr_x0: cross cp_mem_r, cp_reg_wr, cp_rd_ie_zero;
    endgroup

    // CG05
    covergroup cg_use_rs_match;
        cp_use_rs1: coverpoint tx.use_rs1 { bins no_rs1 = {1'b0}; bins use = {1'b1}; }
        cp_use_rs2: coverpoint tx.use_rs2 { bins no_rs2 = {1'b0}; bins use = {1'b1}; }
        cp_rs1_match: coverpoint (tx.inst_19_15 == tx.rd_ie) { bins no_match = {1'b0}; bins match = {1'b1}; }
        cp_rs2_match: coverpoint (tx.inst_24_20 == tx.rd_ie) { bins no_match = {1'b0}; bins match = {1'b1}; }
        cx_use_match: cross cp_use_rs1, cp_use_rs2, cp_rs1_match, cp_rs2_match;
    endgroup

    // CG06
    covergroup cg_rd_ie_range;
        cp_rd_ie: coverpoint tx.rd_ie {
            bins x0   = {5'b00000};
            bins low  = {[5'b00001 : 5'b01111]};
            bins high = {[5'b10000 : 5'b11111]};
        }
        cp_mem_r: coverpoint tx.mem_r { bins no_load = {1'b0}; bins load = {1'b1}; }
        cx_rd_ie_memr: cross cp_rd_ie, cp_mem_r;
    endgroup

    // CG07
    covergroup cg_stalls;
        cp_stall_i: coverpoint tx.stall_i { bins no_stall = {1'b0}; bins stall = {1'b1}; }
        cp_stall_d: coverpoint tx.stall_d { bins no_stall = {1'b0}; bins stall = {1'b1}; }
        cx_stall_id: cross cp_stall_i, cp_stall_d;
    endgroup

    // CG08
    covergroup cg_buffer_stalld;
        cp_buf_empty: coverpoint tx.buffer_empty { bins not_empty = {1'b0}; bins empty = {1'b1}; }
        cp_stall_d:   coverpoint tx.stall_d      { bins no_stall  = {1'b0}; bins stall = {1'b1}; }
        cx_buf_stalld: cross cp_buf_empty, cp_stall_d;
    endgroup

    // CG09: priority level that fired (prio_lvl computed in write())
    covergroup cg_priority_chain;
        cp_prio: coverpoint prio_lvl {
            bins level_0_idle     = {4'd0};
            bins level_1_flush    = {4'd1};
            bins level_2_md       = {4'd2};
            bins level_3_loaduse  = {4'd3};
            bins level_4_csr_addr = {4'd4};
            bins level_5_csr_raw  = {4'd5};
            bins level_6_stalld   = {4'd6};
            bins level_7_stalli   = {4'd7};
            bins level_8_buffer   = {4'd8};
        }
    endgroup

    // CG10: forwarding is independent of flush in the RTL, so no bins are ignored
    covergroup cg_forwarding;
        cp_fw1: coverpoint tx.dut_fw_1 { bins no_fwd = {1'b0}; bins fwd = {1'b1}; }
        cp_fw2: coverpoint tx.dut_fw_2 { bins no_fwd = {1'b0}; bins fwd = {1'b1}; }
        cp_flush: coverpoint (tx.trap_flush || tx.branch_taken ||
                              (tx.pc_src == `PC_TARGET) || (tx.pc_src == `JALR_PC) ||
                              (tx.pc_src == `MRET_PC)) {
            bins no_flush = {1'b0};
            bins flush    = {1'b1};
        }
        cx_fw_flush: cross cp_fw1, cp_fw2, cp_flush;
    endgroup

    // CG11
    covergroup cg_loaduse_stalld;
        cp_loaduse: coverpoint (tx.mem_r && tx.reg_wr && (tx.rd_ie != 5'b00000) &&
                                ((tx.use_rs1 && (tx.inst_19_15 == tx.rd_ie)) ||
                                 (tx.use_rs2 && (tx.inst_24_20 == tx.rd_ie)))) {
            bins no_hazard = {1'b0};
            bins hazard    = {1'b1};
        }
        cp_stall_d: coverpoint tx.stall_d { bins no_stall = {1'b0}; bins stall = {1'b1}; }
        cx_loaduse_stalld: cross cp_loaduse, cp_stall_d;
    endgroup

    // CG12 (NEW): CSR address hazard and GPR-based CSR hazard
    covergroup cg_csr_addr;
        cp_en:    coverpoint tx.csr_enable    { bins off = {1'b0}; bins on = {1'b1}; }
        cp_en_ie: coverpoint tx.csr_enable_ie { bins off = {1'b0}; bins on = {1'b1}; }
        cp_match: coverpoint (tx.csr_addr_id == tx.csr_addr_ie) {
            bins diff = {1'b0};
            bins same = {1'b1};
        }
        cx_csr_addr: cross cp_en, cp_en_ie, cp_match;
        cp_imm: coverpoint tx.csr_imm_sel { bins reg_src = {1'b0}; bins imm_src = {1'b1}; }
        cp_gpr: coverpoint (tx.inst_19_15 == tx.rd_ie && tx.rd_ie != 5'b00000 && tx.reg_wr) {
            bins no_overlap = {1'b0};
            bins overlap    = {1'b1};
        }
        cx_csr_gpr: cross cp_en, cp_imm, cp_gpr;
    endgroup

    function new(string name = "hazard_coverage", uvm_component parent = null);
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
        cg_loaduse_stalld = new();
        cg_csr_addr       = new();
        sample_count      = 0;
    endfunction

    function void write(hazard_seq_item t);
        tx = t;
        if      (t.is_flush_condition())   prio_lvl = 4'd1;
        else if (t.md_busy || t.md_req)    prio_lvl = 4'd2;
        else if (t.is_load_use_hazard())   prio_lvl = 4'd3;
        else if (t.is_csr_addr_hazard())   prio_lvl = 4'd4;
        else if (t.is_csr_raw_hazard())    prio_lvl = 4'd5;
        else if (t.stall_d)                prio_lvl = 4'd6;
        else if (t.stall_i)                prio_lvl = 4'd7;
        else if (t.buffer_empty)           prio_lvl = 4'd8;
        else                               prio_lvl = 4'd0;
        sample_coverage();
        sample_count++;
    endfunction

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
        cg_loaduse_stalld.sample();
        cg_csr_addr.sample();
    endfunction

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
             \n║  CG03 mdbusy/md_req×lu   : %0.2f%%            ║\
             \n║  CG04 mem_r×reg_wr×x0    : %0.2f%%            ║\
             \n║  CG05 use_rs×match       : %0.2f%%            ║\
             \n║  CG06 rd_ie range×mem_r  : %0.2f%%            ║\
             \n║  CG07 stall_i×stall_d    : %0.2f%%            ║\
             \n║  CG08 buffer×stall_d     : %0.2f%%            ║\
             \n║  CG09 priority chain     : %0.2f%%            ║\
             \n║  CG10 fw1×fw2×flush      : %0.2f%%            ║\
             \n║  CG11 load_use×stall_d   : %0.2f%%            ║\
             \n║  CG12 csr addr/gpr       : %0.2f%%            ║\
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
            cg_forwarding.get_coverage(),
            cg_loaduse_stalld.get_coverage(),
            cg_csr_addr.get_coverage()
        ), UVM_LOW)
    endfunction

endclass : hazard_coverage

`endif // HAZARD_COVERAGE_SV
