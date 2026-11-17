`ifndef HAZARD_SEQ_ITEM_SV
`define HAZARD_SEQ_ITEM_SV

// ============================================================
// FILE    : HazardUnit_seq_item.sv
// BLOCK   : Hazard Unit
// PURPOSE : Transaction class for HazardUnit DUT.
//
// RTL PRIORITY CHAIN (current):
//   1. flush_cond (trap_flush | branch_taken | pc_src in TARGET/JALR/MRET)
//   2. md_busy | md_req
//   3. load_use  (id_ie_stall = stall_d, id_ie_flush = !stall_d)
//   4. csr_addr_hazard  (NEW: same CSR address in ID and IE)
//   5. csr_raw_hazard   (GPR based)
//   6. stall_d
//   7. stall_i
//   8. buffer_empty (catch-all else)
//   Forwarding is independent and gated only by !md_busy.
// ============================================================

`include "header.vh"
`include "uvm_macros.svh"
import uvm_pkg::*;

class hazard_seq_item extends uvm_sequence_item;

    // ---------------- DUT INPUTS (rand) ----------------
    rand logic [4:0]  inst_19_15;
    rand logic [4:0]  inst_24_20;
    rand logic [4:0]  rd_ie;
    rand logic        stall_i;
    rand logic        stall_d;
    rand logic        reg_wr;
    rand logic        mem_r;
    rand logic        buffer_empty;
    rand logic        use_rs1;
    rand logic        use_rs2;
    rand logic        md_busy;
    rand logic        md_req;
    rand logic        trap_flush;
    rand logic [2:0]  pc_src;
    rand logic        branch_taken;
    rand logic        csr_enable;
    rand logic        csr_imm_sel;
    rand logic [11:0] csr_addr_id;     // NEW
    rand logic [11:0] csr_addr_ie;     // NEW
    rand logic        csr_enable_ie;   // NEW

    // ---------------- DUT OUTPUTS (sampled) ----------------
    logic dut_pc_freeze, dut_if_id_flush, dut_if_id_stall, dut_id_ie_flush;
    logic dut_id_ie_stall, dut_flush_buffer, dut_fw_1, dut_fw_2, dut_flush_i;

    // ---------------- GOLDEN MODEL EXPECTED ----------------
    logic exp_pc_freeze, exp_if_id_flush, exp_if_id_stall, exp_id_ie_flush;
    logic exp_id_ie_stall, exp_flush_buffer, exp_fw_1, exp_fw_2, exp_flush_i;

    // ---------------- PASS FLAGS ----------------
    bit pass_pc_freeze, pass_if_id_flush, pass_if_id_stall, pass_id_ie_flush;
    bit pass_id_ie_stall, pass_flush_buffer, pass_fw_1, pass_fw_2, pass_flush_i;
    bit pass;

    string       trans_type;
    int unsigned trans_id;

    // ---------------- ASSERTION RESULT FLAGS (A01-A17) ----------------
    bit a01_flush_if_id_flush;
    bit a02_flush_id_ie_flush;
    bit a03_flush_flush_buffer;
    bit a04_flush_no_stall_freeze;
    bit a05_mdbusy_stall;
    bit a06_mdbusy_id_ie_stall;
    bit a07_loaduse_all_three;
    bit a08_stalld_id_ie_stall;
    bit a09_buffer_no_freeze;
    bit a10_x0_no_forward;
    bit a11_x0_no_hazard;
    bit a12_load_no_forward;
    bit a13_default_all_zero;
    bit a14_fw1_preconditions;
    bit a15_fw2_preconditions;
    bit a16_csr_raw_hazard;
    bit a17_csr_addr_hazard;           // NEW

    `uvm_object_utils_begin(hazard_seq_item)
        `uvm_field_int(inst_19_15,    UVM_ALL_ON)
        `uvm_field_int(inst_24_20,    UVM_ALL_ON)
        `uvm_field_int(rd_ie,         UVM_ALL_ON)
        `uvm_field_int(stall_i,       UVM_ALL_ON)
        `uvm_field_int(stall_d,       UVM_ALL_ON)
        `uvm_field_int(reg_wr,        UVM_ALL_ON)
        `uvm_field_int(mem_r,         UVM_ALL_ON)
        `uvm_field_int(buffer_empty,  UVM_ALL_ON)
        `uvm_field_int(use_rs1,       UVM_ALL_ON)
        `uvm_field_int(use_rs2,       UVM_ALL_ON)
        `uvm_field_int(md_busy,       UVM_ALL_ON)
        `uvm_field_int(md_req,        UVM_ALL_ON)
        `uvm_field_int(trap_flush,    UVM_ALL_ON)
        `uvm_field_int(pc_src,        UVM_ALL_ON)
        `uvm_field_int(branch_taken,  UVM_ALL_ON)
        `uvm_field_int(csr_enable,    UVM_ALL_ON)
        `uvm_field_int(csr_imm_sel,   UVM_ALL_ON)
        `uvm_field_int(csr_addr_id,   UVM_ALL_ON)
        `uvm_field_int(csr_addr_ie,   UVM_ALL_ON)
        `uvm_field_int(csr_enable_ie, UVM_ALL_ON)
        `uvm_field_int(dut_pc_freeze,    UVM_ALL_ON)
        `uvm_field_int(dut_if_id_flush,  UVM_ALL_ON)
        `uvm_field_int(dut_if_id_stall,  UVM_ALL_ON)
        `uvm_field_int(dut_id_ie_flush,  UVM_ALL_ON)
        `uvm_field_int(dut_id_ie_stall,  UVM_ALL_ON)
        `uvm_field_int(dut_flush_buffer, UVM_ALL_ON)
        `uvm_field_int(dut_fw_1,         UVM_ALL_ON)
        `uvm_field_int(dut_fw_2,         UVM_ALL_ON)
        `uvm_field_int(dut_flush_i,      UVM_ALL_ON)
        `uvm_field_int(exp_pc_freeze,    UVM_ALL_ON)
        `uvm_field_int(exp_if_id_flush,  UVM_ALL_ON)
        `uvm_field_int(exp_if_id_stall,  UVM_ALL_ON)
        `uvm_field_int(exp_id_ie_flush,  UVM_ALL_ON)
        `uvm_field_int(exp_id_ie_stall,  UVM_ALL_ON)
        `uvm_field_int(exp_flush_buffer, UVM_ALL_ON)
        `uvm_field_int(exp_fw_1,         UVM_ALL_ON)
        `uvm_field_int(exp_fw_2,         UVM_ALL_ON)
        `uvm_field_int(exp_flush_i,      UVM_ALL_ON)
        `uvm_field_int(a01_flush_if_id_flush,     UVM_ALL_ON)
        `uvm_field_int(a02_flush_id_ie_flush,     UVM_ALL_ON)
        `uvm_field_int(a03_flush_flush_buffer,    UVM_ALL_ON)
        `uvm_field_int(a04_flush_no_stall_freeze, UVM_ALL_ON)
        `uvm_field_int(a05_mdbusy_stall,          UVM_ALL_ON)
        `uvm_field_int(a06_mdbusy_id_ie_stall,    UVM_ALL_ON)
        `uvm_field_int(a07_loaduse_all_three,     UVM_ALL_ON)
        `uvm_field_int(a08_stalld_id_ie_stall,    UVM_ALL_ON)
        `uvm_field_int(a09_buffer_no_freeze,      UVM_ALL_ON)
        `uvm_field_int(a10_x0_no_forward,         UVM_ALL_ON)
        `uvm_field_int(a11_x0_no_hazard,          UVM_ALL_ON)
        `uvm_field_int(a12_load_no_forward,       UVM_ALL_ON)
        `uvm_field_int(a13_default_all_zero,      UVM_ALL_ON)
        `uvm_field_int(a14_fw1_preconditions,     UVM_ALL_ON)
        `uvm_field_int(a15_fw2_preconditions,     UVM_ALL_ON)
        `uvm_field_int(a16_csr_raw_hazard,        UVM_ALL_ON)
        `uvm_field_int(a17_csr_addr_hazard,       UVM_ALL_ON)
    `uvm_object_utils_end

    // ---------------- CONSTRAINTS ----------------
    constraint c_pc_src_valid {
        pc_src inside {3'b000, 3'b001, 3'b010, 3'b100};
    }

    // Keep inputs that older sequences never constrained quiet by default.
    // All soft: any inline "with {}" overrides them. Random sequences turn
    // this block off with c_idle_defaults.constraint_mode(0).
    constraint c_idle_defaults {
        soft md_req        == 0;
        soft branch_taken  == 0;
        soft csr_enable    == 0;
        soft csr_enable_ie == 0;
        soft csr_imm_sel   == 0;
    }

    // Small CSR address pool so same-address collisions are common
    constraint c_csr_pool {
        soft csr_addr_id inside {`ADDR_MSTATUS, `ADDR_MIE, `ADDR_MTVEC, `ADDR_MSCRATCH,
                                 `ADDR_MEPC, `ADDR_MCAUSE, `ADDR_MTVAL, `ADDR_MIP};
        soft csr_addr_ie inside {`ADDR_MSTATUS, `ADDR_MIE, `ADDR_MTVEC, `ADDR_MSCRATCH,
                                 `ADDR_MEPC, `ADDR_MCAUSE, `ADDR_MTVAL, `ADDR_MIP};
    }

    function new(string name = "hazard_seq_item");
        super.new(name);
        trans_type = "HAZARD_UNDEFINED";
        pass       = 0;
    endfunction

    // ---------------- HELPERS ----------------
    function bit is_flush_condition();
        return (trap_flush || branch_taken || (pc_src == `PC_TARGET) ||
                (pc_src == `JALR_PC) || (pc_src == `MRET_PC));
    endfunction

    function bit is_load_use_hazard();
        return (((use_rs1 && (inst_19_15 == rd_ie)) ||
                 (use_rs2 && (inst_24_20 == rd_ie))) &&
                (rd_ie != 5'b00000) && reg_wr && mem_r);
    endfunction

    // NEW: same CSR address in ID (csr_enable) and IE (csr_enable_ie)
    function bit is_csr_addr_hazard();
        return (csr_enable && csr_enable_ie && (csr_addr_id == csr_addr_ie));
    endfunction

    function bit is_csr_raw_hazard();
        return (csr_enable && !csr_imm_sel &&
                (inst_19_15 == rd_ie) && (rd_ie != 5'b00000) && reg_wr);
    endfunction

    function bit is_fw1_condition();
        return ((inst_19_15 == rd_ie) && use_rs1 && reg_wr && !mem_r && (rd_ie != 5'b00000));
    endfunction

    function bit is_fw2_condition();
        return ((inst_24_20 == rd_ie) && use_rs2 && reg_wr && !mem_r && (rd_ie != 5'b00000));
    endfunction

    // ---------------- CHECK ALL OUTPUTS ----------------
    function void check_all_outputs();
        pass_pc_freeze    = (dut_pc_freeze    === exp_pc_freeze);
        pass_if_id_flush  = (dut_if_id_flush  === exp_if_id_flush);
        pass_if_id_stall  = (dut_if_id_stall  === exp_if_id_stall);
        pass_id_ie_flush  = (dut_id_ie_flush  === exp_id_ie_flush);
        pass_id_ie_stall  = (dut_id_ie_stall  === exp_id_ie_stall);
        pass_flush_buffer = (dut_flush_buffer === exp_flush_buffer);
        pass_fw_1         = (dut_fw_1         === exp_fw_1);
        pass_fw_2         = (dut_fw_2         === exp_fw_2);
        pass_flush_i      = (dut_flush_i      === exp_flush_i);

        pass = pass_pc_freeze & pass_if_id_flush & pass_if_id_stall &
               pass_id_ie_flush & pass_id_ie_stall & pass_flush_buffer &
               pass_fw_1 & pass_fw_2 & pass_flush_i;
    endfunction

    // ---------------- EVALUATE ASSERTIONS A01..A17 ----------------
    function void eval_assertions();
        bit flush_cond, load_use, csr_addr, csr_raw;
        bit no_higher_prio_than_mdbusy, no_higher_prio_than_csr;
        bit no_higher_prio_than_stalld, no_higher_prio_than_stalli;
        bit no_higher_prio_than_buffer, no_any_condition, fwd_possible;

        flush_cond = is_flush_condition();
        load_use   = is_load_use_hazard();
        csr_addr   = is_csr_addr_hazard();
        csr_raw    = is_csr_raw_hazard();

        no_higher_prio_than_mdbusy = !flush_cond;
        no_higher_prio_than_csr    = !flush_cond && !(md_busy || md_req) && !load_use;
        no_higher_prio_than_stalld = no_higher_prio_than_csr && !csr_addr && !csr_raw;
        no_higher_prio_than_stalli = no_higher_prio_than_stalld && !stall_d;
        no_higher_prio_than_buffer = no_higher_prio_than_stalli && !stall_i;
        no_any_condition = no_higher_prio_than_stalld && !stall_d && !stall_i && !buffer_empty;

        // RTL forwarding is gated ONLY by !md_busy
        fwd_possible = !md_busy &&
            ((((inst_19_15 == rd_ie) && use_rs1) || ((inst_24_20 == rd_ie) && use_rs2)) &&
             reg_wr && !mem_r && (rd_ie != 5'b00000));

        a01_flush_if_id_flush     = !flush_cond || (dut_if_id_flush == 1'b1);
        a02_flush_id_ie_flush     = !flush_cond || (dut_id_ie_flush == 1'b1);
        a03_flush_flush_buffer    = !flush_cond || (dut_flush_buffer == 1'b1);
        a04_flush_no_stall_freeze = !flush_cond || (!dut_pc_freeze && !dut_if_id_stall);

        a05_mdbusy_stall = !((md_busy || md_req) && no_higher_prio_than_mdbusy) ||
                           (dut_pc_freeze && dut_if_id_stall);

        a06_mdbusy_id_ie_stall = !((md_busy || md_req) && no_higher_prio_than_mdbusy) ||
                                 (dut_id_ie_stall);

        // load-use: freeze + if_id_stall always; id_ie_stall == stall_d, id_ie_flush == !stall_d
        a07_loaduse_all_three =
            !(load_use && !flush_cond && !(md_busy || md_req)) ||
            (dut_pc_freeze && dut_if_id_stall &&
             (dut_id_ie_stall == stall_d) && (dut_id_ie_flush == !stall_d));

        a08_stalld_id_ie_stall = !(stall_d && no_higher_prio_than_stalld) || (dut_id_ie_stall);

        a09_buffer_no_freeze = !(buffer_empty && no_higher_prio_than_buffer) || (!dut_pc_freeze);

        a10_x0_no_forward = (rd_ie != 5'b00000) || (!dut_fw_1 && !dut_fw_2);

        // csr_addr_hazard legitimately raises id_ie_flush even when rd_ie==0
        a11_x0_no_hazard =
            (rd_ie != 5'b00000) ||
            (!((use_rs1 && (inst_19_15 == rd_ie)) || (use_rs2 && (inst_24_20 == rd_ie))) ||
             !dut_id_ie_flush || flush_cond || md_busy || csr_addr);

        a12_load_no_forward = !(mem_r && reg_wr) || (!dut_fw_1 && !dut_fw_2);

        a13_default_all_zero =
            !(no_any_condition && !fwd_possible) ||
            (!dut_pc_freeze && !dut_if_id_flush && !dut_if_id_stall &&
             !dut_id_ie_flush && !dut_id_ie_stall && !dut_flush_buffer &&
             !dut_fw_1 && !dut_fw_2);

        a14_fw1_preconditions = !dut_fw_1 || (use_rs1 && reg_wr && !mem_r && (rd_ie != 5'b00000));
        a15_fw2_preconditions = !dut_fw_2 || (use_rs2 && reg_wr && !mem_r && (rd_ie != 5'b00000));

        a16_csr_raw_hazard =
            !(csr_raw && no_higher_prio_than_csr) ||
            (dut_if_id_stall && dut_pc_freeze && dut_id_ie_flush);

        // A17: csr address hazard (no higher prio) -> stall ID, freeze PC, bubble IE
        a17_csr_addr_hazard =
            !(csr_addr && no_higher_prio_than_csr) ||
            (dut_if_id_stall && dut_pc_freeze && dut_id_ie_flush && !dut_id_ie_stall);
    endfunction

    // ---------------- DISPLAY ----------------
    virtual function void display(string tag = "HAZARD_TX");
        `uvm_info(tag, $sformatf(
            "\n=============================================\
             \n Hazard Transaction  #%0d  [%s]  @%0t\
             \n-- INPUTS -----------------------------------\
             \n  inst_19_15=%0h inst_24_20=%0h rd_ie=%0h\
             \n  trap_flush=%0b branch_taken=%0b pc_src=%0h md_busy=%0b md_req=%0b\
             \n  mem_r=%0b reg_wr=%0b use_rs1=%0b use_rs2=%0b\
             \n  stall_i=%0b stall_d=%0b buffer_empty=%0b\
             \n  csr_enable=%0b csr_imm_sel=%0b csr_enable_ie=%0b csr_addr_id=%0h csr_addr_ie=%0h\
             \n-- DUT OUTPUTS ------------------------------\
             \n  pc_freeze    : %0b  %-4s\
             \n  if_id_flush  : %0b  %-4s\
             \n  if_id_stall  : %0b  %-4s\
             \n  id_ie_flush  : %0b  %-4s\
             \n  id_ie_stall  : %0b  %-4s\
             \n  flush_buffer : %0b  %-4s\
             \n  fw_1         : %0b  %-4s\
             \n  fw_2         : %0b  %-4s\
             \n  flush_i      : %0b  %-4s\
             \n-- OVERALL ----------------------------------\
             \n  RESULT : %s\
             \n=============================================",
            trans_id, trans_type, $time,
            inst_19_15, inst_24_20, rd_ie,
            trap_flush, branch_taken, pc_src, md_busy, md_req,
            mem_r, reg_wr, use_rs1, use_rs2,
            stall_i, stall_d, buffer_empty,
            csr_enable, csr_imm_sel, csr_enable_ie, csr_addr_id, csr_addr_ie,
            dut_pc_freeze,    pass_pc_freeze    ? "PASS" : "FAIL",
            dut_if_id_flush,  pass_if_id_flush  ? "PASS" : "FAIL",
            dut_if_id_stall,  pass_if_id_stall  ? "PASS" : "FAIL",
            dut_id_ie_flush,  pass_id_ie_flush  ? "PASS" : "FAIL",
            dut_id_ie_stall,  pass_id_ie_stall  ? "PASS" : "FAIL",
            dut_flush_buffer, pass_flush_buffer ? "PASS" : "FAIL",
            dut_fw_1,         pass_fw_1         ? "PASS" : "FAIL",
            dut_fw_2,         pass_fw_2         ? "PASS" : "FAIL",
            dut_flush_i,      pass_flush_i      ? "PASS" : "FAIL",
            pass ? "PASS" : "FAIL"
        ), UVM_LOW)
    endfunction

endclass : hazard_seq_item

`endif // HAZARD_SEQ_ITEM_SV
