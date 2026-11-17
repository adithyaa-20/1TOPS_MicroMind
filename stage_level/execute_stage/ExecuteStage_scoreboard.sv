//=====================================================================
// ExecuteStage_scoreboard -- reference model + scoreboard
//
// FIX (this revision): ex_ref_model op_issued mirror.
//
// Root cause of the DUT=0x0 / EXPECTED=<shortcut value> mismatches
// (e.g. div-by-0 -> 0xffffffff, divisor==1, equal-operands -> 0x1):
//
// MulDivUnit.v's md_busy drops ONE CYCLE BEFORE the just-completed
// instruction actually leaves EX -- op_issued exists in the RTL
// specifically to stay asserted across that gap so the load logic
// does not re-fire on the same still-parked instruction (see
// MulDivUnit.v's op_issued comment block). The model had no
// equivalent: it gated "start a new MUL/DIV" purely on
// !md_busy_snapshot. On the in-between cycle (md_busy_model==0, but
// alu_ctrl_ie/data_1/data_2_fw2 are still the SAME finished
// instruction, pipeline hasn't advanced), predict() wrongly re-entered
// the "fresh load" branch: it re-ran md_shortcut() (or re-armed the
// 32-cycle counter) for an instruction that had already produced its
// final, settled result. That re-triggered md_busy_model/
// md_shortcut_pending state desynced the model from the DUT by one
// cycle, so the NEXT predict() call read back stale/zeroed state
// instead of the already-settled shortcut result -- exactly the
// DUT=0x0/EXPECTED=<value> pattern seen in the failing log (all
// failures are DIV/REM/MUL architectural shortcuts).
//
// Fix: add md_op_active + md_active_{ctrl,a,b}_reg, mirroring
// MulDivUnit.v's op_issued + alu_ctrl_reg/rd_1_reg/rd_2_reg exactly.
// Gate the "fresh load" branch on !md_op_active_snapshot instead of
// !md_busy_snapshot, and update md_op_active with the same priority
// order as the RTL's op_issued always_ff:
//   1) completing this cycle (busy && shortcut_pending as of this
//      call) -> re-latch to 1 if the SAME instruction is still
//      parked (operands unchanged from load time), else clear to 0
//   2) else if muldiv_ctrl && !op_active -> set
//   3) else if !muldiv_ctrl -> clear
//   4) else -> hold
//
// No RTL was touched. No check_valid masking was added. This is a
// scoreboard/model-only fix for the model's own internal state
// tracking.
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
    bit        branch_taken_o;   // mirrors ExecuteStage's branch_taken_o output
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
    // MulDivUnit multi-cycle model
    // ------------------------------------------------------------
    int unsigned md_latency_cycles = 4; // DEPRECATED / unused hook kept for DB set compatibility
    int unsigned md_cycles_remaining;   // counts down 32..1 while busy
    bit          md_busy_model;
    bit [31:0]   md_result_model;
    bit [5:0]    md_pending_ctrl;
    bit [31:0]   md_pending_a, md_pending_b;

    // Deferred-release flag: mirrors MulDivUnit.v's shortcut_pending
    // register, reused both for architectural shortcuts AND for the
    // final iteration (count==31) of a full multiply/divide. In both
    // cases md_result is already valid the cycle this is set; md_busy
    // only deasserts the FOLLOWING cycle.
    bit          md_shortcut_pending;

    // ------------------------------------------------------------
    // NEW (this revision): op_issued mirror -- see header rationale.
    // md_op_active mirrors MulDivUnit.v's op_issued; md_active_*_reg
    // mirror alu_ctrl_reg/rd_1_reg/rd_2_reg (operands latched at load
    // time, compared against on the completion cycle to decide whether
    // the SAME instruction is still parked in EX vs a genuinely new one).
    // ------------------------------------------------------------
    bit        md_op_active;
    bit [5:0]  md_active_ctrl_reg;
    bit [31:0] md_active_a_reg;
    bit [31:0] md_active_b_reg;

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
        md_op_active        = 0;   // NEW
        md_active_ctrl_reg  = '0;  // NEW
        md_active_a_reg     = '0;  // NEW
        md_active_b_reg     = '0;  // NEW
        axi_op_pending = 0;
        axi_op_is_write = 0;
        axi_wait_cycles = 0;
    endfunction

    // ---- ALU / branch model -------------------------------------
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
    // AluUnit.v's `case (alu_ctrl)` branch block exactly.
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

    // Matches PcSrcCtrlUnit.v's case-statement priority exactly.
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
        bit        md_op_active_snapshot;        // NEW
        bit        md_shortcut_pending_snapshot; // NEW

        data_1     = in_txn.fw_1 ? alu_result_fw_reg_model : in_txn.rd_1_ie ;
        data_2_fw2 = in_txn.fw_2 ? alu_result_fw_reg_model : in_txn.rd_2_ie ;
        data_2     = in_txn.alu_src_ie ? in_txn.imm_ex_ie : data_2_fw2 ;

        alu_result   = alu_op(in_txn.alu_ctrl_ie, data_1, data_2);
        branch_taken = branch_taken_fn(in_txn.alu_ctrl_ie, data_1, data_2);
        p.branch_taken_o = branch_taken;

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

        p.stall_d = axi_txn_active || in_txn.mem_r_ie || in_txn.mem_wr_ie;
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
        md_busy_snapshot             = md_busy_model;
        md_result_snapshot           = md_result_model;
        md_op_active_snapshot        = md_op_active;        // NEW: snapshot before mutation
        md_shortcut_pending_snapshot = md_shortcut_pending;  // NEW: snapshot before mutation
        p.md_busy = md_busy_snapshot;

        // FIX: gate on !md_op_active_snapshot (mirrors RTL's !op_issued),
        // NOT !md_busy_snapshot. md_busy_model can already be 0 while the
        // same just-finished instruction is still parked in EX for one
        // more cycle -- gating on md_busy_snapshot alone caused a
        // spurious re-load/re-shortcut of that same instruction, which
        // is the root cause of the DUT=0x0/EXPECTED=<shortcut> mismatches.
        if (is_muldiv_ctrl(in_txn.alu_ctrl_ie) && !md_op_active_snapshot) begin
            bit [31:0] shortcut_result;
            // Latch operands at "load" time, mirroring MulDivUnit.v's
            // unconditional alu_ctrl_reg/rd_1_reg/rd_2_reg latch --
            // used below to detect same-vs-different instruction on
            // the completion cycle.
            md_active_ctrl_reg = in_txn.alu_ctrl_ie;  // NEW
            md_active_a_reg    = data_1;              // NEW
            md_active_b_reg    = data_2_fw2;           // NEW

            // Use the forwarded operands (data_1/data_2_fw2), matching
            // how ExecuteStage.sv wires MulDivUnit's rd_1/rd_2.
            if (md_shortcut(in_txn.alu_ctrl_ie, data_1, data_2_fw2, shortcut_result)) begin
                md_result_model     = shortcut_result;
                md_busy_model       = 1'b1;
                md_shortcut_pending = 1'b1;
            end else begin
                md_pending_ctrl     = in_txn.alu_ctrl_ie;
                md_pending_a        = data_1;
                md_pending_b        = data_2_fw2;
                md_cycles_remaining = 32;
                md_busy_model       = 1'b1;
                md_shortcut_pending = 1'b0;
            end
        end else if (md_busy_snapshot) begin
            if (md_shortcut_pending) begin
                // Deferred-release cycle: covers both architectural
                // shortcuts and the final iteration of a full
                // multiply/divide. md_result was already made valid
                // the cycle md_shortcut_pending was set; this cycle
                // just drops md_busy.
                md_busy_model       = 1'b0;
                md_shortcut_pending = 1'b0;
            end else if (md_cycles_remaining > 1) begin
                md_cycles_remaining--;
            end else begin
                // count == 31 in RTL: final iteration computes
                // md_result but does NOT drop md_busy this cycle --
                // routed through the same deferred-release mechanism.
                md_result_model     = muldiv_result(md_pending_ctrl, md_pending_a, md_pending_b);
                md_shortcut_pending = 1'b1;
            end
        end

        // ------------------------------------------------------------
        // NEW: op_issued update -- mirrors MulDivUnit.v's op_issued
        // always_ff exactly, using the pre-mutation snapshots taken
        // above so this reflects the state as of the START of this
        // predict() call (same as the RTL's posedge-clk sampling):
        //   1) completing this cycle (was busy && shortcut_pending)
        //      -> re-latch to 1 only if the SAME instruction is still
        //         parked (operands match what was latched at load
        //         time), else clear to 0 so the new instruction is
        //         actually accepted
        //   2) else if muldiv_ctrl && !op_active -> set (mirrors RTL's
        //      (mul_en||div_en) && !op_issued -> set)
        //   3) else if !muldiv_ctrl -> clear (mirrors RTL's
        //      !(mul_en||div_en) -> clear)
        //   4) else -> hold (same op still in flight, not completing
        //      this cycle)
        // ------------------------------------------------------------
        if (md_busy_snapshot && md_shortcut_pending_snapshot) begin
            md_op_active = (in_txn.alu_ctrl_ie == md_active_ctrl_reg &&
                            data_1             == md_active_a_reg   &&
                            data_2_fw2         == md_active_b_reg) ? 1'b1 : 1'b0;
        end else if (is_muldiv_ctrl(in_txn.alu_ctrl_ie) && !md_op_active_snapshot) begin
            md_op_active = 1'b1;
        end else if (!is_muldiv_ctrl(in_txn.alu_ctrl_ie)) begin
            md_op_active = 1'b0;
        end
        // else: hold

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
        // Forwarding register latches the RESULT-MUX output ("result"),
        // gated on the DUT's actual stall_d/md_busy for this same cycle
        // (the real sampled RTL signals, not the model's own p.stall_d/
        // p.md_busy), exactly mirroring:
        //   always_ff @(posedge clk or negedge rst_n) begin
        //       if (!rst_n) alu_result_fw_reg <= '0;
        //       else if (!stall_d && !md_busy) alu_result_fw_reg <= result;
        //   end
        if (!in_txn.stall_d && !in_txn.md_busy)
            alu_result_fw_reg_model = p.result;

        return p;
    endfunction

endclass : ex_ref_model


//=====================================================================
// ExecuteStage Scoreboard Class (unchanged)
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

        // check_valid excludes cycles where a real load/store/muldiv is
        // still in flight -- the only cycles safe to compare.
        // branch_taken_o is included in that same window since it's a
        // pure combinational function of alu_ctrl_ie/data_1/data_2 with
        // no extra timing dependency of its own.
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
            check_field("branch_taken_o",        t.branch_taken_o,        p.branch_taken_o);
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
        check_no_x_bit("branch_taken_o", t.branch_taken_o);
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
