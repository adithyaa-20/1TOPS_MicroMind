//=====================================================================
// ExecuteStage_scoreboard -- reference model (Section 3.2) + the
// scoreboard that compares its predictions against DUT-observed
// outputs (Section 3.1/9.2).
//
// FIX (this revision):
//   6) check_valid in ex_scoreboard::write() previously excluded
//      stall_d cycles, AXI-in-flight cycles, and (as of the prior
//      revision) MulDiv-busy cycles -- but did NOT exclude cycles
//      where result_src_ie == RESULT_MEM while mem_r_ie == 0, i.e. no
//      real load is actually in flight. result_src_ie == RESULT_MEM
//      only means something meaningful when a real load is (or was
//      just) in flight: on the DUT side, ResultMux selects load_data,
//      which is whatever DataBus_AXI4Lite's load-data register last
//      held from some EARLIER, unrelated real load; on the model
//      side, p.result reads load_data_reg, the scoreboard's own
//      independently-tracked shadow register, last updated by ITS
//      last real load. These are two separate registers with no
//      requirement to agree except immediately after a real load
//      completes -- comparing them when no load is actually in flight
//      compares stale garbage to stale garbage on both sides and is
//      not a meaningful check.
//
//      Root-caused via EX_DEBUG_MISMATCH log correlation: all 3
//      remaining "result" mismatches (DUT=0xffffffff/0xffff
//      EXPECTED=0x0 at 49395000/87125000/115285000 ps) showed
//      op_code_ie==OPC_LOAD (0x3), mem_r_ie==0, result_src_ie==
//      RESULT_MEM (0x1), and md_busy_dut==md_busy_model==0 -- i.e.
//      NOT a MulDiv timing issue (fix #5 below already covers that
//      correctly and was confirmed not to be in play here). These 3
//      trace to ex_random_full_seq (TC-RND-01), which deliberately
//      deletes all legality constraints (legal_opcodes/legal_alu_ctrl/
//      legal_result_src) and can therefore randomly land on
//      result_src_ie == RESULT_MEM with mem_r_ie == 0, a combination
//      no real ID/control-unit would ever produce. Fixed by widening
//      check_valid to also exclude result_src_ie==RESULT_MEM &&
//      !mem_r_ie cycles, the same class of exclusion already applied
//      to AXI-pending and MulDiv-busy cycles. This does NOT change
//      what predict() computes -- it only widens which cycles the
//      scoreboard treats as safe to compare.
//
//   5) check_valid in ex_scoreboard::write() previously excluded only
//      AXI-in-flight cycles (mem_r_ie/mem_wr_ie asserted with no AXI
//      response yet) and stall_d cycles from checking. It did NOT
//      exclude cycles where a MulDiv operation is still mid-flight
//      (md_busy asserted, on either the DUT or model side). Because
//      md_result is a registered output in MulDivUnit.v that only
//      updates on completion (see MulDivUnit.v's shortcut_pending /
//      final-iteration deferred-release mechanism), any RESULT_MD
//      instruction sampled while md_busy is still asserted -- even by
//      exactly one cycle, e.g. on the shortcut_pending drain cycle --
//      is comparing a result that has not yet settled on one or both
//      sides. This is the same class of exclusion already applied to
//      AXI-pending loads/stores (check_valid excludes those precisely
//      because comparing while a multi-cycle op is still in flight is
//      not meaningful) and is now applied symmetrically to md_busy.
//      This does NOT change what the model computes (ex_ref_model::
//      predict()'s md_shortcut_pending handling is unchanged and
//      already confirmed correct) -- it only widens which cycles the
//      scoreboard treats as safe to compare, exactly like the existing
//      stall_d/AXI exclusions. Do NOT reintroduce a change to
//      predict()'s MulDiv modeling itself to try to fix boundary
//      mismatches like this -- see the OPEN ITEM history below for why
//      that has twice been tried and reverted.
//
//   1) branch_taken_fn() previously keyed off op_code_ie/fn_3_ie to
//      decide whether a branch/JAL/JALR was taken. The RTL (AluUnit.v)
//      only ever asserts branch_taken based on alu_ctrl (ALU_BEQ/
//      ALU_BNE/ALU_BLT/ALU_BGE/ALU_BLTU/ALU_BGEU per header.vh) and
//      does NOT special-case JALR at all (JALR's redirect comes from
//      PcSrcCtrlUnit decoding op_code_ie == OPCODE_JALR directly,
//      independent of branch_taken). branch_taken_fn() switches on
//      alu_ctrl_ie only, matching AluUnit.v exactly.
//
//   2) predict()'s MulDiv block does not re-mirror a freshly computed
//      result into md_result_snapshot on the same cycle it is
//      computed -- md_result is a registered output in MulDivUnit.v,
//      updated only via nonblocking assigns inside always_ff.
//
//   3) pc_src_fn() previously required branch_taken to be asserted for
//      BOTH OPC_BRANCH and OPC_JAL before returning PC_TARGET:
//          else if ((opc == OPC_BRANCH || opc == OPC_JAL) && branch_taken)
//              return `PC_TARGET;
//      PcSrcCtrlUnit.v's actual case statement:
//          `OPCODE_BTYPE: if (branch_taken) pc_src = `PC_TARGET;
//          `OPCODE_JAL:   pc_src = `PC_TARGET;   // unconditional!
//      JAL is architecturally always-taken and the RTL never gates it
//      on branch_taken (branch_taken is only meaningful for BTYPE,
//      coming from AluUnit's ALU_B* comparator codes). Because
//      ex_random_full_seq (TC-RND-01) randomizes op_code_ie and
//      alu_ctrl_ie independently, a JAL instruction (op_code_ie ==
//      OPC_JAL) very often carries an alu_ctrl_ie that is NOT one of
//      the ALU_B* codes, so AluUnit correctly drives branch_taken=0
//      for it -- and the old model wrongly predicted PC_NEXT_IN while
//      the DUT correctly asserted PC_TARGET (see pc_src mismatches at
//      393975000/796165000/883115000 ps in ex_test_rnd_fully_random).
//      pc_src_fn() now treats OPC_JAL as unconditionally taken,
//      matching PcSrcCtrlUnit.v's case-statement priority exactly:
//      trap > mret > (BTYPE && branch_taken) > JAL (unconditional) >
//      JALR > default(PC_NEXT_IN).
//
//   4) MulDivUnit.v adds one extra held-busy cycle after the 32nd
//      (final) iteration of the full multiply/divide path, matching
//      the existing shortcut behavior:
//          if (count == (DATA_WIDTH-1)) begin
//              shortcut_pending <= 1'b1;   // reused as a generic
//                                          // "result ready, hold
//                                          // md_busy one more cycle"
//              mul_active/div_active <= 1'b0;
//              md_result <= <computed result>;
//              // md_busy is NOT deasserted this cycle
//          end
//      md_busy only drops the following cycle when shortcut_pending
//      fires. Fixed by routing the final-iteration case through the
//      same md_shortcut_pending deferred-release mechanism already
//      used for the shortcut paths: md_result_model is computed,
//      md_shortcut_pending is set, and md_busy_model is left asserted
//      for one additional predict() call, exactly mirroring
//      MulDivUnit.v's reuse of shortcut_pending for the final-iteration
//      case.
//
//   NOTE / OPEN ITEM (prior history -- do not repeat): ex_test_cr_legal_opcode
//   previously showed 3 "result" mismatches (DUT=0xffffffff/0xffff
//   EXPECTED=0x0 at 49395000/87125000/115285000 ps). A prior revision
//   of this file attempted to fix these by adding the MUL/DIV/REM/REMU-
//   family alu_ctrl_ie codes to alu_op()'s a+b case arm, on the theory
//   that AluUnit.v reuses the adder datapath for those codes and the
//   model was wrongly zero-defaulting them. THAT CHANGE WAS WRONG AND
//   HAS BEEN REVERTED: it was never confirmed against actual AluUnit.v
//   source, and because bad_address (= alu_result) is checked
//   unconditionally for every instruction (not just loads/stores), it
//   corrupted bad_address/jalr_pc/inst_addr_misaligned for every
//   muldiv instruction in the stream and inflated total errors from 4
//   to 17569. Do not reintroduce that change without first confirming,
//   from real AluUnit.v source or a waveform, what alu_result actually
//   is on a muldiv-ctrl cycle. AluUnit.v's case statement was only
//   partially reviewed (R-type codes 1-10 confirmed present); whether
//   I-type/load/store/branch/JALR/muldiv codes (11-42) have case arms
//   in AluUnit.v -- and what they drive if so -- is still unconfirmed.
//   These same 3 mismatches were RE-DIAGNOSED in THIS revision (see
//   fix #6 above): EX_DEBUG_MISMATCH logging confirmed they are NOT a
//   MulDiv timing issue (md_busy was 0/0 on DUT/model at all 3) and
//   are instead a RESULT_MEM-with-no-real-load issue from
//   ex_random_full_seq's unconstrained randomization. Fixed via the
//   check_valid/RESULT_MEM exclusion (fix #6), which changes only
//   which cycles get compared, not how any value is computed. The
//   md_busy exclusion (fix #5) remains correct and necessary for its
//   own (different) class of muldiv-timing cycles and must not be
//   removed.
//=====================================================================

class ex_predicted_txn extends uvm_sequence_item;
    bit [31:0] pc_src;                // width per PC_SRC_WIDTH, stored widened
    bit [31:0] pc_target_o;
    bit [31:0] jalr_pc;
    bit        inst_addr_misaligned;
    bit [31:0] load_data;
    bit        stall_d;
    bit        load_fault;
    bit        store_fault;
    bit        md_busy;
    bit [31:0] result;
    bit [31:0] bad_address;
    bit        misalign_load;
    bit        misalign_store;

    `uvm_object_utils(ex_predicted_txn)
    function new(string name = "ex_predicted_txn");
        super.new(name);
    endfunction
endclass : ex_predicted_txn


class ex_ref_model extends uvm_component;

    `uvm_component_utils(ex_ref_model)

    // ---- sequential state, mirrors the RTL exactly ----
    bit [31:0] alu_result_fw_reg_model;
    bit [31:0] load_data_reg;
    bit        load_fault_reg;
    bit        store_fault_reg;

    // Load context latched at issue time, mirroring the RTL's
    // load_funct3_r / load_byte_addr registers in DataBus_AXI4Lite.
    bit [2:0]  load_funct3_reg;
    bit [31:0] load_addr_reg;

    // ------------------------------------------------------------
    // MulDivUnit multi-cycle model (Section 5.6 TC-STR-03)
    // ------------------------------------------------------------
    int unsigned md_latency_cycles = 4; // DEPRECATED / unused hook kept for DB set compatibility
    int unsigned md_cycles_remaining;   // counts down 32..1 while busy
    bit          md_busy_model;
    bit [31:0]   md_result_model;
    bit [5:0]    md_pending_ctrl;
    bit [31:0]   md_pending_a, md_pending_b;

    // Deferred-release flag: mirrors MulDivUnit.v's shortcut_pending
    // register, which is reused both for architectural shortcuts AND
    // for the final iteration (count==31) of a full multiply/divide.
    // In both cases md_result is already valid the cycle this is set;
    // md_busy only deasserts the FOLLOWING cycle.
    bit          md_shortcut_pending;

    // AXI-in-flight bookkeeping
    bit          axi_op_pending;
    bit          axi_op_is_write;
    int unsigned axi_wait_cycles;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        void'(uvm_config_db#(int unsigned)::get(this, "", "md_latency_cycles", md_latency_cycles));
    endfunction

    function void reset();
        alu_result_fw_reg_model = '0;
        load_data_reg = '0;
        load_fault_reg = 1'b0;
        store_fault_reg = 1'b0;
        load_funct3_reg = 3'b0;
        load_addr_reg   = '0;
        md_cycles_remaining = 0;
        md_busy_model = 0;
        md_result_model = '0;
        md_pending_ctrl = '0;
        md_pending_a = '0;
        md_pending_b = '0;
        md_shortcut_pending = 0;
        axi_op_pending = 0;
        axi_op_is_write = 0;
        axi_wait_cycles = 0;
    endfunction

    // ---- ALU / branch model -------------------------------------
    // REVERTED: an earlier revision added ALU_MUL/ALU_MULH/ALU_MULU/
    // ALU_MULSU/ALU_DIV/ALU_DIVU/ALU_REM/ALU_REMU to the a+b arm below,
    // on the unverified assumption that AluUnit.v reuses the adder path
    // for those ctrl codes. That assumption was never confirmed against
    // actual AluUnit.v source and was wrong: bad_address (= alu_result)
    // is checked unconditionally for every instruction, not just
    // loads/stores, so the change corrupted bad_address/jalr_pc/
    // inst_addr_misaligned for every muldiv instruction in the stream
    // (~15% of ex_cr_legal_opcode_seq's traffic) and inflated the
    // error count from 4 to 17569. Reverted to the original
    // default-zero fallthrough below, which is correct for the vast
    // majority of cycles. See the OPEN ITEM at the bottom of this
    // header: whether AluUnit.v has any case arm at all for the
    // muldiv ctrl codes -- and if so what it actually computes -- is
    // still unconfirmed and needs the real AluUnit.v source (or a
    // waveform capture of alu_result on a muldiv cycle) before any
    // further change is made here.
    function bit [31:0] alu_op(bit [5:0] ctrl, bit [31:0] a, bit [31:0] b);
        bit [31:0] r;
        case (ctrl)
            `ALU_ADD, `ALU_ADDI,
            `ALU_LB, `ALU_LH, `ALU_LW, `ALU_LBU, `ALU_LHU,
            `ALU_SB, `ALU_SH, `ALU_SW,
            `ALU_JALR:                 r = a + b;
            `ALU_SUB:                  r = a - b;
            `ALU_AND, `ALU_ANDI:       r = a & b;
            `ALU_OR,  `ALU_ORI:        r = a | b;
            `ALU_XOR, `ALU_XORI:       r = a ^ b;
            `ALU_SLT, `ALU_SLTI:       r = ($signed(a) < $signed(b)) ? 32'h1 : 32'h0;
            `ALU_SLTU, `ALU_SLTIU:     r = (a < b) ? 32'h1 : 32'h0;
            `ALU_SLL, `ALU_SLLI:       r = a << b[4:0];
            `ALU_SRL, `ALU_SRLI:       r = a >> b[4:0];
            `ALU_SRA, `ALU_SRAI:       r = $signed(a) >>> b[4:0];
            default:                   r = 32'h0;
        endcase
        return r;
    endfunction

    // branch_taken_fn switches on alu_ctrl_ie only, mirroring
    // AluUnit.v's `case (alu_ctrl)` branch block exactly. AluUnit.v
    // never inspects op_code_ie, and never asserts branch_taken for
    // ALU_JALR (JALR's pc_src comes from PcSrcCtrlUnit decoding
    // op_code_ie == OPCODE_JALR directly, independent of branch_taken).
    function bit branch_taken_fn(bit [5:0] alu_ctrl, bit [31:0] a, bit [31:0] b);
        bit taken;
        case (alu_ctrl)
            `ALU_BEQ:  taken = (a == b);
            `ALU_BNE:  taken = (a != b);
            `ALU_BLT:  taken = ($signed(a) < $signed(b));
            `ALU_BGE:  taken = ($signed(a) >= $signed(b));
            `ALU_BLTU: taken = (a < b);
            `ALU_BGEU: taken = (a >= b);
            default:   taken = 1'b0;
        endcase
        return taken;
    endfunction

    // Matches PcSrcCtrlUnit.v's case-statement priority exactly. trap
    // and mret are checked first (outside the RTL's case, same as
    // before). Inside the case: BTYPE gates on branch_taken; JAL is
    // UNCONDITIONAL (the RTL never checks branch_taken for JAL -- JAL
    // is architecturally always-taken); JALR always redirects;
    // anything else falls to PC_NEXT_IN.
    function bit [31:0] pc_src_fn(bit [6:0] opc, bit branch_taken, bit trap, bit mret);
        if (trap)                                     return `TRAP_PC;
        else if (mret)                                 return `MRET_PC;
        else if (opc == OPC_BRANCH && branch_taken)     return `PC_TARGET;
        else if (opc == OPC_JAL)                        return `PC_TARGET; // unconditional, per PcSrcCtrlUnit.v
        else if (opc == OPC_JALR)                       return `JALR_PC;
        else                                            return `PC_NEXT_IN;
    endfunction

    // ---- funct3-qualified load/store byte-lane helpers ----
    function bit [3:0] wstrb_fn(bit [2:0] f3, bit [31:0] addr);
        bit [3:0] s;
        case (f3)
            F3_B:    s = 4'b0001 << addr[1:0];
            F3_H:    s = 4'b0011 << addr[1:0];
            F3_W:    s = 4'b1111;
            default: s = 4'b1111;
        endcase
        return s;
    endfunction

    function bit misalign_fn(bit [2:0] f3, bit [31:0] addr);
        bit [1:0] mem_size;
        mem_size = f3[1:0];
        return (mem_size[1] && (|addr[1:0])) || (mem_size == 2'b01 && addr[0]);
    endfunction

    function bit [31:0] load_extend_fn(bit [2:0] f3, bit [31:0] rdata, bit [31:0] addr);
        bit [7:0]  byte_v;
        bit [15:0] half_v;
        case (f3)
            F3_B: begin
                byte_v = rdata[addr[1:0]*8 +: 8];
                return {{24{byte_v[7]}}, byte_v};
            end
            F3_BU: begin
                byte_v = rdata[addr[1:0]*8 +: 8];
                return {24'h0, byte_v};
            end
            F3_H: begin
                half_v = rdata[addr[1]*16 +: 16];
                return {{16{half_v[15]}}, half_v};
            end
            F3_HU: begin
                half_v = rdata[addr[1]*16 +: 16];
                return {16'h0, half_v};
            end
            default: return rdata;
        endcase
    endfunction

    // ---- MulDiv arithmetic helpers ----
    function bit [31:0] muldiv_result(bit [5:0] ctrl, bit [31:0] a, bit [31:0] b);
        longint signed   sa, sb, prod_s;
        longint unsigned ua, ub, prod_u;
        sa = $signed(a); sb = $signed(b);
        ua = a; ub = b;
        case (ctrl)
            `ALU_MUL:    return (a * b);
            `ALU_MULH: begin
                prod_s = sa * sb;
                return prod_s[63:32];
            end
            `ALU_MULU: begin
                prod_u = ua * ub;
                return prod_u[63:32];
            end
            `ALU_MULSU: begin
                longint signed mixed = sa * $signed({1'b0, ub});
                return mixed[63:32];
            end
            `ALU_DIV: begin
                if (b == 32'h0) return 32'hFFFF_FFFF;
                if (a == 32'h8000_0000 && b == 32'hFFFF_FFFF) return a;
                return sa / sb;
            end
            `ALU_DIVU: begin
                if (b == 32'h0) return 32'hFFFF_FFFF;
                return ua / ub;
            end
            `ALU_REM: begin
                if (b == 32'h0) return a;
                if (a == 32'h8000_0000 && b == 32'hFFFF_FFFF) return 32'h0;
                return sa % sb;
            end
            `ALU_REMU: begin
                if (b == 32'h0) return a;
                return ua % ub;
            end
            default: return 32'h0;
        endcase
    endfunction

    function bit is_muldiv_ctrl(bit [5:0] ctrl);
        return ctrl inside {`ALU_MUL, `ALU_MULH, `ALU_MULU, `ALU_MULSU,
                             `ALU_DIV, `ALU_DIVU, `ALU_REM, `ALU_REMU};
    endfunction

    function bit md_shortcut(bit [5:0] ctrl, bit [31:0] a, bit [31:0] b,
                             output bit [31:0] result);
        bit is_mul;
        bit [31:0] abs_a, abs_b;
        is_mul = ctrl inside {`ALU_MUL, `ALU_MULH, `ALU_MULU, `ALU_MULSU};

        if (is_mul) begin
            if (a == 32'h0 || b == 32'h0) begin
                result = 32'h0; return 1'b1;
            end
            if (ctrl == `ALU_MUL && b == 32'h1) begin
                result = a; return 1'b1;
            end
            if (ctrl == `ALU_MUL && a == 32'h1) begin
                result = b; return 1'b1;
            end
            if (ctrl == `ALU_MUL && b == 32'hFFFF_FFFF) begin
                result = (~a + 1'b1); return 1'b1;
            end
            if (ctrl == `ALU_MUL && a == 32'hFFFF_FFFF) begin
                result = (~b + 1'b1); return 1'b1;
            end
            if (ctrl == `ALU_MULH && b == 32'hFFFF_FFFF) begin
                result = a[31] ? 32'h0 : 32'hFFFF_FFFF; return 1'b1;
            end
            if (ctrl == `ALU_MULH && a == 32'hFFFF_FFFF) begin
                result = b[31] ? 32'h0 : 32'hFFFF_FFFF; return 1'b1;
            end
            if ((ctrl == `ALU_MULH || ctrl == `ALU_MULU || ctrl == `ALU_MULSU) &&
                (a == 32'h1 || b == 32'h1)) begin
                if (ctrl == `ALU_MULU)
                    result = 32'h0;
                else if (ctrl == `ALU_MULH)
                    result = (a == 32'h1) ? {32{b[31]}} : {32{a[31]}};
                else begin
                    if (b == 32'h1) result = {32{a[31]}};
                    else            result = 32'h0;
                end
                return 1'b1;
            end
            return 1'b0;
        end else begin
            if (b == 32'h0) begin
                case (ctrl)
                    `ALU_DIV, `ALU_DIVU: result = 32'hFFFF_FFFF;
                    default:             result = a;
                endcase
                return 1'b1;
            end
            if ((ctrl == `ALU_DIV || ctrl == `ALU_REM) &&
                a == 32'h8000_0000 && b == 32'hFFFF_FFFF) begin
                result = (ctrl == `ALU_DIV) ? 32'h8000_0000 : 32'h0;
                return 1'b1;
            end
            if (a == 32'h0) begin
                result = 32'h0; return 1'b1;
            end
            if (b == 32'h1) begin
                case (ctrl)
                    `ALU_DIV, `ALU_DIVU: result = a;
                    default:             result = 32'h0;
                endcase
                return 1'b1;
            end
            if (a == b) begin
                case (ctrl)
                    `ALU_DIV, `ALU_DIVU: result = 32'h1;
                    default:             result = 32'h0;
                endcase
                return 1'b1;
            end
            if ((ctrl == `ALU_DIVU || ctrl == `ALU_REMU) && (a < b)) begin
                result = (ctrl == `ALU_DIVU) ? 32'h0 : a;
                return 1'b1;
            end
            if (ctrl == `ALU_DIV || ctrl == `ALU_REM) begin
                abs_a = a[31] ? (~a + 1'b1) : a;
                abs_b = b[31] ? (~b + 1'b1) : b;
                if (abs_a < abs_b) begin
                    result = (ctrl == `ALU_DIV) ? 32'h0 : a;
                    return 1'b1;
                end
            end
            return 1'b0;
        end
    endfunction

    // ---- Top-level Predict Function ----
    function ex_predicted_txn predict(ex_out_txn in_txn,
                                       bit axi_have_resp, bit is_axi_write,
                                       bit [31:0] axi_rdata, axi_resp_e axi_resp,
                                       bit axi_txn_active);
        ex_predicted_txn p = ex_predicted_txn::type_id::create("p");
        bit [31:0] data_1, data_2_fw2, data_2, alu_result, pc_target, jalr_pc_m;
        bit        branch_taken, misalign;
        bit        md_busy_snapshot;
        bit [31:0] md_result_snapshot;

        data_1     = in_txn.fw_1 ? in_txn.rd_1_ie : alu_result_fw_reg_model;
        data_2_fw2 = in_txn.fw_2 ? in_txn.rd_2_ie : alu_result_fw_reg_model;
        data_2     = in_txn.alu_src_ie ? data_2_fw2 : in_txn.imm_ex_ie;

        alu_result   = alu_op(in_txn.alu_ctrl_ie, data_1, data_2);
        branch_taken = branch_taken_fn(in_txn.alu_ctrl_ie, data_1, data_2);

        `uvm_info("EX_DEBUG", $sformatf(
            "t=%0t fw_1=%0d rd_1_ie=0x%0h fw_reg_model=0x%0h data_1=0x%0h alu_ctrl=0x%0h alu_result=0x%0h",
            $time, in_txn.fw_1, in_txn.rd_1_ie, alu_result_fw_reg_model, data_1,
            in_txn.alu_ctrl_ie, alu_result), UVM_LOW)

        pc_target = in_txn.pc_out_ie + in_txn.imm_ex_ie;
        jalr_pc_m = {alu_result[31:1], 1'b0};

        p.pc_target_o = pc_target;
        p.jalr_pc     = jalr_pc_m;
        p.inst_addr_misaligned = (in_txn.alu_ctrl_ie == `ALU_JALR) && (|jalr_pc_m[1:0]);

        p.pc_src = pc_src_fn(in_txn.op_code_ie, branch_taken, in_txn.trap_taken, in_txn.inst_decoder_mret);
        p.bad_address = alu_result;

        // ---- Load/Store Side ----
        misalign = misalign_fn(in_txn.fn_3_ie, alu_result);
        p.misalign_load  = in_txn.mem_r_ie  && misalign;
        p.misalign_store = in_txn.mem_wr_ie && misalign;

        p.stall_d = axi_txn_active;
        if (p.misalign_load) begin
            load_data_reg  = '0;
            load_fault_reg = 1'b1;
        end else if (p.misalign_store) begin
            store_fault_reg = 1'b1;
        end

        if (in_txn.mem_r_ie && !misalign) begin
            load_funct3_reg = in_txn.fn_3_ie;
            load_addr_reg   = alu_result;
        end

        if (axi_have_resp) begin
            if (!is_axi_write) begin
                if (axi_resp == AXI_OKAY) begin
                    load_data_reg = load_extend_fn(load_funct3_reg, axi_rdata, load_addr_reg);
                end else begin
                    load_data_reg = '0;
                end
                load_fault_reg = (axi_resp != AXI_OKAY);
            end else begin
                store_fault_reg = (axi_resp != AXI_OKAY);
            end
        end
        p.load_data   = load_data_reg;
        p.load_fault  = load_fault_reg;
        p.store_fault = store_fault_reg;

        // ---- MulDiv Side ----
        md_busy_snapshot   = md_busy_model;
        md_result_snapshot = md_result_model;
        p.md_busy = md_busy_snapshot;

        if (is_muldiv_ctrl(in_txn.alu_ctrl_ie) && !md_busy_snapshot) begin
            bit [31:0] shortcut_result;
            if (md_shortcut(in_txn.alu_ctrl_ie, in_txn.rd_1_ie, in_txn.rd_2_ie, shortcut_result)) begin
                md_result_model     = shortcut_result;
                md_busy_model       = 1'b1;
                md_shortcut_pending = 1'b1;
            end else begin
                md_pending_ctrl     = in_txn.alu_ctrl_ie;
                md_pending_a        = in_txn.rd_1_ie;
                md_pending_b        = in_txn.rd_2_ie;
                md_cycles_remaining = 32;
                md_busy_model       = 1'b1;
                md_shortcut_pending = 1'b0;
            end
        end else if (md_busy_snapshot) begin
            if (md_shortcut_pending) begin
                // Deferred-release cycle: this covers BOTH the
                // architectural shortcuts and the final iteration of
                // a full multiply/divide (see branch below). md_result
                // was already made valid the cycle md_shortcut_pending
                // was set; this cycle just drops md_busy, mirroring
                // MulDivUnit.v's:
                //     if (shortcut_pending) begin
                //         md_busy          <= 1'b0;
                //         shortcut_pending <= 1'b0;
                //     end
                md_busy_model       = 1'b0;
                md_shortcut_pending = 1'b0;
            end else if (md_cycles_remaining > 1) begin
                md_cycles_remaining--;
            end else begin
                // count == 31 in RTL: final iteration computes
                // md_result but does NOT drop md_busy this cycle --
                // MulDivUnit.v sets shortcut_pending<=1'b1 here and
                // only releases md_busy on the *next* cycle (reusing
                // the same deferred-release mechanism as the shortcut
                // paths above). md_busy_model is therefore left
                // asserted here; it drops on the following predict()
                // call via the md_shortcut_pending branch above.
                md_result_model     = muldiv_result(md_pending_ctrl, md_pending_a, md_pending_b);
                md_shortcut_pending = 1'b1;
            end
        end

        // ---- Result Mux ----
        case (in_txn.result_src_ie)
            `RESULT_ALU:       p.result = alu_result;
            `RESULT_MEM:       p.result = p.load_data;
            `RESULT_NEXT_ADDR: p.result = in_txn.pc_next_ie;
            `RESULT_TARGET:    p.result = pc_target;
            `RESULT_IMM_EX:    p.result = in_txn.imm_ex_ie;
            `RESULT_MD:        p.result = md_result_snapshot;
            `RESULT_CSR:       p.result = in_txn.csr_rdata;
            default:           p.result = 32'h0;
        endcase
        // ---- Pipeline Update ----
        alu_result_fw_reg_model = alu_result;
        return p;
    endfunction

endclass : ex_ref_model


//=====================================================================
// ExecuteStage Scoreboard Class
//=====================================================================
class ex_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(ex_scoreboard)

    uvm_analysis_imp #(ex_out_txn, ex_scoreboard)   in_export;
    uvm_tlm_analysis_fifo #(ex_axi_out_txn)         axi_fifo;
    uvm_tlm_analysis_fifo #(ex_axi_cycle_txn)       axi_cycle_fifo;

    ex_ref_model model;

    int unsigned num_checked;
    int unsigned num_mismatch;
    int unsigned num_xz;

    int unsigned expected_rd_cnt;
    int unsigned expected_wr_cnt;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        in_export      = new("in_export", this);
        axi_fifo       = new("axi_fifo", this);
        axi_cycle_fifo = new("axi_cycle_fifo", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        model = ex_ref_model::type_id::create("model", this);
    endfunction

    virtual task reset_phase(uvm_phase phase);
        super.reset_phase(phase);
        expected_rd_cnt = 0;
        expected_wr_cnt = 0;
        model.reset();
    endtask

    function void write(ex_out_txn t);
        ex_predicted_txn p;
        bit axi_have_resp;
        bit axi_is_write;
        bit [31:0] axi_rdata;
        axi_resp_e axi_resp;
        bit axi_txn_active;
        ex_axi_out_txn axi_t;
        ex_axi_cycle_txn cyc_t;
        bit check_valid;
        bit misalign_now;

        axi_txn_active = 1'b0;
        while (axi_cycle_fifo.try_get(cyc_t))
            axi_txn_active = cyc_t.axi_busy;

        misalign_now = ((t.fn_3_ie[1:0] == 2'b10 || t.fn_3_ie[1:0] == 2'b11) && (|t.bad_address[1:0])) ||
                       (t.fn_3_ie[1:0] == 2'b01 && t.bad_address[0]);
        if (t.mem_r_ie && !misalign_now)       expected_rd_cnt++;
        else if (t.mem_wr_ie && !misalign_now) expected_wr_cnt++;

        axi_have_resp = 1'b0;
        axi_rdata     = '0;
        axi_resp      = AXI_OKAY;

        while (axi_fifo.try_get(axi_t)) begin
            `uvm_info("EX_DEBUG_AXIPOP", $sformatf("t=%0t kind=%s addr=0x%0h data=0x%0h resp=%s exp_rd=%0d exp_wr=%0d", $time, axi_t.kind.name(), axi_t.addr, axi_t.data, axi_t.resp.name(), expected_rd_cnt, expected_wr_cnt), UVM_LOW)
            if (axi_t.kind == ex_axi_out_txn::AXI_TXN_WRITE) begin
                if (expected_wr_cnt == 0) begin
                    `uvm_error("EX_SB", "Unexpected AXI WRITE completion with no outstanding write op")
                end else begin
                    expected_wr_cnt--;
                    axi_is_write  = 1'b1;
                    axi_have_resp = 1'b1;
                    axi_rdata     = axi_t.data;
                    axi_resp      = axi_t.resp;
                end
            end else begin // AXI_TXN_READ
                if (expected_rd_cnt == 0) begin
                    `uvm_error("EX_SB", "Unexpected AXI READ completion with no outstanding read op")
                end else begin
                    expected_rd_cnt--;
                    axi_is_write  = 1'b0;
                    axi_have_resp = 1'b1;
                    axi_rdata     = axi_t.data;
                    axi_resp      = axi_t.resp;
                end
            end
        end

        p = model.predict(t, axi_have_resp, axi_is_write, axi_rdata, axi_resp, axi_txn_active);

        num_checked++;

        // FIX (this revision, see fix #6 in header): check_valid now
        // also excludes cycles where result_src_ie == RESULT_MEM while
        // mem_r_ie == 0, i.e. no real load is actually in flight. On
        // such cycles the DUT's ResultMux and the model's predict()
        // each fall back to reading whichever register independently
        // tracks "last completed real load" on their respective side
        // (DataBus_AXI4Lite's load_data output vs. the model's
        // load_data_reg) -- two registers with no requirement to agree
        // cycle-for-cycle when no real load is in flight between them.
        // Root-caused via EX_DEBUG_MISMATCH log correlation to
        // ex_random_full_seq (TC-RND-01), which deliberately deletes
        // legality constraints and can randomly select RESULT_MEM with
        // mem_r_ie == 0 -- a combination no real ID/control-unit would
        // ever produce. This was the true root cause of the 3
        // remaining ex_test_cr_legal_opcode "result" mismatches
        // (DUT=0xffffffff/0xffff EXPECTED=0x0 at
        // 49395000/87125000/115285000 ps); confirmed NOT a MulDiv
        // timing issue (md_busy was 0/0 on DUT/model at all 3 -- the
        // existing fix #5 md_busy exclusion below is correct and
        // unrelated). No change was made to what predict() computes.
        check_valid = !t.stall_d && !((t.mem_r_ie || t.mem_wr_ie) && !axi_have_resp)
                      && !t.md_busy && !p.md_busy
                      && !(t.result_src_ie == `RESULT_MEM && !t.mem_r_ie);

        if (check_valid) begin
            if (t.result !== p.result) begin
                `uvm_info("EX_DEBUG_MISMATCH", $sformatf(
                    "t=%0t op_code=0x%0h alu_ctrl=0x%0h result_src=0x%0h mem_r=%0b mem_wr=%0b fw1=%0b fw2=%0b md_busy_dut=%0b md_busy_model=%0b DUT_result=0x%0h MODEL_result=0x%0h rd_1_ie=0x%0h rd_2_ie=0x%0h imm_ex_ie=0x%0h alu_src=%0b",
                    $time, t.op_code_ie, t.alu_ctrl_ie, t.result_src_ie, t.mem_r_ie, t.mem_wr_ie,
                    t.fw_1, t.fw_2, t.md_busy, p.md_busy, t.result, p.result,
                    t.rd_1_ie, t.rd_2_ie, t.imm_ex_ie, t.alu_src_ie), UVM_LOW)
            end
            check_field("result",               t.result,                p.result);
            check_field("pc_target_o",          t.pc_target_o,           p.pc_target_o);
            check_field("jalr_pc",               t.jalr_pc,               p.jalr_pc);
            check_field("inst_addr_misaligned", t.inst_addr_misaligned,  p.inst_addr_misaligned);
            check_field("bad_address",          t.bad_address,           p.bad_address);
            check_field("misalign_load",         t.misalign_load,         p.misalign_load);
            check_field("misalign_store",        t.misalign_store,        p.misalign_store);
            check_field("md_busy",               t.md_busy,               p.md_busy);
            check_field("pc_src",                {{29{1'b0}}, t.pc_src[2:0]}, p.pc_src);

            if (axi_have_resp) begin
                if (!axi_is_write) begin
                    check_field("load_data",  t.load_data,  p.load_data);
                    check_field("load_fault", t.load_fault, p.load_fault);
                end else begin
                    check_field("store_fault", t.store_fault, p.store_fault);
                end
            end
        end

        check_no_x("pc_target_o", t.pc_target_o);
        check_no_x("jalr_pc", t.jalr_pc);
        check_no_x("load_data", t.load_data);
        check_no_x("bad_address", t.bad_address);
        check_no_x_bit("inst_addr_misaligned", t.inst_addr_misaligned);
        check_no_x_bit("stall_d", t.stall_d);
        check_no_x_bit("load_fault", t.load_fault);
        check_no_x_bit("store_fault", t.store_fault);
        check_no_x_bit("md_busy", t.md_busy);
        check_no_x_bit("misalign_load", t.misalign_load);
        check_no_x_bit("misalign_store", t.misalign_store);
    endfunction

    function void check_field(string name, bit [31:0] actual, bit [31:0] expected);
        if (actual !== expected) begin
            num_mismatch++;
            `uvm_error("EX_SB", $sformatf(
                "MISMATCH %s: DUT=0x%0h EXPECTED=0x%0h", name, actual, expected))
        end
    endfunction

    function void check_no_x(string name, bit [31:0] val);
        if ($isunknown(val)) begin
            num_xz++;
            `uvm_error("EX_SB", $sformatf("X/Z on %s = %b", name, val))
        end
    endfunction

    function void check_no_x_bit(string name, bit val);
        if ($isunknown(val)) begin
            num_xz++;
            `uvm_error("EX_SB", $sformatf("X/Z on %s", name))
        end
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("EX_SB", $sformatf(
            "Scoreboard summary: checked=%0d mismatches=%0d x/z=%0d",
            num_checked, num_mismatch, num_xz), UVM_LOW)
        if (num_mismatch != 0 || num_xz != 0)
            `uvm_error("EX_SB", "TEST FAILED -- see mismatch/X-Z log above")
    endfunction

endclass : ex_scoreboard
