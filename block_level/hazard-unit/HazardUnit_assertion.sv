`ifndef HAZARD_ASSERTION_SV
`define HAZARD_ASSERTION_SV

// ============================================================
// FILE    : HazardUnit_assertion.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// BLOCK   : Hazard Unit
// PURPOSE : SVA assertion module bound to HazardUnit DUT.
//           Implements all 15 assertions A01..A15 from the
//           verification plan Section 6.
//
//  Bound in tb_top via:
//    bind HazardUnit hazard_assertions u_hazard_assert (
//      .clk          (clk),
//      .inst_19_15   (inst_19_15),
//      ...all ports...
//    );
//
// NOTE    : HazardUnit is combinational. All assertions use
//           @(posedge clk) semantics with a 1-cycle observation
//           window (outputs are combinational from inputs).
// ============================================================

`include "header.vh"

module hazard_assertions (
    input logic        clk,
    // Inputs
    input logic [4:0]  inst_19_15,
    input logic [4:0]  inst_24_20,
    input logic [4:0]  rd_ie,
    input logic        stall_i,
    input logic        stall_d,
    input logic        reg_wr,
    input logic        mem_r,
    input logic        buffer_empty,
    input logic        use_rs1,
    input logic        use_rs2,
    input logic        md_busy,
    input logic        trap_flush,
    input logic [2:0]  pc_src,
    input logic        branch_taken,
    // Outputs
    input logic        pc_freeze,
    input logic        if_id_flush,
    input logic        if_id_stall,
    input logic        id_ie_flush,
    input logic        id_ie_stall,
    input logic        flush_buffer,
    input logic        fw_1,
    input logic        fw_2,
    input logic        flush_i
);

    // ── Helper wires ──────────────────────────────────────────
    wire flush_cond  = (trap_flush || branch_taken || (pc_src == `PC_MRET));
    wire load_use    = (((use_rs1 && (inst_19_15 == rd_ie)) ||
                         (use_rs2 && (inst_24_20 == rd_ie))) &&
                        (rd_ie != 5'b00000) &&
                        reg_wr && mem_r);
    wire no_flush    = !flush_cond;
    wire no_f_md     = !flush_cond && !md_busy;
    wire no_f_md_lu  = !flush_cond && !md_busy && !load_use;
    wire no_f_md_lu_si = !flush_cond && !md_busy && !load_use && !stall_i;
    wire no_f_md_lu_si_sd = !flush_cond && !md_busy && !load_use && !stall_i && !stall_d;

    // ────────────────────────────────────────────────────────────────
    // A01 : flush condition → if_id_flush asserts
    // ────────────────────────────────────────────────────────────────
    property p_a01_flush_if_id_flush;
        @(posedge clk) flush_cond |-> if_id_flush;
    endproperty
    A01_FLUSH_IF_ID_FLUSH:
        assert property (p_a01_flush_if_id_flush)
        else $error("A01 FAIL: flush cond but if_id_flush=0 (trap=%0b pc_src=%0h)",
                     trap_flush, pc_src);

    // ────────────────────────────────────────────────────────────────
    // A02 : flush condition → id_ie_flush asserts
    // ────────────────────────────────────────────────────────────────
    property p_a02_flush_id_ie_flush;
        @(posedge clk) flush_cond |-> id_ie_flush;
    endproperty
    A02_FLUSH_ID_IE_FLUSH:
        assert property (p_a02_flush_id_ie_flush)
        else $error("A02 FAIL: flush cond but id_ie_flush=0");

    // ────────────────────────────────────────────────────────────────
    // A03 : flush condition → flush_buffer asserts
    // ────────────────────────────────────────────────────────────────
    property p_a03_flush_buffer;
        @(posedge clk) flush_cond |-> flush_buffer;
    endproperty
    A03_FLUSH_BUFFER:
        assert property (p_a03_flush_buffer)
        else $error("A03 FAIL: flush cond but flush_buffer=0");

    // ────────────────────────────────────────────────────────────────
    // A04 : flush → no pc_freeze and no if_id_stall
    // ────────────────────────────────────────────────────────────────
    property p_a04_flush_no_stall_freeze;
        @(posedge clk) flush_cond |-> (!pc_freeze && !if_id_stall);
    endproperty
    A04_FLUSH_NO_STALL_FREEZE:
        assert property (p_a04_flush_no_stall_freeze)
        else $error("A04 FAIL: flush with pc_freeze=%0b if_id_stall=%0b",
                     pc_freeze, if_id_stall);

    // ────────────────────────────────────────────────────────────────
    // A05 : md_busy (no flush) → pc_freeze && if_id_stall
    // ────────────────────────────────────────────────────────────────
    property p_a05_mdbusy_stall;
        @(posedge clk) (md_busy && no_flush) |-> (pc_freeze && if_id_stall);
    endproperty
    A05_MDBUSY_STALL:
        assert property (p_a05_mdbusy_stall)
        else $error("A05 FAIL: md_busy but pc_freeze=%0b if_id_stall=%0b",
                     pc_freeze, if_id_stall);

    // ────────────────────────────────────────────────────────────────
    // A06 : md_busy (no flush) → id_ie_stall MUST assert
    // (new architecture: freeze ID/IE during MulDiv)
    // ────────────────────────────────────────────────────────────────
    property p_a06_mdbusy_id_ie_stall;
    	@(posedge clk)
    		(md_busy && no_flush) |-> id_ie_stall;
    endproperty

    A06_MDBUSY_ID_IE_STALL:
    	assert property (p_a06_mdbusy_id_ie_stall)
    	else $error("A06 FAIL: md_busy but id_ie_stall=0");

    // ────────────────────────────────────────────────────────────────
    // A07 : load-use (no flush, no md_busy) → pc_freeze && if_id_stall && id_ie_flush
    // ────────────────────────────────────────────────────────────────
    property p_a07_loaduse_all_three;
        @(posedge clk) (load_use && no_f_md) |->
            (pc_freeze && if_id_stall && id_ie_flush);
    endproperty
    A07_LOADUSE_ALL_THREE:
        assert property (p_a07_loaduse_all_three)
        else $error("A07 FAIL: load-use pc_freeze=%0b if_id_stall=%0b id_ie_flush=%0b",
                     pc_freeze, if_id_stall, id_ie_flush);

    // ────────────────────────────────────────────────────────────────
    // A08 : stall_d (no higher priority) → id_ie_stall
    // ────────────────────────────────────────────────────────────────
    property p_a08_stalld_id_ie_stall;
        @(posedge clk) (stall_d && no_f_md_lu_si) |-> id_ie_stall;
    endproperty
    A08_STALLD_ID_IE_STALL:
        assert property (p_a08_stalld_id_ie_stall)
        else $error("A08 FAIL: stall_d but id_ie_stall=0");

    // ────────────────────────────────────────────────────────────────
    // A09 : buffer_empty (no higher priority) → pc_freeze must NOT assert
    // ────────────────────────────────────────────────────────────────
    property p_a09_buffer_no_freeze;
        @(posedge clk) (buffer_empty && no_f_md_lu_si_sd) |-> !pc_freeze;
    endproperty
    A09_BUFFER_NO_FREEZE:
        assert property (p_a09_buffer_no_freeze)
        else $error("A09 FAIL: buffer_empty only but pc_freeze=1");

    // ────────────────────────────────────────────────────────────────
    // A10 : rd_ie==0 → fw_1 and fw_2 must not assert
    // ────────────────────────────────────────────────────────────────
    property p_a10_x0_no_forward;
        @(posedge clk) (rd_ie == 5'b00000) |-> (!fw_1 && !fw_2);
    endproperty
    A10_X0_NO_FORWARD:
        assert property (p_a10_x0_no_forward)
        else $error("A10 FAIL: rd_ie=0 but fw_1=%0b fw_2=%0b", fw_1, fw_2);

    // ────────────────────────────────────────────────────────────────
    // A11 : rd_ie==0 → load-use hazard outputs must not assert (id_ie_flush stays 0)
    // (Only id_ie_flush is exclusively owned by load-use in the priority chain)
    // ────────────────────────────────────────────────────────────────
    property p_a11_x0_no_hazard;
        @(posedge clk)
        ((rd_ie == 5'b00000) && !flush_cond && !md_busy) |-> !id_ie_flush;
    endproperty
    A11_X0_NO_HAZARD:
        assert property (p_a11_x0_no_hazard)
        else $error("A11 FAIL: rd_ie=0 but id_ie_flush=1 (no flush/md)");

    // ────────────────────────────────────────────────────────────────
    // A12 : mem_r && reg_wr → no forwarding (fw_1 and fw_2 stay 0)
    // ────────────────────────────────────────────────────────────────
    property p_a12_load_no_forward;
        @(posedge clk) (mem_r && reg_wr) |-> (!fw_1 && !fw_2);
    endproperty
    A12_LOAD_NO_FORWARD:
        assert property (p_a12_load_no_forward)
        else $error("A12 FAIL: load in ID/IE (mem_r=1) but fw_1=%0b fw_2=%0b",
                     fw_1, fw_2);

    // ────────────────────────────────────────────────────────────────
    // A13 : No condition active → all 8 outputs must be 0
    // ────────────────────────────────────────────────────────────────
    wire no_condition =
                    !flush_cond &&
                    !md_busy &&
                    !load_use &&
                    !stall_i &&
                    !stall_d &&
                    !buffer_empty;

    // Forwarding now gated in RTL:
    // !md_busy && !trap_flush && pc_src==PC_NEXT_IN
    wire fwd_possible =
                    !md_busy &&
                    !trap_flush &&
                    (pc_src == `PC_NEXT_IN) &&
                    ((((inst_19_15 == rd_ie) && use_rs1) ||
                      ((inst_24_20 == rd_ie) && use_rs2)) &&
                     reg_wr &&
                     !mem_r &&
                     (rd_ie != 5'b00000));

    property p_a13_default_all_zero;
        @(posedge clk)
        (no_condition && !fwd_possible) |->
            (!pc_freeze && !if_id_flush && !if_id_stall &&
             !id_ie_flush && !id_ie_stall && !flush_buffer &&
             !fw_1 && !fw_2);
    endproperty
    A13_DEFAULT_ALL_ZERO:
        assert property (p_a13_default_all_zero)
        else $error("A13 FAIL: no condition but outputs non-zero");

    // ────────────────────────────────────────────────────────────────
    // A14 : fw_1 asserts only when preconditions met
    // ────────────────────────────────────────────────────────────────
    property p_a14_fw1_preconditions;
        @(posedge clk) fw_1 |->
            (use_rs1 && reg_wr && !mem_r && (rd_ie != 5'b00000) &&
             (inst_19_15 == rd_ie));
    endproperty
    A14_FW1_PRECONDITIONS:
        assert property (p_a14_fw1_preconditions)
        else $error("A14 FAIL: fw_1=1 but preconditions not met");

    // ────────────────────────────────────────────────────────────────
    // A15 : fw_2 asserts only when preconditions met
    // ────────────────────────────────────────────────────────────────
    property p_a15_fw2_preconditions;
        @(posedge clk) fw_2 |->
            (use_rs2 && reg_wr && !mem_r && (rd_ie != 5'b00000) &&
             (inst_24_20 == rd_ie));
    endproperty
    A15_FW2_PRECONDITIONS:
        assert property (p_a15_fw2_preconditions)
        else $error("A15 FAIL: fw_2=1 but preconditions not met");

    // ────────────────────────────────────────────────────────────────
    // COVER PROPERTIES — ensure all assertion antecedents are exercised
    // ────────────────────────────────────────────────────────────────
    C01_FLUSH_SEEN:    cover property (@(posedge clk) flush_cond);
    C02_TRAP_SEEN:     cover property (@(posedge clk) trap_flush);
    C03_PCSRC_SEEN:    cover property (@(posedge clk) pc_src != `PC_NEXT_IN);
    C04_MDBUSY_SEEN:   cover property (@(posedge clk) md_busy && !flush_cond);
    C05_LOADUSE_SEEN:  cover property (@(posedge clk) load_use && !flush_cond && !md_busy);
    C06_STALLI_SEEN:   cover property (@(posedge clk) stall_i && no_f_md_lu);
    C07_STALLD_SEEN:   cover property (@(posedge clk) stall_d && no_f_md_lu_si);
    C08_BUFFER_SEEN:   cover property (@(posedge clk) buffer_empty && no_f_md_lu_si_sd);
    C09_FW1_SEEN:      cover property (@(posedge clk) fw_1);
    C10_FW2_SEEN:      cover property (@(posedge clk) fw_2);
    C11_X0_SEEN:       cover property (@(posedge clk) rd_ie == 5'b00000);
    C12_LOAD_NO_FWD:   cover property (@(posedge clk) mem_r && reg_wr);
    C13_IDLE_SEEN:     cover property (@(posedge clk) no_condition && !fwd_possible);
    // A06 failure scenario:
    // md_busy active but ID/IE stall missing
    C14_A06_VIOLATION: cover property (@(posedge clk) md_busy && no_flush && id_ie_stall);

endmodule : hazard_assertions

`endif // HAZARD_ASSERTION_SV
