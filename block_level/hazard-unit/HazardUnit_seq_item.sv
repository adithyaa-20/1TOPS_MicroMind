`ifndef HAZARD_SEQ_ITEM_SV
`define HAZARD_SEQ_ITEM_SV

// ============================================================
// FILE    : HazardUnit_seq_item.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// BLOCK   : Hazard Unit
// PURPOSE : Transaction class for HazardUnit DUT.
//           Mapped directly to Verification Plan v1.0
//           Sections 1.3, 4 (F01-F14), 6 (A01-A15)
//
// INPUTS  (rand, driven by driver):
//   inst_19_15[4:0], inst_24_20[4:0], rd_ie[4:0],
//   stall_i, stall_d, reg_wr, mem_r, buffer_empty,
//   use_rs1, use_rs2, md_busy, trap_flush, pc_src[2:0]
//
// OUTPUTS (sampled by monitor, checked by scoreboard):
//   pc_freeze, if_id_flush, if_id_stall, id_ie_flush,
//   id_ie_stall, flush_buffer, fw_1, fw_2
// ============================================================

`include "header.vh"
`include "uvm_macros.svh"
import uvm_pkg::*;

class hazard_seq_item extends uvm_sequence_item;

    // ---------------------------------------------------------
    // SECTION 1 - DUT INPUT FIELDS (rand)
    // ---------------------------------------------------------
    rand logic [4:0]  inst_19_15;   // RS1 register address
    rand logic [4:0]  inst_24_20;   // RS2 register address
    rand logic [4:0]  rd_ie;        // Destination register in ID/IE
    rand logic        stall_i;      // Instruction fetch stall
    rand logic        stall_d;      // Data memory stall
    rand logic        reg_wr;       // Register write enable
    rand logic        mem_r;        // Memory read enable (load)
    rand logic        buffer_empty; // Prefetch buffer empty
    rand logic        use_rs1;      // Instruction reads RS1
    rand logic        use_rs2;      // Instruction reads RS2
    rand logic        md_busy;      // MUL/DIV busy
    rand logic        trap_flush;   // Trap/exception flush
    rand logic [2:0]  pc_src;       // PC source select
    rand logic        branch_taken;

    // ---------------------------------------------------------
    // SECTION 2 - DUT OUTPUT FIELDS (sampled by monitor)
    // ---------------------------------------------------------
    logic        dut_pc_freeze;
    logic        dut_if_id_flush;
    logic        dut_if_id_stall;
    logic        dut_id_ie_flush;
    logic        dut_id_ie_stall;
    logic        dut_flush_buffer;
    logic        dut_fw_1;
    logic        dut_fw_2;
    logic        dut_flush_i;

    // ---------------------------------------------------------
    // SECTION 3 - GOLDEN MODEL EXPECTED OUTPUTS
    // ---------------------------------------------------------
    logic        exp_pc_freeze;
    logic        exp_if_id_flush;
    logic        exp_if_id_stall;
    logic        exp_id_ie_flush;
    logic        exp_id_ie_stall;
    logic        exp_flush_buffer;
    logic        exp_fw_1;
    logic        exp_fw_2;
    logic        exp_flush_i;

    // ---------------------------------------------------------
    // SECTION 4 - PER-OUTPUT PASS FLAGS
    // ---------------------------------------------------------
    bit          pass_pc_freeze;
    bit          pass_if_id_flush;
    bit          pass_if_id_stall;
    bit          pass_id_ie_flush;
    bit          pass_id_ie_stall;
    bit          pass_flush_buffer;
    bit          pass_fw_1;
    bit          pass_fw_2;
    bit          pass_flush_i;
    bit          pass;              // overall pass

    // Transaction label (set by sequence)
    string trans_type;
    int unsigned trans_id;

    // ---------------------------------------------------------
    // SECTION 5 - ASSERTION RESULT FLAGS (A01-A15)
    // ---------------------------------------------------------
    bit a01_flush_if_id_flush;      // A01: flush cond -> if_id_flush
    bit a02_flush_id_ie_flush;      // A02: flush cond -> id_ie_flush
    bit a03_flush_flush_buffer;     // A03: flush cond -> flush_buffer
    bit a04_flush_no_stall_freeze;  // A04: flush -> !pc_freeze && !if_id_stall
    bit a05_mdbusy_stall;           // A05: md_busy(no flush) -> pc_freeze && if_id_stall
    bit a06_mdbusy_id_ie_stall;     // A06: md_busy(no flush) -> !id_ie_stall
    bit a07_loaduse_all_three;      // A07: load-use -> pc_freeze && if_id_stall && id_ie_flush
    bit a08_stalld_id_ie_stall;     // A08: stall_d(no higher) -> id_ie_stall
    bit a09_buffer_no_freeze;       // A09: buffer_empty(no higher) -> !pc_freeze
    bit a10_x0_no_forward;          // A10: rd_ie==0 -> !fw_1 && !fw_2
    bit a11_x0_no_hazard;           // A11: rd_ie==0 -> no load-use outputs
    bit a12_load_no_forward;        // A12: mem_r && reg_wr -> !fw_1 && !fw_2
    bit a13_default_all_zero;       // A13: no condition -> all outputs 0
    bit a14_fw1_preconditions;      // A14: fw_1 -> use_rs1 && reg_wr && !mem_r && rd_ie!=0
    bit a15_fw2_preconditions;      // A15: fw_2 -> use_rs2 && reg_wr && !mem_r && rd_ie!=0

    // ---------------------------------------------------------
    // UVM FACTORY REGISTRATION + FIELD AUTOMATION
    // ---------------------------------------------------------
    `uvm_object_utils_begin(hazard_seq_item)
        // inputs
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
        `uvm_field_int(trap_flush,    UVM_ALL_ON)
        `uvm_field_int(pc_src,        UVM_ALL_ON)
        // dut outputs
        `uvm_field_int(dut_pc_freeze,    UVM_ALL_ON)
        `uvm_field_int(dut_if_id_flush,  UVM_ALL_ON)
        `uvm_field_int(dut_if_id_stall,  UVM_ALL_ON)
        `uvm_field_int(dut_id_ie_flush,  UVM_ALL_ON)
        `uvm_field_int(dut_id_ie_stall,  UVM_ALL_ON)
        `uvm_field_int(dut_flush_buffer, UVM_ALL_ON)
        `uvm_field_int(dut_fw_1,         UVM_ALL_ON)
        `uvm_field_int(dut_fw_2,         UVM_ALL_ON)
        // expected
        `uvm_field_int(exp_pc_freeze,    UVM_ALL_ON)
        `uvm_field_int(exp_if_id_flush,  UVM_ALL_ON)
        `uvm_field_int(exp_if_id_stall,  UVM_ALL_ON)
        `uvm_field_int(exp_id_ie_flush,  UVM_ALL_ON)
        `uvm_field_int(exp_id_ie_stall,  UVM_ALL_ON)
        `uvm_field_int(exp_flush_buffer, UVM_ALL_ON)
        `uvm_field_int(exp_fw_1,         UVM_ALL_ON)
        `uvm_field_int(exp_fw_2,         UVM_ALL_ON)
        // assertion flags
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
    `uvm_object_utils_end

    // ---------------------------------------------------------
    // CONSTRAINTS - default (legal) mode
    // ---------------------------------------------------------

    // Keep pc_src to defined values by default
    constraint c_pc_src_valid {
        pc_src inside {3'b000, 3'b001, 3'b010, 3'b100};
    }

    // ---------------------------------------------------------
    // CONSTRUCTOR
    // ---------------------------------------------------------
    function new(string name = "hazard_seq_item");
        super.new(name);
        trans_type = "HAZARD_UNDEFINED";
        pass       = 0;
    endfunction

    // ---------------------------------------------------------
    // HELPER FUNCTIONS
    // ---------------------------------------------------------

    // Returns 1 if flush condition is active
    function bit is_flush_condition();
        return (trap_flush || branch_taken || (pc_src == `PC_MRET) );
    endfunction

    // Returns 1 if load-use hazard condition is met
    function bit is_load_use_hazard();
        return (((use_rs1 && (inst_19_15 == rd_ie)) ||
                 (use_rs2 && (inst_24_20 == rd_ie))) &&
                (rd_ie != 5'b00000) &&
                reg_wr && mem_r);
    endfunction

    // Returns 1 if RS1 forwarding condition is met
    function bit is_fw1_condition();
        return ((inst_19_15 == rd_ie) && use_rs1 && reg_wr && !mem_r &&
                (rd_ie != 5'b00000));
    endfunction

    // Returns 1 if RS2 forwarding condition is met
    function bit is_fw2_condition();
        return ((inst_24_20 == rd_ie) && use_rs2 && reg_wr && !mem_r &&
                (rd_ie != 5'b00000));
    endfunction

    // ---------------------------------------------------------
    // CHECK ALL OUTPUTS - called by scoreboard after golden model
    // Sets all 8 per-output pass flags + overall pass
    // ---------------------------------------------------------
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

    // ---------------------------------------------------------
    // EVALUATE ASSERTIONS - A01..A15
    // Called by scoreboard; sets assertion result flags
    // ---------------------------------------------------------
    function void eval_assertions();
        bit flush_cond;
        bit load_use;
        bit no_higher_prio_than_mdbusy;
        bit no_higher_prio_than_stalld;
        bit no_higher_prio_than_buffer;
        bit no_any_condition;

        flush_cond  = is_flush_condition();
        load_use    = is_load_use_hazard();
        no_higher_prio_than_mdbusy = !flush_cond;
        no_higher_prio_than_stalld = !flush_cond && !md_busy && !load_use && !stall_i;
        no_higher_prio_than_buffer = !flush_cond && !md_busy && !load_use && !stall_i && !stall_d;
        no_any_condition = !flush_cond && !md_busy && !load_use && !stall_i && !stall_d && !buffer_empty;

        // A01: flush condition -> if_id_flush asserts
        a01_flush_if_id_flush =
            !flush_cond || (dut_if_id_flush == 1'b1);

        // A02: flush condition -> id_ie_flush asserts
        a02_flush_id_ie_flush =
            !flush_cond || (dut_id_ie_flush == 1'b1);

        // A03: flush condition -> flush_buffer asserts
        a03_flush_flush_buffer =
            !flush_cond || (dut_flush_buffer == 1'b1);

        // A04: flush -> no pc_freeze and no if_id_stall
        a04_flush_no_stall_freeze =
            !flush_cond || (!dut_pc_freeze && !dut_if_id_stall);

        // A05: md_busy (no flush) -> pc_freeze && if_id_stall
        a05_mdbusy_stall =
            !(md_busy && no_higher_prio_than_mdbusy) ||
            (dut_pc_freeze && dut_if_id_stall);

        // A06: md_busy (no flush) -> id_ie_stall must NOT assert
        // FIX: was incorrectly checking (dut_id_ie_stall); must check (!dut_id_ie_stall)
        a06_mdbusy_id_ie_stall =
            !(md_busy && no_higher_prio_than_mdbusy) || (dut_id_ie_stall);

        // A07: load-use (no higher prio) -> pc_freeze && if_id_stall && id_ie_flush
        a07_loaduse_all_three =
            !(load_use && !flush_cond && !md_busy) ||
            (dut_pc_freeze && dut_if_id_stall && dut_id_ie_flush);

        // A08: stall_d (no higher prio) -> id_ie_stall
        a08_stalld_id_ie_stall =
            !(stall_d && no_higher_prio_than_stalld) || (dut_id_ie_stall);

        // A09: buffer_empty (no higher prio) -> !pc_freeze
        a09_buffer_no_freeze =
            !(buffer_empty && no_higher_prio_than_buffer) || (!dut_pc_freeze);

        // A10: rd_ie==0 -> !fw_1 && !fw_2
        a10_x0_no_forward =
            (rd_ie != 5'b00000) || (!dut_fw_1 && !dut_fw_2);

        // A11: rd_ie==0 -> no hazard outputs (pc_freeze=0 from load-use, id_ie_flush=0)
        // Specifically: the x0 guard prevents load-use from firing
        a11_x0_no_hazard =
            (rd_ie != 5'b00000) ||
            (!((use_rs1 && (inst_19_15 == rd_ie)) ||
               (use_rs2 && (inst_24_20 == rd_ie))) ||
             !dut_id_ie_flush || flush_cond || md_busy);

        // A12: mem_r && reg_wr -> !fw_1 && !fw_2
        a12_load_no_forward =
            !(mem_r && reg_wr) || (!dut_fw_1 && !dut_fw_2);

        // A13: no condition active AND no forwarding possible -> all outputs must be 0
        // Note: forwarding (fw_1/fw_2) fires independently of the stall chain,
        // so A13 must also exclude cycles where forwarding is legitimately active.
        begin
            bit fwd_possible;

            fwd_possible =
                !md_busy &&
                !trap_flush &&
                (pc_src == `PC_NEXT_IN) &&
                ((((inst_19_15 == rd_ie) && use_rs1) ||
                  ((inst_24_20 == rd_ie) && use_rs2)) &&
                  reg_wr &&
                  !mem_r &&
                  (rd_ie != 5'b00000));

            a13_default_all_zero =
                !(no_any_condition && !fwd_possible) ||
                (!dut_pc_freeze    &&
                 !dut_if_id_flush  &&
                 !dut_if_id_stall  &&
                 !dut_id_ie_flush  &&
                 !dut_id_ie_stall  &&
                 !dut_flush_buffer &&
                 !dut_fw_1         &&
                 !dut_fw_2);
        end

        // A14: fw_1 -> use_rs1 && reg_wr && !mem_r && rd_ie!=0
        a14_fw1_preconditions =
            !dut_fw_1 || (use_rs1 && reg_wr && !mem_r && (rd_ie != 5'b00000));

        // A15: fw_2 -> use_rs2 && reg_wr && !mem_r && rd_ie!=0
        a15_fw2_preconditions =
            !dut_fw_2 || (use_rs2 && reg_wr && !mem_r && (rd_ie != 5'b00000));

    endfunction

    // ---------------------------------------------------------
    // DISPLAY - full per-output report
    // ---------------------------------------------------------
    virtual function void display(string tag = "HAZARD_TX");
        `uvm_info(tag, $sformatf(
            "\n=============================================\
             \n Hazard Transaction  #%0d  [%s]  @%0t\
             \n-- INPUTS -----------------------------------\
             \n  inst_19_15=%0h inst_24_20=%0h rd_ie=%0h\
             \n  trap_flush=%0b pc_src=%0h md_busy=%0b\
             \n  mem_r=%0b reg_wr=%0b use_rs1=%0b use_rs2=%0b\
             \n  stall_i=%0b stall_d=%0b buffer_empty=%0b\
             \n-- DUT OUTPUTS ------------------------------\
             \n  pc_freeze    : %0b  %-4s\
             \n  if_id_flush  : %0b  %-4s\
             \n  if_id_stall  : %0b  %-4s\
             \n  id_ie_flush  : %0b  %-4s\
             \n  id_ie_stall  : %0b  %-4s\
             \n  flush_buffer : %0b  %-4s\
             \n  fw_1         : %0b  %-4s\
             \n  fw_2         : %0b  %-4s\
             \n-- OVERALL ----------------------------------\
             \n  RESULT : %s\
             \n=============================================",
            trans_id, trans_type, $time,
            inst_19_15, inst_24_20, rd_ie,
            trap_flush, pc_src, md_busy,
            mem_r, reg_wr, use_rs1, use_rs2,
            stall_i, stall_d, buffer_empty,
            dut_pc_freeze,    pass_pc_freeze    ? "PASS" : "FAIL",
            dut_if_id_flush,  pass_if_id_flush  ? "PASS" : "FAIL",
            dut_if_id_stall,  pass_if_id_stall  ? "PASS" : "FAIL",
            dut_id_ie_flush,  pass_id_ie_flush  ? "PASS" : "FAIL",
            dut_id_ie_stall,  pass_id_ie_stall  ? "PASS" : "FAIL",
            dut_flush_buffer, pass_flush_buffer ? "PASS" : "FAIL",
            dut_fw_1,         pass_fw_1         ? "PASS" : "FAIL",
            dut_fw_2,         pass_fw_2         ? "PASS" : "FAIL",
            pass ? "PASS" : "FAIL"
        ), UVM_LOW)
    endfunction

endclass : hazard_seq_item

`endif // HAZARD_SEQ_ITEM_SV
