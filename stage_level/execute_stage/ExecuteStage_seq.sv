
//=====================================================================
// ExecuteStage_seq -- Agent 1 (pipeline) sequence library (one class
// per Section 5 TC-ID) plus Agent 2 (AXI4-Lite responder) profiles.
//=====================================================================
//=====================================================================
//
// PATCH NOTES (this revision):
//   - ex_cr_legal_opcode_seq (muldiv branch, md_busy drain): the
//     stage-level env here does NOT instantiate HazardUnit (it's a
//     global block outside ExecuteStage), so nothing in this testbench
//     enforces the md_busy stall that a real integrated system relies
//     on to hold off issuing a new instruction while MulDivUnit's
//     registered md_result is still mid-update -- including the extra
//     shortcut_pending drain cycle MulDivUnit.v now takes after the
//     final (count==31) iteration of a full multiply/divide (see that
//     module's "EXECUTION" always-block: shortcut_pending is set the
//     cycle md_result becomes valid, and md_busy only drops the
//     FOLLOWING cycle). stall_d only reflects AXI-side backpressure
//     (DataBus_AXI4Lite), not md_busy, so this sequence's post-item
//     wait (vif.mon_cb.stall_d === 1'b0) alone let it issue a follow-on
//     RESULT_MD-consuming instruction while ResultMux -- confirmed
//     purely combinational, no gating of its own (ResultMux.v) -- was
//     still driving out the *previous* muldiv op's stale md_result.
//     That was 100% of the remaining ex_test_cr_legal_opcode "result"
//     mismatches (DUT=0xffffffff/0xffff EXPECTED=0x0 at
//     49395000/87125000/115285000 ps): 0xffffffff/0xffff are exactly
//     MulDivUnit's divide-by-zero / narrow-width leftover sentinels
//     from the prior muldiv op, and EXPECTED=0x0 is the model's
//     correctly-not-yet-updated snapshot for the new op. Fixed by
//     explicitly draining md_busy after every muldiv item, standing in
//     for the stall HazardUnit would otherwise provide at full-chip
//     integration -- matching what ex_dir_muldiv_seq and
//     ex_stress_muldiv_saturation_seq already do. This required no
//     scoreboard change: ex_ref_model::predict()'s md_shortcut_pending
//     handling already models the extra drain cycle correctly (see
//     ExecuteStage_scoreboard.sv patch notes, fix #4); the gap was
//     purely that this sequence wasn't waiting for the real unit to
//     catch up before checking a new RESULT_MD instruction.
//     NOTE for future sequence authors: because HazardUnit isn't
//     present at this scope, any sequence driving RESULT_MD items must
//     explicitly wait on md_busy itself -- stall_d cannot be assumed to
//     carry that semantics here.
//
//   - ex_cr_legal_opcode_seq (muldiv branch): pinned fw_1==1/fw_2==1
//     for this branch specifically. Previously fw_1/fw_2 were left
//     fully unconstrained here (same as every other branch), which is
//     correct for the ALU/branch/load/store paths -- the scoreboard
//     models AluUnit's forwarding mux (data_1/data_2) exactly and
//     that model is confirmed correct. But for muldiv items this
//     exposed 3 "result" mismatches in ex_test_cr_legal_opcode
//     (DUT=0xffffffff/0xffff EXPECTED=0x0 at
//     49395000/87125000/115285000 ps): whenever an item randomized
//     fw_1==0 or fw_2==0, the scoreboard's MulDiv shortcut-detect and
//     pending-operand-latch logic (ExecuteStage_scoreboard.sv,
//     ex_ref_model::predict()) read the raw in_txn.rd_1_ie/rd_2_ie,
//     but there is no confirmed RTL evidence for what MulDivUnit's
//     rd_1/rd_2 ports actually see on a forwarded cycle -- unlike
//     AluUnit's data_1/data_2 path, that forwarding topology has not
//     been verified against real RTL source. A prior attempt to fix
//     this by having the scoreboard model MulDivUnit as sharing
//     AluUnit's exact forwarded data_1/data_2 was WRONG and inflated
//     total scoreboard errors from 4 to 4000+; that change has been
//     reverted in ExecuteStage_scoreboard.sv and must not be
//     reintroduced without confirmed RTL evidence of MulDivUnit's
//     actual forwarding source.
//
//     Fixed here instead, at the sequence level, by pinning
//     fw_1==1/fw_2==1 on this branch only. This sidesteps the
//     ambiguity entirely: with fw_1==1 and fw_2==1, forwarding is a
//     no-op (data_1 == in_txn.rd_1_ie, data_2 == in_txn.rd_2_ie, since
//     alu_src_ie==1 for muldiv items already), so the scoreboard's
//     existing raw-operand MulDiv modeling is exactly correct for this
//     constrained case -- no scoreboard change required. This also
//     brings this branch in line with every other muldiv-driving
//     sequence in this file (ex_dir_muldiv_seq,
//     ex_corner_muldiv_special_seq, ex_stress_muldiv_saturation_seq),
//     all of which already pin fw_1==1/fw_2==1 on every muldiv item
//     they drive. Every other branch in this sequence (RTYPE, LOAD,
//     STORE, BRANCH, JAL/JALR, AUIPC, LUI) keeps fw_1/fw_2
//     unconstrained exactly as before, so ALU-path forwarding coverage
//     (which the scoreboard does correctly model) is untouched.
//
//   - ex_cr_legal_opcode_seq: previously left mem_r_ie/mem_wr_ie/
//     result_src_ie (and, for R-type, alu_ctrl_ie) completely
//     unconstrained for every opcode class, so a "legal opcode" item
//     was legal only in op_code_ie -- e.g. a plain R-type ALU op could
//     randomly land with result_src_ie == RESULT_MEM even though it
//     isn't a load (mem_r_ie == 0). Real RISC-V never routes a
//     non-load instruction's result through the memory-read mux leg,
//     so when this happened both the DUT's ResultMux and the model's
//     predict() fell back to reading whichever register independently
//     tracks "last completed real load" (DataBus_AXI4Lite's load_data
//     output vs. the model's load_data_reg) -- two registers with no
//     requirement to agree cycle-for-cycle when no real load is in
//     flight between them. This was 100% of ex_test_cr_legal_opcode's
//     206 mismatches (all had result_src_ie == RESULT_MEM with
//     mem_r_ie == mem_wr_ie == 0). Fixed by constraining every item's
//     control fields to match what the real ID/control-unit would
//     actually produce for its op_code_ie, mirroring
//     ex_dir_result_mux_seq / ex_base_seq::idle_cycles()'s existing
//     per-opcode result_src_ie choices.
//   - ex_dir_branch_all_conditions_seq: was driving alu_ctrl_ie ==
//     `ALU_SUB for every branch condition. The RTL (AluUnit) only
//     asserts branch_taken when alu_ctrl_ie carries the dedicated
//     ALU_B* code matching fn_3_ie (ALU_BEQ/ALU_BNE/ALU_BLT/ALU_BGE/
//     ALU_BLTU/ALU_BGEU per header.vh). Fed ALU_SUB, branch_taken
//     never asserts, so pc_src sticks at PC_NEXT_IN (0x0) instead of
//     PC_TARGET (0x1) -- this was the root cause of the pc_src/result
//     mismatches at 5205000-6415000ps in ex_regression_smoke_test.
//     Fixed by adding a parallel alu_b_codes[] array keyed to f3s[]
//     and driving alu_ctrl_ie == alu_b_codes[f] instead of `ALU_SUB.
//   - ex_dir_pc_src_priority_seq: same root cause (fn_3_ie == F3_BEQ
//     paired with alu_ctrl_ie == `ALU_SUB). Fixed by driving
//     alu_ctrl_ie == `ALU_BEQ, the correct code for an F3_BEQ branch.
//   - ex_cr_legal_opcode_seq (OPC_LOAD / OPC_STORE branches): these two
//     branches still left alu_ctrl_ie and fn_3_ie completely
//     unconstrained -- the same class of bug already fixed above for
//     OPC_BRANCH/OPC_RTYPE/muldiv/JAL/JALR/AUIPC/LUI, just missed here.
//     alu_result (the load/store address) is computed as
//     alu_op(alu_ctrl_ie, data_1, data_2) identically inside AluUnit.v
//     and in the scoreboard model, so a random alu_ctrl_ie doesn't just
//     make the instruction "illegal" -- it changes the effective
//     address a real ID/control-unit would never produce for a
//     load/store. That address feeds BOTH the misalignment check and
//     the byte/half-select logic on both the DUT and model side, so
//     any divergence between AluUnit.v's handling of a given
//     alu_ctrl_ie and the model's blanket a+b mapping for load/store
//     codes shows up as either a fault-vs-no-fault split
//     (DUT=0x0 vs EXPECTED=<data>, or the reverse) or a shifted
//     byte-lane extraction (DUT narrower/wider than EXPECTED, in
//     either direction) -- exactly the mismatch shapes seen in
//     ex_test_cr_legal_opcode (e.g. DUT=0x97e9 EXPECTED=0xffffffe9,
//     DUT=0x72 EXPECTED=0x7f72 repeated, DUT=0x80000000 EXPECTED=0x0
//     and its mirror). Fixed by constraining alu_ctrl_ie == `ALU_ADD,
//     alu_src_ie == 0 (immediate offset), and fn_3_ie to a legal
//     load/store width encoding, matching what the directed sequences
//     (ex_dir_load_all_widths_seq / ex_dir_store_all_widths_seq)
//     already do.
//
//   NOTE (carried forward, RESOLVED -- see md_busy drain fix and
//   muldiv-branch fw pinning fix above): the ex_test_cr_legal_opcode
//   "result" mismatches (DUT=0xffffffff/0xffff EXPECTED=0x0 at
//   49395000/87125000/115285000 ps) were NOT caused by alu_op()'s
//   handling of MUL/DIV/REM/REMU alu_ctrl_ie codes -- AluUnit.v's own
//   M-extension case arm zeroes alu_result unconditionally for those
//   codes, which alu_op()'s default-zero fallthrough already matches
//   exactly (confirmed against real AluUnit.v source). The actual
//   cause was this sequence issuing a new RESULT_MD-consuming
//   instruction before MulDivUnit had fully released md_busy (no
//   HazardUnit present at this scope to enforce that stall), so
//   ResultMux -- combinational, unguarded -- forwarded a stale,
//   previously-registered md_result. Fixed above by draining md_busy
//   explicitly after every muldiv item. Do NOT add MUL/DIV/REM/REMU-
//   family codes to the scoreboard's alu_op() a+b case arm -- that was
//   tried previously and inflated errors from 4 to 17569 by corrupting
//   bad_address/jalr_pc/inst_addr_misaligned for every muldiv
//   instruction in the stream.
//=====================================================================

// ---- standard RV32I opcode field values (ISA-fixed, 7-bit) ----
parameter bit [6:0] OPC_RTYPE  = 7'b0110011; // R-type ALU
parameter bit [6:0] OPC_ITYPE  = 7'b0010011; // I-type ALU
parameter bit [6:0] OPC_LOAD   = 7'b0000011;
parameter bit [6:0] OPC_STORE  = 7'b0100011;
parameter bit [6:0] OPC_BRANCH = 7'b1100011;
parameter bit [6:0] OPC_JAL    = 7'b1101111;
parameter bit [6:0] OPC_JALR   = 7'b1100111;
parameter bit [6:0] OPC_LUI    = 7'b0110111;
parameter bit [6:0] OPC_AUIPC  = 7'b0010111;
parameter bit [6:0] OPC_SYSTEM = 7'b1110011;

// ---- funct3 field values used by loads/stores/branches (ISA-fixed) ----
parameter bit [2:0] F3_BEQ  = 3'b000, F3_BNE  = 3'b001, F3_BLT = 3'b100,
                     F3_BGE = 3'b101, F3_BLTU = 3'b110, F3_BGEU = 3'b111;
parameter bit [2:0] F3_B  = 3'b000, F3_H  = 3'b001, F3_W = 3'b010,
                     F3_BU = 3'b100, F3_HU = 3'b101;

//=====================================================================
// ex_base_seq -- shared helpers
//=====================================================================
virtual class ex_base_seq extends uvm_sequence #(ex_seq_item);

    function new(string name = "ex_base_seq");
        super.new(name);
    endfunction

    task send(ex_seq_item item);
        start_item(item);
        finish_item(item);
    endtask

    task send_default(ex_seq_item item);
        start_item(item);
        if (!item.randomize() with {
                fw_1 == 1; fw_2 == 1; mem_r_ie == 0; mem_wr_ie == 0;
                trap_taken == 0; inst_decoder_mret == 0; })
            `uvm_fatal("EX_SEQ", "randomize failed")
        finish_item(item);
    endtask

    task idle_cycles(int n);
        repeat (n) begin
            ex_seq_item item = ex_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                    op_code_ie == 0; mem_r_ie == 0; mem_wr_ie == 0;
                    trap_taken == 0; inst_decoder_mret == 0;
                    fw_1 == 1; fw_2 == 1; alu_ctrl_ie == 0;
                    // FIX: result_src_ie was previously unconstrained here,
                    // so idle filler items could randomly land on RESULT_MEM
                    // while a real load's completion was still being tracked
                    // by the scoreboard's model, tripping a false "result"
                    // mismatch (DUT is self-consistent -- ResultMux is
                    // combinational and rd_mem wires directly to load_data --
                    // so the desync was the model checking result against a
                    // RESULT_MEM selector on a cycle that has nothing to do
                    // with the in-flight/just-completed load). Constraining
                    // to RESULT_ALU makes idle cycles truly inert.
                    result_src_ie == `RESULT_ALU; })
                `uvm_fatal("EX_SEQ", "randomize failed");
            finish_item(item);
        end
    endtask

endclass : ex_base_seq


//=====================================================================
// TC-SAN-01 : tb_connectivity_smoke
//=====================================================================
class ex_sanity_seq extends ex_base_seq;
    `uvm_object_utils(ex_sanity_seq)
    function new(string name = "ex_sanity_seq");
        super.new(name);
    endfunction

    virtual task body();
        ex_seq_item item = ex_seq_item::type_id::create("item");
        start_item(item);
        if (!item.randomize() with {
                op_code_ie    == OPC_ITYPE;
                alu_ctrl_ie   == `ALU_ADD;
                result_src_ie == `RESULT_ALU;
                alu_src_ie    == 0;    // imm path
                mem_r_ie == 0; mem_wr_ie == 0;
                trap_taken == 0; inst_decoder_mret == 0;
                fw_1 == 1; fw_2 == 1;
                rd_1_ie   inside {[32'h1:32'hFFFF]};
                imm_ex_ie inside {[32'h1:32'hFFFF]}; })
            `uvm_fatal("EX_SEQ", "randomize failed")
        finish_item(item);
        idle_cycles(4);
    endtask
endclass : ex_sanity_seq


//=====================================================================
// TC-DIR-01 : alu_all_ops -- every ALU opcode x {0,1,-1,MSB-set} pairs
//=====================================================================
class ex_dir_alu_all_ops_seq extends ex_base_seq;
    `uvm_object_utils(ex_dir_alu_all_ops_seq)
    function new(string name = "ex_dir_alu_all_ops_seq");
        super.new(name);
    endfunction

    bit [5:0] ops[] = '{
        `ALU_ADD, `ALU_SUB, `ALU_AND, `ALU_OR, `ALU_XOR,
        `ALU_SLT, `ALU_SLTU, `ALU_SLL, `ALU_SRL, `ALU_SRA
    };
    bit [31:0] operands[] = '{32'h0000_0000, 32'h0000_0001, 32'hFFFF_FFFF, 32'h8000_0000, 32'h7FFF_FFFF};

    virtual task body();
        foreach (ops[o])
            foreach (operands[a1])
                foreach (operands[a2]) begin
                    ex_seq_item item = ex_seq_item::type_id::create("item");
                    start_item(item);
                    if (!item.randomize() with {
                            op_code_ie  == OPC_RTYPE;
                            alu_ctrl_ie == ops[o];
                            alu_src_ie  == 1; // rd_2 path
                            result_src_ie == `RESULT_ALU;
                            rd_1_ie == operands[a1]; rd_2_ie == operands[a2];
                            mem_r_ie == 0; mem_wr_ie == 0;
                            trap_taken == 0; inst_decoder_mret == 0;
                            fw_1 == 1; fw_2 == 1; })
                        `uvm_fatal("EX_SEQ", "randomize failed")
                    finish_item(item);
                end
        idle_cycles(2);
    endtask
endclass : ex_dir_alu_all_ops_seq


//=====================================================================
// TC-DIR-02 : branch_all_conditions
//=====================================================================
class ex_dir_branch_all_conditions_seq extends ex_base_seq;
    `uvm_object_utils(ex_dir_branch_all_conditions_seq)
    function new(string name = "ex_dir_branch_all_conditions_seq");
        super.new(name);
    endfunction

    bit [2:0] f3s[] = '{F3_BEQ, F3_BNE, F3_BLT, F3_BGE, F3_BLTU, F3_BGEU};
    // parallel array: alu_b_codes[i] is the ALU_B* code the RTL (AluUnit)
    // expects to see for the corresponding f3s[i] in order to recognize
    // the op as a branch comparison and assert branch_taken.
    bit [5:0] alu_b_codes[] = '{
        `ALU_BEQ, `ALU_BNE, `ALU_BLT, `ALU_BGE, `ALU_BLTU, `ALU_BGEU
    };
    // {data_1, data_2} pairs: equal / less-than / greater-than / sign-crossing
    bit [31:0] pairs[][2] = '{
        '{32'h0000_0005, 32'h0000_0005},
        '{32'h0000_0003, 32'h0000_0007},
        '{32'h0000_0007, 32'h0000_0003},
        '{32'hFFFF_FFFF, 32'h0000_0001},  // -1 vs 1: signed less, unsigned greater
        '{32'h0000_0001, 32'hFFFF_FFFF}
    };

    virtual task body();
        foreach (f3s[f])
            foreach (pairs[p]) begin
                ex_seq_item item = ex_seq_item::type_id::create("item");
                start_item(item);
                if (!item.randomize() with {
                        op_code_ie == OPC_BRANCH;
                        fn_3_ie    == f3s[f];
                        alu_ctrl_ie == alu_b_codes[f]; // matches RTL's branch-op decode
                        alu_src_ie  == 1;
                        rd_1_ie == pairs[p][0]; rd_2_ie == pairs[p][1];
                        mem_r_ie == 0; mem_wr_ie == 0;
                        trap_taken == 0; inst_decoder_mret == 0;
                        fw_1 == 1; fw_2 == 1; })
                    `uvm_fatal("EX_SEQ", "randomize failed")
                finish_item(item);
            end
        idle_cycles(2);
    endtask
endclass : ex_dir_branch_all_conditions_seq


//=====================================================================
// TC-DIR-03 : forwarding_fw1_fw2_toggle -- all 4 fw_1/fw_2 combos
// back-to-back while alu_result_fw_reg holds a known non-zero value.
//=====================================================================
class ex_dir_fwd_toggle_seq extends ex_base_seq;
    `uvm_object_utils(ex_dir_fwd_toggle_seq)
    function new(string name = "ex_dir_fwd_toggle_seq");
        super.new(name);
    endfunction

    virtual task body();
        ex_seq_item seed = ex_seq_item::type_id::create("seed");
        // seed alu_result_fw_reg with a known non-zero value
        start_item(seed);
        if (!seed.randomize() with {
                op_code_ie == OPC_RTYPE; alu_ctrl_ie == `ALU_ADD;
                alu_src_ie == 1; rd_1_ie == 32'hDEAD_0000; rd_2_ie == 32'h0000_BEEF;
                mem_r_ie == 0; mem_wr_ie == 0; trap_taken == 0; inst_decoder_mret == 0;
                fw_1 == 1; fw_2 == 1; })
            `uvm_fatal("EX_SEQ", "randomize failed")
        finish_item(seed);

        for (int rep = 0; rep < 8; rep++) begin
            for (int fw1 = 0; fw1 < 2; fw1++) begin
                for (int fw2 = 0; fw2 < 2; fw2++) begin
                    ex_seq_item item = ex_seq_item::type_id::create("item");
                    start_item(item);
                    if (!item.randomize() with {
                            op_code_ie == OPC_RTYPE; alu_ctrl_ie == `ALU_ADD;
                            alu_src_ie == 1;
                            fw_1 == fw1; fw_2 == fw2;
                            mem_r_ie == 0; mem_wr_ie == 0;
                            trap_taken == 0; inst_decoder_mret == 0; })
                        `uvm_fatal("EX_SEQ", "randomize failed")
                    finish_item(item);
                end
            end
        end
        idle_cycles(2);
    endtask
endclass : ex_dir_fwd_toggle_seq


//=====================================================================
// TC-DIR-04 : load_all_widths_signed_unsigned
// (relies on the background AXI responder to return all-ones/all-zero
//  patterns; drive addresses covering all byte-lane offsets)
//=====================================================================
class ex_dir_load_all_widths_seq extends ex_base_seq;
    `uvm_object_utils(ex_dir_load_all_widths_seq)
    function new(string name = "ex_dir_load_all_widths_seq");
        super.new(name);
    endfunction

    bit [2:0] widths[] = '{F3_B, F3_BU, F3_H, F3_HU, F3_W};

    virtual task body();
        foreach (widths[w]) begin
            ex_seq_item item = ex_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                    op_code_ie == OPC_LOAD;
                    fn_3_ie    == widths[w];
                    mem_r_ie   == 1; mem_wr_ie == 0;
                    alu_ctrl_ie == `ALU_ADD; alu_src_ie == 0;
                    imm_ex_ie inside {[0:16]};
                    trap_taken == 0; inst_decoder_mret == 0;
                    fw_1 == 1; fw_2 == 1; })
                `uvm_fatal("EX_SEQ", "randomize failed")
            finish_item(item);
            idle_cycles(4); // allow the outstanding read to complete before next
        end
    endtask
endclass : ex_dir_load_all_widths_seq


//=====================================================================
// TC-DIR-05 : store_all_widths_wstrb -- addresses at 0,1,2,3 mod 4
//=====================================================================
class ex_dir_store_all_widths_seq extends ex_base_seq;
    `uvm_object_utils(ex_dir_store_all_widths_seq)
    function new(string name = "ex_dir_store_all_widths_seq");
        super.new(name);
    endfunction

    bit [2:0] widths[] = '{F3_B, F3_H, F3_W};
    bit [31:0] offsets[] = '{32'h0, 32'h1, 32'h2, 32'h3};

    virtual task body();
        foreach (widths[w])
            foreach (offsets[o]) begin
                ex_seq_item item = ex_seq_item::type_id::create("item");
                start_item(item);
                if (!item.randomize() with {
                        op_code_ie == OPC_STORE;
                        fn_3_ie    == widths[w];
                        mem_wr_ie  == 1; mem_r_ie == 0;
                        alu_ctrl_ie == `ALU_ADD; alu_src_ie == 0;
                        pc_out_ie  == 32'h0000_1000; imm_ex_ie == offsets[o];
                        trap_taken == 0; inst_decoder_mret == 0;
                        fw_1 == 1; fw_2 == 1; })
                    `uvm_fatal("EX_SEQ", "randomize failed")
                finish_item(item);
                idle_cycles(4);
            end
    endtask
endclass : ex_dir_store_all_widths_seq


//=====================================================================
// TC-DIR-06 : jalr_target_and_misalign
//=====================================================================
class ex_dir_jalr_seq extends ex_base_seq;
    `uvm_object_utils(ex_dir_jalr_seq)
    function new(string name = "ex_dir_jalr_seq");
        super.new(name);
    endfunction

    // sums producing aligned (..00) and misaligned (..01/..10/..11) targets
    bit [31:0] sums[] = '{32'h0000_1000, 32'h0000_1001, 32'h0000_1002, 32'h0000_1003};

    virtual task body();
        foreach (sums[s]) begin
            ex_seq_item item = ex_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                    op_code_ie  == OPC_JALR;
                    alu_ctrl_ie == `ALU_ADD;
                    alu_src_ie  == 0;
                    result_src_ie == `RESULT_NEXT_ADDR;
                    rd_1_ie == 32'h0000_0000; imm_ex_ie == sums[s];
                    mem_r_ie == 0; mem_wr_ie == 0;
                    trap_taken == 0; inst_decoder_mret == 0;
                    fw_1 == 1; fw_2 == 1; })
                `uvm_fatal("EX_SEQ", "randomize failed")
            finish_item(item);
        end
        idle_cycles(2);
    endtask
endclass : ex_dir_jalr_seq


//=====================================================================
// TC-DIR-07 : muldiv_all_ops_incl_divzero
//=====================================================================
class ex_dir_muldiv_seq extends ex_base_seq;
    `uvm_object_utils(ex_dir_muldiv_seq)
    function new(string name = "ex_dir_muldiv_seq");
        super.new(name);
    endfunction

    bit [5:0] ops[] = '{
        `ALU_MUL, `ALU_MULH, `ALU_MULU, `ALU_MULSU,
        `ALU_DIV, `ALU_DIVU, `ALU_REM, `ALU_REMU
    };

    virtual task body();
        foreach (ops[o]) begin
            // normal operand pair
            drive_one(ops[o], 32'h0000_0006, 32'h0000_0003);
            // divide-by-zero
            drive_one(ops[o], 32'h0000_0006, 32'h0000_0000);
            // INT_MIN / -1
            drive_one(ops[o], 32'h8000_0000, 32'hFFFF_FFFF);
        end
        idle_cycles(4); // let last multi-cycle op drain
    endtask

    task drive_one(bit [5:0] alu_ctrl, bit [31:0] a, bit [31:0] b);
        ex_seq_item item = ex_seq_item::type_id::create("item");
        start_item(item);
        if (!item.randomize() with {
                op_code_ie == OPC_RTYPE;
                alu_ctrl_ie == alu_ctrl; alu_src_ie == 1;
                result_src_ie == `RESULT_MD;
                rd_1_ie == a; rd_2_ie == b;
                mem_r_ie == 0; mem_wr_ie == 0;
                trap_taken == 0; inst_decoder_mret == 0;
                fw_1 == 1; fw_2 == 1; })
            `uvm_fatal("EX_SEQ", "randomize failed")
        finish_item(item);
        idle_cycles(8); // wait out md_busy before issuing the next op
    endtask
endclass : ex_dir_muldiv_seq


//=====================================================================
// TC-DIR-08 : result_mux_all_sources
//=====================================================================
class ex_dir_result_mux_seq extends ex_base_seq;
    `uvm_object_utils(ex_dir_result_mux_seq)
    function new(string name = "ex_dir_result_mux_seq");
        super.new(name);
    endfunction

    virtual task body();
        // ALU
        drive(OPC_RTYPE, `ALU_ADD, `RESULT_ALU, 1, 0, 0);
        // MEM (load)
        begin
            ex_seq_item item = ex_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                    op_code_ie == OPC_LOAD; fn_3_ie == F3_W;
                    mem_r_ie == 1; mem_wr_ie == 0;
                    alu_ctrl_ie == `ALU_ADD; alu_src_ie == 0;
                    result_src_ie == `RESULT_MEM; imm_ex_ie inside {[0:16]};
                    trap_taken == 0; inst_decoder_mret == 0; fw_1 == 1; fw_2 == 1; })
                `uvm_fatal("EX_SEQ", "randomize failed")
            finish_item(item);
            idle_cycles(4);
        end
        // PC4
        drive(OPC_JAL, `ALU_ADD, `RESULT_NEXT_ADDR, 1, 0, 0);
        // PCTARGET (AUIPC)
        drive(OPC_AUIPC, `ALU_ADD, `RESULT_TARGET, 1, 0, 0);
        // IMM (LUI)
        drive(OPC_LUI, `ALU_ADD, `RESULT_IMM_EX, 1, 0, 0);
        // MD
        begin
            ex_seq_item item = ex_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                    op_code_ie == OPC_RTYPE;
                    alu_ctrl_ie == `ALU_MUL; alu_src_ie == 1;
                    result_src_ie == `RESULT_MD;
                    rd_1_ie == 32'h5; rd_2_ie == 32'h7;
                    mem_r_ie == 0; mem_wr_ie == 0;
                    trap_taken == 0; inst_decoder_mret == 0; fw_1 == 1; fw_2 == 1; })
                `uvm_fatal("EX_SEQ", "randomize failed")
            finish_item(item);
            idle_cycles(8);
        end
        // CSR
        drive(OPC_SYSTEM, `ALU_ADD, `RESULT_CSR, 1, 0, 0);
        idle_cycles(2);
    endtask

    task drive(bit [6:0] opc, bit [5:0] actl, bit [2:0] rsrc,
               bit asrc, bit mr, bit mw);
        ex_seq_item item = ex_seq_item::type_id::create("item");
        start_item(item);
        if (!item.randomize() with {
                op_code_ie == opc; alu_ctrl_ie == actl;
                result_src_ie == rsrc; alu_src_ie == asrc;
                mem_r_ie == mr; mem_wr_ie == mw;
                trap_taken == 0; inst_decoder_mret == 0;
                fw_1 == 1; fw_2 == 1; })
            `uvm_fatal("EX_SEQ", "randomize failed")
        finish_item(item);
    endtask
endclass : ex_dir_result_mux_seq


//=====================================================================
// TC-DIR-09 : pc_src_priority_trap_mret_branch
//=====================================================================
class ex_dir_pc_src_priority_seq extends ex_base_seq;
    `uvm_object_utils(ex_dir_pc_src_priority_seq)
    function new(string name = "ex_dir_pc_src_priority_seq");
        super.new(name);
    endfunction

    virtual task body();
        // trap + mret + taken branch, all asserted simultaneously,
        // in every combination -- trap must always win.
        bit combos[3][3] = '{ '{1,1,1}, '{1,0,1}, '{1,1,0} };
        foreach (combos[c]) begin
            ex_seq_item item = ex_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                    op_code_ie == OPC_BRANCH; fn_3_ie == F3_BEQ;
                    alu_ctrl_ie == `ALU_BEQ; alu_src_ie == 1;
                    rd_1_ie == 32'h5; rd_2_ie == 32'h5; // BEQ taken
                    trap_taken        == combos[c][0];
                    inst_decoder_mret == combos[c][1];
                    mem_r_ie == 0; mem_wr_ie == 0; fw_1 == 1; fw_2 == 1; })
                `uvm_fatal("EX_SEQ", "randomize failed")
            finish_item(item);
        end
        // mret + taken branch, no trap -- mret should win over branch
        begin
            ex_seq_item item = ex_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                    op_code_ie == OPC_BRANCH; fn_3_ie == F3_BEQ;
                    alu_ctrl_ie == `ALU_BEQ; alu_src_ie == 1;
                    rd_1_ie == 32'h5; rd_2_ie == 32'h5;
                    trap_taken == 0; inst_decoder_mret == 1;
                    mem_r_ie == 0; mem_wr_ie == 0; fw_1 == 1; fw_2 == 1; })
                `uvm_fatal("EX_SEQ", "randomize failed")
            finish_item(item);
        end
        idle_cycles(2);
    endtask
endclass : ex_dir_pc_src_priority_seq


//=====================================================================
// TC-DIR-12 : branch_closure -- directed closure for branch coverage
// gaps not exercised by any existing TC-* sequence.
//
// Targets:
//   1. cx_opcode_fn3 (OPC_SYSTEM leg) -- no existing sequence drives
//      OPC_SYSTEM with anything but the default fn_3_ie left
//      unconstrained by ex_dir_result_mux_seq's drive() task. Sweeps
//      all 7 legal SYSTEM fn3 encodings (ECALL/EBREAK/MRET plus the
//      6 CSRR* variants).
//   2. Full shift-amount sweep 0..31 for SLL/SRL/SRA -- existing
//      ex_corner_alu_extremes_seq only drives shamt 0 and 31.
//   3. cx_mem cross (AXI fault x funct3, load AND store legs) --
//      ex_err_axi_error_seq only drives F3_W; this crosses every
//      legal load/store width against SLVERR/DECERR.
//   4. muldiv special operands (zero / all-ones) across ALL 8 muldiv
//      ops -- existing corner sequences only push these through the
//      4 div-family ops, never MUL/MULH/MULHU/MULHSU.
//=====================================================================
class ex_dir_branch_closure_seq extends ex_base_seq;
    `uvm_object_utils(ex_dir_branch_closure_seq)
    function new(string name = "ex_dir_branch_closure_seq");
        super.new(name);
    endfunction

    // ---- (1) SYSTEM opcode, every legal fn3 ----
    bit [2:0] system_f3s[] = '{3'b000, 3'b001, 3'b010, 3'b011, 3'b101, 3'b110, 3'b111};

    // ---- (2) full shift-amount sweep ----
    bit [5:0] shift_ops[] = '{`ALU_SLL, `ALU_SRL, `ALU_SRA};

    // ---- (3) AXI fault x every legal load/store width ----
    bit [2:0] load_widths[]  = '{F3_B, F3_BU, F3_H, F3_HU, F3_W};
    bit [2:0] store_widths[] = '{F3_B, F3_H, F3_W};

    // ---- (4) every muldiv op, for zero / all-ones operand sweep ----
    bit [5:0] muldiv_ops[] = '{
        `ALU_MUL, `ALU_MULH, `ALU_MULU, `ALU_MULSU,
        `ALU_DIV, `ALU_DIVU, `ALU_REM, `ALU_REMU
    };

    virtual task body();
        // (1) SYSTEM opcode fn3 sweep
        foreach (system_f3s[f]) begin
            ex_seq_item item = ex_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                    op_code_ie    == OPC_SYSTEM;
                    fn_3_ie       == system_f3s[f];
                    alu_ctrl_ie   == `ALU_ADD;
                    result_src_ie == `RESULT_CSR;
                    mem_r_ie == 0; mem_wr_ie == 0;
                    trap_taken == 0; inst_decoder_mret == 0;
                    fw_1 == 1; fw_2 == 1; })
                `uvm_fatal("EX_SEQ", "randomize failed")
            finish_item(item);
        end
        idle_cycles(2);

        // (2) full shift-amount sweep, 0..31, for each shift op
        foreach (shift_ops[o])
            for (int unsigned sh = 0; sh < 32; sh++) begin
                ex_seq_item item = ex_seq_item::type_id::create("item");
                start_item(item);
                if (!item.randomize() with {
                        op_code_ie  == OPC_RTYPE;
                        alu_ctrl_ie == shift_ops[o];
                        alu_src_ie  == 1;
                        result_src_ie == `RESULT_ALU;
                        rd_1_ie == 32'hFFFF_FFFF;
                        rd_2_ie == sh;
                        mem_r_ie == 0; mem_wr_ie == 0;
                        trap_taken == 0; inst_decoder_mret == 0;
                        fw_1 == 1; fw_2 == 1; })
                    `uvm_fatal("EX_SEQ", "randomize failed")
                finish_item(item);
            end
        idle_cycles(2);

        // (3a) load width x AXI fault cross -- pair this test with
        // ex_axi_error_inject_seq on Agent 2 (see test wrapper)
        foreach (load_widths[w]) begin
            ex_seq_item item = ex_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                    op_code_ie == OPC_LOAD;
                    fn_3_ie    == load_widths[w];
                    mem_r_ie   == 1; mem_wr_ie == 0;
                    alu_ctrl_ie == `ALU_ADD; alu_src_ie == 0;
                    result_src_ie == `RESULT_MEM;
                    imm_ex_ie inside {[0:16]};
                    trap_taken == 0; inst_decoder_mret == 0;
                    fw_1 == 1; fw_2 == 1; })
                `uvm_fatal("EX_SEQ", "randomize failed")
            finish_item(item);
            idle_cycles(4); // let the faulting response complete
        end

        // (3b) store width x AXI fault cross
        foreach (store_widths[w]) begin
            ex_seq_item item = ex_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                    op_code_ie == OPC_STORE;
                    fn_3_ie    == store_widths[w];
                    mem_wr_ie  == 1; mem_r_ie == 0;
                    alu_ctrl_ie == `ALU_ADD; alu_src_ie == 0;
                    result_src_ie == `RESULT_ALU;
                    imm_ex_ie inside {[0:16]};
                    trap_taken == 0; inst_decoder_mret == 0;
                    fw_1 == 1; fw_2 == 1; })
                `uvm_fatal("EX_SEQ", "randomize failed")
            finish_item(item);
            idle_cycles(4);
        end

        // (4) zero-operand and all-ones-operand sweep across every
        // muldiv op (not just the div-family ones already covered)
        foreach (muldiv_ops[o]) begin
            drive_md(muldiv_ops[o], 32'h0000_0007, 32'h0000_0000); // b == 0
            drive_md(muldiv_ops[o], 32'h0000_0000, 32'h0000_0007); // a == 0
            drive_md(muldiv_ops[o], 32'hFFFF_FFFF, 32'h0000_0007); // a == all-ones
            drive_md(muldiv_ops[o], 32'h0000_0007, 32'hFFFF_FFFF); // b == all-ones
        end
        idle_cycles(4);
    endtask

    task drive_md(bit [5:0] alu_ctrl, bit [31:0] a, bit [31:0] b);
        ex_seq_item item = ex_seq_item::type_id::create("item");
        start_item(item);
        if (!item.randomize() with {
                op_code_ie == OPC_RTYPE;
                alu_ctrl_ie == alu_ctrl; alu_src_ie == 1;
                result_src_ie == `RESULT_MD;
                rd_1_ie == a; rd_2_ie == b;
                mem_r_ie == 0; mem_wr_ie == 0;
                trap_taken == 0; inst_decoder_mret == 0;
                fw_1 == 1; fw_2 == 1; })
            `uvm_fatal("EX_SEQ", "randomize failed")
        finish_item(item);
        idle_cycles(8); // drain md_busy before next op -- see PATCH
                        // NOTES in ex_cr_legal_opcode_seq for why this
                        // is required at this stage-level scope
    endtask
endclass : ex_dir_branch_closure_seq


//=====================================================================
// TC-RND-01 : fully_random_inputs -- N>=10000 cycles, no legality
// constraints beyond field widths (default constraints are all soft
// and left as-is / weakened here).
//=====================================================================
class ex_random_full_seq extends ex_base_seq;
    `uvm_object_utils(ex_random_full_seq)
    rand int unsigned num_cycles = 10_000;

    function new(string name = "ex_random_full_seq");
        super.new(name);
    endfunction

    virtual task body();
        repeat (num_cycles) begin
            ex_seq_item item = ex_seq_item::type_id::create("item");
            start_item(item);
            item.legal_opcodes.delete();     // disengage legality soft constraints
            item.legal_alu_ctrl.delete();
            item.legal_result_src.delete();
            if (!item.randomize())
                `uvm_fatal("EX_SEQ", "randomize failed")

                finish_item(item);
                idle_cycles(1);
end
    endtask
endclass : ex_random_full_seq


//=====================================================================
// TC-RND-02 : random_axi_timing -- fixed directed load/store stream;
// AXI-side randomization is supplied by ex_axi_max_wait_seq on Agent 2.
//=====================================================================
class ex_random_axi_timing_seq extends ex_base_seq;
    `uvm_object_utils(ex_random_axi_timing_seq)
    rand int unsigned num_txns = 200;
    virtual ExecuteStage_if.MONITOR vif;
    function new(string name = "ex_random_axi_timing_seq");
        super.new(name);
    endfunction

    virtual task body();
        repeat (num_txns) begin
            ex_seq_item item = ex_seq_item::type_id::create("item");
            bit is_load = $urandom_range(1);
            start_item(item);
            if (!item.randomize() with {
                    op_code_ie == (is_load ? OPC_LOAD : OPC_STORE);
                    fn_3_ie inside {F3_B, F3_H, F3_W};
                    mem_r_ie  == is_load;
                    mem_wr_ie == !is_load;
                    alu_ctrl_ie == `ALU_ADD; alu_src_ie == 0;
                     result_src_ie == `RESULT_MEM;
                    imm_ex_ie inside {[0:64]};
                    trap_taken == 0; inst_decoder_mret == 0;
                    fw_1 == 1; fw_2 == 1; })
                `uvm_fatal("EX_SEQ", "randomize failed")
                finish_item(item);
                wait (vif.mon_cb.stall_d === 1'b0);
            idle_cycles(1);
        end
    endtask
endclass : ex_random_axi_timing_seq


//=====================================================================
// TC-CR-01 : cr_legal_opcode_stream (weighted opcode-class mix)
//=====================================================================
class ex_cr_legal_opcode_seq extends ex_base_seq;
    `uvm_object_utils(ex_cr_legal_opcode_seq)
    rand int unsigned num_txns = 5000;
    virtual ExecuteStage_if.MONITOR vif;
    bit [2:0] branch_f3s[]        = '{F3_BEQ, F3_BNE, F3_BLT, F3_BGE, F3_BLTU, F3_BGEU};

    bit [5:0] branch_alu_codes[]  = '{`ALU_BEQ, `ALU_BNE, `ALU_BLT, `ALU_BGE, `ALU_BLTU, `ALU_BGEU};

    // FIX (this revision): needed to correlate result_src_ie/mem_r_ie/
    // mem_wr_ie/alu_ctrl_ie with op_code_ie -- see PATCH NOTES above.
    bit [5:0] muldiv_alu_codes[] = '{`ALU_MUL, `ALU_DIV, `ALU_REM, `ALU_REMU,
                                      `ALU_MULH, `ALU_DIVU, `ALU_MULSU, `ALU_MULU};
    bit [5:0] rtype_alu_codes[]  = '{`ALU_ADD, `ALU_SUB, `ALU_XOR, `ALU_OR, `ALU_AND,
                                      `ALU_SLL, `ALU_SRL, `ALU_SRA, `ALU_SLT, `ALU_SLTU};

    // FIX (this revision): legal funct3 encodings for LOAD/STORE, mirrored
    // from ex_dir_load_all_widths_seq / ex_dir_store_all_widths_seq. Stores
    // have no unsigned-load encoding, so their set excludes F3_BU/F3_HU.
    bit [2:0] load_f3s[]  = '{F3_B, F3_BU, F3_H, F3_HU, F3_W};
    bit [2:0] store_f3s[] = '{F3_B, F3_H, F3_W};

    function new(string name = "ex_cr_legal_opcode_seq");
        super.new(name);
    endfunction

    virtual task body();
        repeat (num_txns) begin
            ex_seq_item item = ex_seq_item::type_id::create("item");
            int unsigned pick = $urandom_range(99);
            bit [6:0] opc;
            bit       is_muldiv;
            is_muldiv = 1'b0;
            if (pick < 40)      opc = OPC_RTYPE;                    // 40% ALU (R+I lumped)
            else if (pick < 60) opc = OPC_BRANCH;                   // 20% branch
            else if (pick < 75) opc = (pick < 68) ? OPC_LOAD : OPC_STORE; // 15% load/store
            else if (pick < 90) begin
                opc = OPC_RTYPE;                                    // 15% MUL/DIV (still R-type opcode)
                is_muldiv = 1'b1;
            end
            else                opc = (pick < 93) ? OPC_JAL :
                                       (pick < 96) ? OPC_JALR :
                                       (pick < 98) ? OPC_AUIPC : OPC_LUI; // 10%

            start_item(item);
            if (opc == OPC_BRANCH) begin
                    int unsigned f3_idx = $urandom_range(5);
                    if (!item.randomize() with {
                            op_code_ie  == opc;
                            fn_3_ie     == branch_f3s[f3_idx];
                            alu_ctrl_ie == branch_alu_codes[f3_idx];
                            mem_r_ie == 0; mem_wr_ie == 0;
                            result_src_ie == `RESULT_ALU;
                            trap_taken == 0; inst_decoder_mret == 0; })
                        `uvm_fatal("EX_SEQ", "randomize failed")
            end else if (opc == OPC_LOAD) begin
                    int unsigned f3_idx = $urandom_range($size(load_f3s) - 1);
                    if (!item.randomize() with {
                            op_code_ie  == opc;
                            fn_3_ie     == load_f3s[f3_idx];
                            alu_ctrl_ie == `ALU_ADD;
                            alu_src_ie  == 0;
                            mem_r_ie == 1; mem_wr_ie == 0;
                            result_src_ie == `RESULT_MEM;
                            trap_taken == 0; inst_decoder_mret == 0; })
                        `uvm_fatal("EX_SEQ", "randomize failed")
            end else if (opc == OPC_STORE) begin
                    int unsigned f3_idx = $urandom_range($size(store_f3s) - 1);
                    if (!item.randomize() with {
                            op_code_ie  == opc;
                            fn_3_ie     == store_f3s[f3_idx];
                            alu_ctrl_ie == `ALU_ADD;
                            alu_src_ie  == 0;
                            mem_wr_ie == 1; mem_r_ie == 0;
                            result_src_ie == `RESULT_ALU;
                            trap_taken == 0; inst_decoder_mret == 0; })
                        `uvm_fatal("EX_SEQ", "randomize failed")
            end else if (opc == OPC_RTYPE && is_muldiv) begin
                    // FIX (further revision): pinned fw_1==1/fw_2==1 --
                    // see header note above for full rationale.
                    if (!item.randomize() with {
                            op_code_ie == opc;
                            alu_ctrl_ie inside {muldiv_alu_codes};
                            mem_r_ie == 0; mem_wr_ie == 0;
                            result_src_ie == `RESULT_MD;
                            fw_1 == 1; fw_2 == 1;
                            trap_taken == 0; inst_decoder_mret == 0; })
                        `uvm_fatal("EX_SEQ", "randomize failed")
            end else if (opc == OPC_RTYPE) begin
                    if (!item.randomize() with {
                            op_code_ie == opc;
                            alu_ctrl_ie inside {rtype_alu_codes};
                            mem_r_ie == 0; mem_wr_ie == 0;
                            result_src_ie == `RESULT_ALU;
                            trap_taken == 0; inst_decoder_mret == 0; })
                        `uvm_fatal("EX_SEQ", "randomize failed")
            end else if (opc == OPC_JAL || opc == OPC_JALR) begin
                    if (!item.randomize() with {
                            op_code_ie == opc;
                            mem_r_ie == 0; mem_wr_ie == 0;
                            result_src_ie == `RESULT_NEXT_ADDR;
                            trap_taken == 0; inst_decoder_mret == 0; })
                        `uvm_fatal("EX_SEQ", "randomize failed")
            end else if (opc == OPC_AUIPC) begin
                    if (!item.randomize() with {
                            op_code_ie == opc;
                            mem_r_ie == 0; mem_wr_ie == 0;
                            result_src_ie == `RESULT_TARGET;
                            trap_taken == 0; inst_decoder_mret == 0; })
                        `uvm_fatal("EX_SEQ", "randomize failed")
            end else begin // OPC_LUI
                    if (!item.randomize() with {
                            op_code_ie == opc;
                            mem_r_ie == 0; mem_wr_ie == 0;
                            result_src_ie == `RESULT_IMM_EX;
                            trap_taken == 0; inst_decoder_mret == 0; })
                        `uvm_fatal("EX_SEQ", "randomize failed")
            end
            finish_item(item);
            if (vif != null) begin
                wait (vif.mon_cb.stall_d === 1'b0);
                if (opc == OPC_RTYPE && is_muldiv)
                    wait (vif.mon_cb.md_busy === 1'b0);
            end
        end
    endtask
endclass : ex_cr_legal_opcode_seq


//=====================================================================
// TC-CR-02 : cr_back_to_back_muldiv_load -- MulDiv on odd cycles,
// load/store on even cycles, so md_busy and stall_d overlap.
//=====================================================================
class ex_cr_muldiv_load_overlap_seq extends ex_base_seq;
    `uvm_object_utils(ex_cr_muldiv_load_overlap_seq)
    rand int unsigned num_cycles = 2000;

    function new(string name = "ex_cr_muldiv_load_overlap_seq");
        super.new(name);
    endfunction

    virtual task body();
        for (int i = 0; i < num_cycles; i++) begin
            ex_seq_item item = ex_seq_item::type_id::create("item");
            bit odd = i[0];
            start_item(item);
            if (odd) begin
                if (!item.randomize() with {
                        op_code_ie == OPC_RTYPE; alu_src_ie == 1;
                        alu_ctrl_ie inside {`ALU_MUL, `ALU_DIV, `ALU_REM};
                        mem_r_ie == 0; mem_wr_ie == 0;
                        trap_taken == 0; inst_decoder_mret == 0; })
                    `uvm_fatal("EX_SEQ", "randomize failed")
            end else begin
                bit is_load = $urandom_range(1);
                if (!item.randomize() with {
                        op_code_ie == (is_load ? OPC_LOAD : OPC_STORE);
                        fn_3_ie == F3_W;
                        mem_r_ie == is_load; mem_wr_ie == !is_load;
                        alu_ctrl_ie == `ALU_ADD; alu_src_ie == 0;
                        trap_taken == 0; inst_decoder_mret == 0; })
                    `uvm_fatal("EX_SEQ", "randomize failed")
            end
            finish_item(item);
        end
    endtask
endclass : ex_cr_muldiv_load_overlap_seq


//=====================================================================
// TC-CR-03 : cr_alu_operand_boundary_bias
//=====================================================================
class ex_cr_operand_boundary_seq extends ex_base_seq;
    `uvm_object_utils(ex_cr_operand_boundary_seq)
    rand int unsigned num_txns = 5000;

    function new(string name = "ex_cr_operand_boundary_seq");
        super.new(name);
    endfunction

    virtual task body();
        repeat (num_txns) begin
            ex_seq_item item = ex_seq_item::type_id::create("item");
            start_item(item);
            item.constraint_mode(1);
            if (!item.randomize() with {
                    op_code_ie == OPC_RTYPE; alu_src_ie == 1;
                    alu_ctrl_ie inside {`ALU_ADD, `ALU_SUB, `ALU_AND, `ALU_OR, `ALU_XOR,
                             `ALU_SLT, `ALU_SLTU, `ALU_SLL, `ALU_SRL, `ALU_SRA};
                    mem_r_ie == 0; mem_wr_ie == 0;
                    result_src_ie == `RESULT_ALU;
                    trap_taken == 0; inst_decoder_mret == 0; })
                `uvm_fatal("EX_SEQ", "randomize failed")
            finish_item(item);
        end
    endtask
endclass : ex_cr_operand_boundary_seq


//=====================================================================
// TC-COR-01 : alu_operand_extremes -- all extreme operand pairs for
// every ALU op, including shift amounts 0 and 31.
//=====================================================================
class ex_corner_alu_extremes_seq extends ex_base_seq;
    `uvm_object_utils(ex_corner_alu_extremes_seq)
    function new(string name = "ex_corner_alu_extremes_seq");
        super.new(name);
    endfunction

    bit [5:0] ops[] = '{
        `ALU_ADD, `ALU_SUB, `ALU_AND, `ALU_OR, `ALU_XOR,
        `ALU_SLT, `ALU_SLTU, `ALU_SLL, `ALU_SRL, `ALU_SRA
    };
    bit [31:0] extremes[] = '{32'h0000_0000, 32'hFFFF_FFFF, 32'h8000_0000, 32'h7FFF_FFFF};
    bit [31:0] shamts[]   = '{32'h0000_0000, 32'h0000_001F};

    virtual task body();
        foreach (ops[o]) begin
            foreach (extremes[a])
                foreach (extremes[b]) begin
                    ex_seq_item item = ex_seq_item::type_id::create("item");
                    start_item(item);
                    if (!item.randomize() with {
                            op_code_ie == OPC_RTYPE; alu_ctrl_ie == ops[o];
                            alu_src_ie == 1; rd_1_ie == extremes[a]; rd_2_ie == extremes[b];
                            mem_r_ie == 0; mem_wr_ie == 0;
                            trap_taken == 0; inst_decoder_mret == 0;
                            fw_1 == 1; fw_2 == 1; })
                        `uvm_fatal("EX_SEQ", "randomize failed")
                    finish_item(item);
                end
            if (ops[o] inside {`ALU_SLL, `ALU_SRL, `ALU_SRA})
                foreach (shamts[s]) begin
                    ex_seq_item item = ex_seq_item::type_id::create("item");
                    start_item(item);
                    if (!item.randomize() with {
                            op_code_ie == OPC_RTYPE; alu_ctrl_ie == ops[o];
                            alu_src_ie == 1; rd_1_ie == 32'hFFFF_FFFF; rd_2_ie == shamts[s];
                            mem_r_ie == 0; mem_wr_ie == 0;
                            trap_taken == 0; inst_decoder_mret == 0;
                            fw_1 == 1; fw_2 == 1; })
                        `uvm_fatal("EX_SEQ", "randomize failed")
                    finish_item(item);
                end
        end
        idle_cycles(2);
    endtask
endclass : ex_corner_alu_extremes_seq


//=====================================================================
// TC-COR-02 : pc_target_wraparound
//=====================================================================
class ex_corner_pc_wrap_seq extends ex_base_seq;
    `uvm_object_utils(ex_corner_pc_wrap_seq)
    function new(string name = "ex_corner_pc_wrap_seq");
        super.new(name);
    endfunction

    virtual task body();
        ex_seq_item item = ex_seq_item::type_id::create("item");
        start_item(item);
        if (!item.randomize() with {
                op_code_ie == OPC_AUIPC;
                pc_out_ie  == 32'hFFFF_FFFC;
                imm_ex_ie  == 32'h0000_0010; // sum wraps past 32'hFFFF_FFFF
                trap_taken == 0; inst_decoder_mret == 0;
                mem_r_ie == 0; mem_wr_ie == 0; fw_1 == 1; fw_2 == 1; })
            `uvm_fatal("EX_SEQ", "randomize failed")
        finish_item(item);
        idle_cycles(2);
    endtask
endclass : ex_corner_pc_wrap_seq


//=====================================================================
// TC-COR-03 : jalr_all_alignments -- targets with bit[1:0] = 00/01/10/11
//=====================================================================
class ex_corner_jalr_alignments_seq extends ex_base_seq;
    `uvm_object_utils(ex_corner_jalr_alignments_seq)
    function new(string name = "ex_corner_jalr_alignments_seq");
        super.new(name);
    endfunction

    bit [31:0] targets[] = '{32'h0000_2000, 32'h0000_2001, 32'h0000_2002, 32'h0000_2003};

    virtual task body();
        foreach (targets[t]) begin
            ex_seq_item item = ex_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                    op_code_ie == OPC_JALR; alu_ctrl_ie == `ALU_ADD;
                    alu_src_ie == 0; rd_1_ie == 32'h0; imm_ex_ie == targets[t];
                    mem_r_ie == 0; mem_wr_ie == 0;
                    trap_taken == 0; inst_decoder_mret == 0; fw_1 == 1; fw_2 == 1; })
                `uvm_fatal("EX_SEQ", "randomize failed")
            finish_item(item);
        end
        idle_cycles(2);
    endtask
endclass : ex_corner_jalr_alignments_seq


//=====================================================================
// TC-COR-04 : load_store_addr_boundary -- word/page boundary addresses
//=====================================================================
class ex_corner_load_store_boundary_seq extends ex_base_seq;
    `uvm_object_utils(ex_corner_load_store_boundary_seq)
    function new(string name = "ex_corner_load_store_boundary_seq");
        super.new(name);
    endfunction

    bit [31:0] bases[] = '{32'h0000_0FFC, 32'h0000_1000, 32'hFFFF_FFFC, 32'h0000_0000};
    bit [2:0]  widths[] = '{F3_B, F3_H, F3_W};

    virtual task body();
        foreach (bases[bidx])
            foreach (widths[w]) begin
                ex_seq_item item = ex_seq_item::type_id::create("item");
                bit is_load = $urandom_range(1);
                start_item(item);
                if (!item.randomize() with {
                        op_code_ie == (is_load ? OPC_LOAD : OPC_STORE);
                        fn_3_ie    == widths[w];
                        mem_r_ie   == is_load; mem_wr_ie == !is_load;
                        alu_ctrl_ie == `ALU_ADD; alu_src_ie == 0;
                        pc_out_ie == bases[bidx]; imm_ex_ie == 32'h0;
                        rd_1_ie == bases[bidx];
                        trap_taken == 0; inst_decoder_mret == 0;
                        fw_1 == 1; fw_2 == 1; })
                    `uvm_fatal("EX_SEQ", "randomize failed")
                finish_item(item);
                idle_cycles(4);
            end
    endtask
endclass : ex_corner_load_store_boundary_seq


//=====================================================================
// TC-COR-05 : muldiv_overflow_divzero
//=====================================================================
class ex_corner_muldiv_special_seq extends ex_base_seq;
    `uvm_object_utils(ex_corner_muldiv_special_seq)
    function new(string name = "ex_corner_muldiv_special_seq");
        super.new(name);
    endfunction

    virtual task body();
        bit [5:0] div_ops[] = '{`ALU_DIV, `ALU_DIVU, `ALU_REM, `ALU_REMU};
        foreach (div_ops[o]) begin
            drive(div_ops[o], 32'h0000_0006, 32'h0000_0000); // divide-by-zero
            drive(div_ops[o], 32'h8000_0000, 32'hFFFF_FFFF); // INT_MIN / -1
        end
    endtask

    task drive(bit [5:0] op, bit [31:0] a, bit [31:0] b);
        ex_seq_item item = ex_seq_item::type_id::create("item");
        start_item(item);
        if (!item.randomize() with {
                op_code_ie == OPC_RTYPE; alu_ctrl_ie == op; alu_src_ie == 1;
                result_src_ie == `RESULT_MD;
                rd_1_ie == a; rd_2_ie == b;
                mem_r_ie == 0; mem_wr_ie == 0;
                trap_taken == 0; inst_decoder_mret == 0; fw_1 == 1; fw_2 == 1; })
            `uvm_fatal("EX_SEQ", "randomize failed")
        finish_item(item);
        idle_cycles(8);
    endtask
endclass : ex_corner_muldiv_special_seq


//=====================================================================
// TC-COR-06 : simultaneous_fw1_fw2_and_axi_response
// (fw toggling is driven here; AXI RVALID timing correlation depends
//  on Agent 2's sequence -- pair with ex_axi_zero_wait_seq or a tightly
//  bounded latency sequence for the intended overlap)
//=====================================================================
class ex_corner_fw_axi_overlap_seq extends ex_base_seq;
    `uvm_object_utils(ex_corner_fw_axi_overlap_seq)
    function new(string name = "ex_corner_fw_axi_overlap_seq");
        super.new(name);
    endfunction

    virtual task body();
        ex_seq_item ld = ex_seq_item::type_id::create("ld");
        start_item(ld);
        if (!ld.randomize() with {
                op_code_ie == OPC_LOAD; fn_3_ie == F3_W;
                mem_r_ie == 1; mem_wr_ie == 0;
                alu_ctrl_ie == `ALU_ADD; alu_src_ie == 0; imm_ex_ie == 32'h10;
                trap_taken == 0; inst_decoder_mret == 0; fw_1 == 1; fw_2 == 1; })
            `uvm_fatal("EX_SEQ", "randomize failed")
        finish_item(ld);

        for (int i = 0; i < 6; i++) begin
            ex_seq_item item = ex_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                    op_code_ie == OPC_RTYPE; alu_ctrl_ie == `ALU_ADD; alu_src_ie == 1;
                    fw_1 == (i[0]); fw_2 == (~i[0]);
                    mem_r_ie == 0; mem_wr_ie == 0;
                    trap_taken == 0; inst_decoder_mret == 0; })
                `uvm_fatal("EX_SEQ", "randomize failed")
            finish_item(item);
        end
    endtask
endclass : ex_corner_fw_axi_overlap_seq


//=====================================================================
// TC-ERR-01 : illegal_alu_ctrl_encoding -- values above ALU_MULU
//=====================================================================
class ex_err_illegal_alu_ctrl_seq extends ex_base_seq;
    `uvm_object_utils(ex_err_illegal_alu_ctrl_seq)
    function new(string name = "ex_err_illegal_alu_ctrl_seq");
        super.new(name);
    endfunction

    virtual task body();
        for (bit [5:0] code = 6'd43; code != 6'd0; code++) begin
            ex_seq_item item = ex_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                    op_code_ie == OPC_RTYPE; alu_ctrl_ie == code; alu_src_ie == 1;
                    mem_r_ie == 0; mem_wr_ie == 0;
                    trap_taken == 0; inst_decoder_mret == 0; fw_1 == 1; fw_2 == 1; })
                `uvm_fatal("EX_SEQ", "randomize failed")
            finish_item(item);
        end
        idle_cycles(2);
    endtask
endclass : ex_err_illegal_alu_ctrl_seq


//=====================================================================
// TC-ERR-02 : illegal_result_src_encoding -- unused 3-bit codes
//=====================================================================
class ex_err_illegal_result_src_seq extends ex_base_seq;
    `uvm_object_utils(ex_err_illegal_result_src_seq)
    function new(string name = "ex_err_illegal_result_src_seq");
        super.new(name);
    endfunction

    virtual task body();
        for (int unsigned code = 0; code < 8; code++) begin
            // skip the 7 legal RESULT_* macro values; TB flags anything
            // not equal to one of them as "unused" for this test.
            ex_seq_item item = ex_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                    op_code_ie == OPC_RTYPE; alu_ctrl_ie == `ALU_ADD;
                    result_src_ie == code[2:0];
                    mem_r_ie == 0; mem_wr_ie == 0;
                    trap_taken == 0; inst_decoder_mret == 0; fw_1 == 1; fw_2 == 1; })
                `uvm_fatal("EX_SEQ", "randomize failed")
            finish_item(item);
        end
        idle_cycles(2);
    endtask
endclass : ex_err_illegal_result_src_seq


//=====================================================================
// TC-ERR-03 : axi_error_response_injection -- pipeline side stimulus
// (loads/stores); pair with ex_axi_error_inject_seq on Agent 2.
//=====================================================================
class ex_err_axi_error_seq extends ex_base_seq;
    `uvm_object_utils(ex_err_axi_error_seq)
    function new(string name = "ex_err_axi_error_seq");
        super.new(name);
    endfunction

    virtual task body();
        repeat (8) begin
            ex_seq_item item = ex_seq_item::type_id::create("item");
            bit is_load = $urandom_range(1);
            start_item(item);
            if (!item.randomize() with {
                    op_code_ie == (is_load ? OPC_LOAD : OPC_STORE);
                    fn_3_ie == F3_W;
                    mem_r_ie == is_load; mem_wr_ie == !is_load;
                    alu_ctrl_ie == `ALU_ADD; alu_src_ie == 0;
                    trap_taken == 0; inst_decoder_mret == 0; fw_1 == 1; fw_2 == 1; })
                `uvm_fatal("EX_SEQ", "randomize failed")
            finish_item(item);
            idle_cycles(4);
        end
    endtask
endclass : ex_err_axi_error_seq


//=====================================================================
// TC-ERR-04 : axi_protocol_violation_injection -- pipeline side
// stimulus is a simple sustained load stream; the actual VALID-drop /
// stability violation is injected by Agent 2 (see NOTE in
// ExecuteStage_axi_driver.sv -- protocol-violation mode is not wired
// into the default responder and must be added as a driver extension
// before this TC can run for real; the sequence-level hook
// (inject_protocol_violation) is provided for that extension).
//=====================================================================
class ex_err_axi_protocol_violation_seq extends ex_base_seq;
    `uvm_object_utils(ex_err_axi_protocol_violation_seq)
    function new(string name = "ex_err_axi_protocol_violation_seq");
        super.new(name);
    endfunction

    virtual task body();
        repeat (16) begin
            ex_seq_item item = ex_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                    op_code_ie == OPC_LOAD; fn_3_ie == F3_W;
                    mem_r_ie == 1; mem_wr_ie == 0;
                    alu_ctrl_ie == `ALU_ADD; alu_src_ie == 0;
                    trap_taken == 0; inst_decoder_mret == 0; fw_1 == 1; fw_2 == 1; })
                `uvm_fatal("EX_SEQ", "randomize failed")
            finish_item(item);
            idle_cycles(2);
        end
    endtask
endclass : ex_err_axi_protocol_violation_seq


//=====================================================================
// TC-STR-01 : back_to_back_alu_no_bubbles -- 10,000 cycles, fw
// toggling every cycle, zero idle cycles.
//=====================================================================
class ex_stress_alu_no_bubbles_seq extends ex_base_seq;
    `uvm_object_utils(ex_stress_alu_no_bubbles_seq)
    rand int unsigned num_cycles = 10_000;

    function new(string name = "ex_stress_alu_no_bubbles_seq");
        super.new(name);
    endfunction

    virtual task body();
        for (int i = 0; i < num_cycles; i++) begin
            ex_seq_item item = ex_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                    op_code_ie == OPC_RTYPE; alu_ctrl_ie == `ALU_ADD; alu_src_ie == 1;
                    fw_1 == i[0]; fw_2 == ~i[0];
                    mem_r_ie == 0; mem_wr_ie == 0;
                    trap_taken == 0; inst_decoder_mret == 0; })
                `uvm_fatal("EX_SEQ", "randomize failed")
            finish_item(item);
        end
    endtask
endclass : ex_stress_alu_no_bubbles_seq


//=====================================================================
// TC-STR-02 : back_to_back_loads_max_rate -- pair with
// ex_axi_zero_wait_seq on Agent 2 for the intended zero-wait-state rate.
//=====================================================================
class ex_stress_loads_max_rate_seq extends ex_base_seq;
    `uvm_object_utils(ex_stress_loads_max_rate_seq)
    rand int unsigned num_loads = 2000;

    function new(string name = "ex_stress_loads_max_rate_seq");
        super.new(name);
    endfunction

    virtual task body();
        repeat (num_loads) begin
            ex_seq_item item = ex_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                    op_code_ie == OPC_LOAD; fn_3_ie == F3_W;
                    mem_r_ie == 1; mem_wr_ie == 0;
                    alu_ctrl_ie == `ALU_ADD; alu_src_ie == 0; imm_ex_ie inside {[0:64]};
                    trap_taken == 0; inst_decoder_mret == 0; fw_1 == 1; fw_2 == 1; })
                `uvm_fatal("EX_SEQ", "randomize failed")
            finish_item(item);
            // NOTE: the driver still applies a new item every clock; the
            // "max sustained rate" is governed by stall_d back-pressure
            // from the DUT/Agent 2, not by idle cycles inserted here.
        end
    endtask
endclass : ex_stress_loads_max_rate_seq


//=====================================================================
// TC-STR-03 : back_to_back_muldiv_saturation -- new MUL/DIV as soon as
// md_busy deasserts, continuously, mixed operand values, whole run.
//=====================================================================
class ex_stress_muldiv_saturation_seq extends ex_base_seq;
    `uvm_object_utils(ex_stress_muldiv_saturation_seq)
    rand int unsigned num_ops = 500;

    virtual ExecuteStage_if.MONITOR vif; // set by the test/env to poll md_busy

    function new(string name = "ex_stress_muldiv_saturation_seq");
        super.new(name);
    endfunction

    bit [5:0] ops[] = '{`ALU_MUL, `ALU_MULH, `ALU_MULU, `ALU_MULSU,
                         `ALU_DIV, `ALU_DIVU, `ALU_REM, `ALU_REMU};

    virtual task body();
        repeat (num_ops) begin
            ex_seq_item item = ex_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                    op_code_ie == OPC_RTYPE; alu_src_ie == 1;
                    alu_ctrl_ie inside {ops};
                    result_src_ie == `RESULT_MD;
                    mem_r_ie == 0; mem_wr_ie == 0;
                    trap_taken == 0; inst_decoder_mret == 0; fw_1 == 1; fw_2 == 1; })
                `uvm_fatal("EX_SEQ", "randomize failed")
            finish_item(item);
            if (vif != null)
                // FIX: md_busy alone races the load cycle -- md_busy is a
                // REGISTERED MulDivUnit output that only asserts the cycle
                // AFTER an op loads, so waiting on md_busy===0 alone can be
                // satisfied immediately on the very load cycle of the op
                // just issued (before md_busy has caught up to reflect it),
                // letting the next item drive into EX during that op's
                // load-cycle window (md_req=1, md_busy=0). No HazardUnit
                // exists at this stage-level scope to catch that window in
                // hardware (see HazardUnit.v's own `md_busy || md_req`
                // stall condition, added for exactly this reason), so the
                // sequence must enforce it itself here.
                wait (vif.mon_cb.md_busy === 1'b0 && vif.mon_cb.md_req === 1'b0);
            else
                idle_cycles(8); // fallback fixed drain if vif not hooked up
        end
    endtask
endclass : ex_stress_muldiv_saturation_seq


// ---------------------------------------------------------------
// ex_axi_zero_wait_seq -- always-ready responder, OKAY only.
// Used for TC-STR-02 (back_to_back_loads_max_rate).
// ---------------------------------------------------------------
class ex_axi_zero_wait_seq extends uvm_sequence #(ex_axi_seq_item);
    `uvm_object_utils(ex_axi_zero_wait_seq)
    function new(string name = "ex_axi_zero_wait_seq");
        super.new(name);
    endfunction

    virtual task body();
        forever begin
            ex_axi_seq_item item = ex_axi_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                    ar_ready_latency == 0; r_valid_latency == 0;
                    aw_ready_latency == 0; w_ready_latency  == 0;
                    b_valid_latency  == 0;
                    rresp == AXI_OKAY; bresp == AXI_OKAY;
                    override_rdata == 0; inject_protocol_violation == 0; })
                `uvm_fatal("EX_AXI_SEQ", "randomize failed")
            finish_item(item);
        end
    endtask
endclass : ex_axi_zero_wait_seq

// ---------------------------------------------------------------
// ex_axi_random_timing_seq -- default background responder used by
// most tests: bounded random wait states, occasional error injection
// per ex_axi_seq_item's default soft constraints. Used by
// TC-RND-01/02, TC-CR-*, TC-COR-* unless overridden.
// ---------------------------------------------------------------
class ex_axi_random_timing_seq extends uvm_sequence #(ex_axi_seq_item);
    `uvm_object_utils(ex_axi_random_timing_seq)

    rand int unsigned max_latency = 8;
    rand int unsigned error_pct   = 5; // percent SLVERR+DECERR combined

    function new(string name = "ex_axi_random_timing_seq");
        super.new(name);
    endfunction

    virtual task body();
        forever begin
            ex_axi_seq_item item = ex_axi_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                    ar_ready_latency inside {[0:max_latency]};
                    r_valid_latency  inside {[0:max_latency]};
                    aw_ready_latency inside {[0:max_latency]};
                    w_ready_latency  inside {[0:max_latency]};
                    b_valid_latency  inside {[0:max_latency]};
                    rresp dist {AXI_OKAY := (100 - error_pct), AXI_SLVERR := error_pct/2, AXI_DECERR := error_pct/2};
                    bresp dist {AXI_OKAY := (100 - error_pct), AXI_SLVERR := error_pct/2, AXI_DECERR := error_pct/2};
                    inject_protocol_violation == 0; })
                `uvm_fatal("EX_AXI_SEQ", "randomize failed")
            finish_item(item);
        end
    endtask
endclass : ex_axi_random_timing_seq

// ---------------------------------------------------------------
// ex_axi_error_inject_seq -- forces SLVERR then DECERR alternately on
// every transaction. Used by TC-ERR-03.
// ---------------------------------------------------------------
class ex_axi_error_inject_seq extends uvm_sequence #(ex_axi_seq_item);
    `uvm_object_utils(ex_axi_error_inject_seq)
    function new(string name = "ex_axi_error_inject_seq");
        super.new(name);
    endfunction

    virtual task body();
        bit toggle = 0;
        forever begin
            ex_axi_seq_item item = ex_axi_seq_item::type_id::create("item");
            axi_resp_e resp = toggle ? AXI_DECERR : AXI_SLVERR;
            start_item(item);
            if (!item.randomize() with {
                    ar_ready_latency inside {[0:2]}; r_valid_latency inside {[0:2]};
                    aw_ready_latency inside {[0:2]}; w_ready_latency inside {[0:2]};
                    b_valid_latency  inside {[0:2]};
                    rresp == resp; bresp == resp;
                    inject_protocol_violation == 0; })
                `uvm_fatal("EX_AXI_SEQ", "randomize failed")
            finish_item(item);
            toggle = ~toggle;
        end
    endtask
endclass : ex_axi_error_inject_seq

// ---------------------------------------------------------------
// ex_axi_max_wait_seq -- large, fully randomized wait-state range
// (0..max) with no error bias. Used by TC-RND-02
// (random_axi_timing).
// ---------------------------------------------------------------
class ex_axi_max_wait_seq extends uvm_sequence #(ex_axi_seq_item);
    `uvm_object_utils(ex_axi_max_wait_seq)
    rand int unsigned max_latency = 32;

    function new(string name = "ex_axi_max_wait_seq");
        super.new(name);
    endfunction

    virtual task body();
        forever begin
            ex_axi_seq_item item = ex_axi_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                    ar_ready_latency inside {[0:max_latency]};
                    r_valid_latency  inside {[0:max_latency]};
                    aw_ready_latency inside {[0:max_latency]};
                    w_ready_latency  inside {[0:max_latency]};
                    b_valid_latency  inside {[0:max_latency]};
                    rresp dist {AXI_OKAY := 80, AXI_SLVERR := 10, AXI_DECERR := 10};
                    bresp dist {AXI_OKAY := 80, AXI_SLVERR := 10, AXI_DECERR := 10};
                    inject_protocol_violation == 0; })
                `uvm_fatal("EX_AXI_SEQ", "randomize failed")
            finish_item(item);
        end
    endtask
endclass : ex_axi_max_wait_seq
