#!/usr/bin/env python3
"""
restore_ex_ref_model.py

Fixes: Error-[SE] Syntax error, "token 'ex_ref_model' should be a valid
type", ExecuteStage_scoreboard.sv line 12.

ROOT CAUSE:
    class ex_scoreboard declares/uses `ex_ref_model model;`, but the
    class definitions for ex_predicted_txn and ex_ref_model that used
    to precede it in this file are missing from the current copy of
    ExecuteStage_scoreboard.sv. VCS therefore doesn't know what
    ex_ref_model is when it parses line 12.

WHY NOT JUST RESTORE FROM ExecuteStage_scoreboard.sv.bak_orig:
    That backup predates several documented fixes and contains two
    real bugs relative to the actual RTL:
      1. FW_1/FW_2 forwarding muxes are inverted (fw_1=1 should select
         the forwarded ALU result, not rd_1_ie -- bak_orig has it
         backwards, opposite of ExecuteStage.sv's
         `assign data_1 = (!fw_1_ie) ? rd_1_ie : alu_result_fw_reg;`).
      2. Same inversion on the alu_src_ie mux for data_2.
    It also predates fixes #1/#5/#6/#7/#8 (JAL-unconditional pc_src_fn,
    md_shortcut_pending deferred-release timing, RESULT_MEM/stall_d
    check_valid exclusions, and md_req plumbing).

WHAT THIS SCRIPT DOES:
    Inserts the CORRECT, fully-fixed ex_predicted_txn and ex_ref_model
    class definitions immediately before "class ex_scoreboard" in
    ExecuteStage_scoreboard.sv, and adds the missing
    check_no_x_bit("md_req", t.md_req) call inside ex_scoreboard::write()
    right after the existing check_no_x_bit("md_busy", ...) line, since
    ex_out_txn already carries md_req but nothing currently checks it
    for X/Z.

    A timestamped .bak copy is written before any change is made.

USAGE:
    python3 restore_ex_ref_model.py [path/to/ExecuteStage_scoreboard.sv]

If no path is given, looks for ExecuteStage_scoreboard.sv in the
current directory.
"""

import sys
import shutil
import datetime
from pathlib import Path

REF_MODEL_BLOCK = '''//=====================================================================
// ExecuteStage_scoreboard -- reference model (Section 3.2) + the
// scoreboard that compares its predictions against DUT-observed
// outputs (Section 3.1/9.2).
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

        data_1     = in_txn.fw_1 ? alu_result_fw_reg_model : in_txn.rd_1_ie ;
        data_2_fw2 = in_txn.fw_2 ? alu_result_fw_reg_model : in_txn.rd_2_ie ;
        data_2     = in_txn.alu_src_ie ? in_txn.imm_ex_ie : data_2_fw2 ;

        alu_result   = alu_op(in_txn.alu_ctrl_ie, data_1, data_2);
        branch_taken = branch_taken_fn(in_txn.alu_ctrl_ie, data_1, data_2);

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
                md_busy_model       = 1'b0;
                md_shortcut_pending = 1'b0;
            end else if (md_cycles_remaining > 1) begin
                md_cycles_remaining--;
            end else begin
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


'''

TARGET_ANCHOR = "//=====================================================================\n// ExecuteStage Scoreboard Class\n//=====================================================================\nclass ex_scoreboard extends uvm_scoreboard;"

MD_BUSY_LINE = '        check_no_x_bit("md_busy", t.md_busy);\n'
MD_REQ_LINE = ('        // NEW (fix #8): ExecuteStage exposes MulDivUnit\'s md_req as a\n'
               '        // new top-level output. X/Z-only for now -- no check_field()\n'
               '        // equality check until md_req\'s real RTL semantics are confirmed\n'
               '        // from MulDivUnit.v source or a waveform capture.\n'
               '        check_no_x_bit("md_req", t.md_req);\n')


def main():
    target = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("ExecuteStage_scoreboard.sv")

    if not target.is_file():
        print(f"ERROR: file not found: {target}")
        sys.exit(1)

    text = target.read_text()

    if "class ex_ref_model" in text:
        print(f"ex_ref_model already present in {target} -- nothing to restore.")
        print("(If you're still seeing the syntax error, check for a different "
              "cause, e.g. compile-order in the filelist.)")
        sys.exit(0)

    if TARGET_ANCHOR not in text:
        print("ERROR: could not find the expected 'class ex_scoreboard' anchor "
              f"verbatim in {target}.")
        print("The file may have diverged further from what this script expects. "
              "Paste the current file content and the script can be updated.")
        sys.exit(2)

    backup = target.with_suffix(
        target.suffix + f".bak.{datetime.datetime.now():%Y%m%d%H%M%S}"
    )
    shutil.copy2(target, backup)

    patched = text.replace(TARGET_ANCHOR, REF_MODEL_BLOCK + TARGET_ANCHOR)

    if MD_BUSY_LINE in patched and MD_REQ_LINE.split("\n")[-2] not in patched:
        patched = patched.replace(MD_BUSY_LINE, MD_BUSY_LINE + MD_REQ_LINE)
        md_req_note = "and added the missing md_req X/Z check"
    else:
        md_req_note = "(md_req X/Z check line not auto-inserted -- check manually)"

    target.write_text(patched)

    print(f"Patched: {target}")
    print(f"Backup saved to: {backup}")
    print(f"Restored ex_predicted_txn + ex_ref_model class definitions, {md_req_note}.")
    print()
    print("Next: recompile and re-run the regression.")


if __name__ == "__main__":
    main()
