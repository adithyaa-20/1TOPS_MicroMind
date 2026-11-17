//==========================================================================
// decode_stage_scoreboard.sv
// Reference model for the full decode stage: given instr_out (+ writeback
// bypass info), predicts every DecodeStage output and compares against
// what decode_stage_monitor actually observed.
//
// NOTE: block-level scoreboards (InstructionDecoder_scoreboard,
// ControlUnit_scoreboard, RegisterFile_scoreboard, extend_unit's
// scoreboard) are NOT instantiated here. This scoreboard owns the
// whole-stage reference model itself; it may internally call reusable
// prediction functions if the block-level scoreboards expose any as
// static/automatic functions, but it does not instantiate those classes.
//==========================================================================
class decode_stage_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(decode_stage_scoreboard)

    uvm_analysis_imp #(decode_stage_mon_item, decode_stage_scoreboard) item_export;

    int unsigned num_checked;
    int unsigned num_errors;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        item_export = new("item_export", this);
    endfunction

    // -----------------------------------------------------------
    // Called automatically whenever decode_stage_monitor.ap.write()
    // fires - one full stage snapshot per call.
    // -----------------------------------------------------------
    function void write(decode_stage_mon_item tr);
        bit [6:0]  exp_op_code, exp_op_code_id;
        bit [2:0]  exp_fn_3, exp_fn_3_id;
        bit [6:0]  exp_fn_7;
        bit [4:0]  exp_rs_1, exp_rs_2, exp_rd, exp_rd_id, exp_zimm;
        bit [31:0] exp_imm, exp_imm_ex_id;
        bit [31:0] exp_rd_1_id, exp_rd_2_id;
        bit        exp_illegal_inst, exp_ecall, exp_ebreak, exp_csr_enable, exp_mret, exp_csr_imm_sel;
        bit [11:0] exp_csr_addr;
        bit [2:0]  exp_funct3;
        bit        exp_use_rs1, exp_use_rs2;
        bit [2:0]  exp_result_src_id;
        bit        exp_mem_wr_id, exp_mem_r_id, exp_reg_wr_id, exp_alu_src_id;
        bit [5:0]  exp_alu_ctrl_id;

        num_checked++;

        // -------------------------------------------------------
        // TODO: decode instr_out fields exactly like
        // InstructionDecoder RTL does (op_code/fn_3/fn_7/rs_1/rs_2/rd/imm)
        // -------------------------------------------------------
        exp_op_code = tr.instr_out[6:0];
        exp_fn_3    = tr.instr_out[14:12];
        exp_rs_1    = tr.instr_out[19:15];
        exp_rs_2    = tr.instr_out[24:20];
        exp_fn_7    = tr.instr_out[31:25];

        // rd (instr_out[11:7]) is only a valid destination-register field
        // for R/I/U/J-type opcodes. For S-type and B-type instructions,
        // bits [11:7] are part of the immediate, not rd - InstructionDecoder.v
        // correctly leaves rd at its default (0) for those opcodes, so the
        // reference model must mirror that instead of always slicing [11:7].
        case (exp_op_code)
            7'b0110011, // R-type
            7'b0010011, // I-type (ALU-immediate)
            7'b0000011, // I-type (loads)
            7'b0110111, // U-type (LUI)
            7'b0010111, // U-type (AUIPC)
            7'b1101111: // J-type (JAL)
                exp_rd = tr.instr_out[11:7];
            7'b1100111: // I-type (JALR) - only legal when fn_3 == 0
                exp_rd = (exp_fn_3 == 3'b000) ? tr.instr_out[11:7] : '0;
            7'b1110011: // SYSTEM - InstructionDecoder.v assigns rd = inst_out[11:7]
                         // unconditionally, before branching on fn_3, so rd is
                         // valid even for the reserved FUNCT3_4 (illegal) case.
                exp_rd = tr.instr_out[11:7];
            default:
                exp_rd = '0; // S-type, B-type: no rd field
        endcase

        // direct combinational assigns from DecodeStage.sv itself
        exp_csr_addr = tr.instr_out[31:20];
        exp_funct3   = tr.instr_out[14:12];

        // -------------------------------------------------------
        // TODO: mirror ControlUnit decode table for result_src/
        // mem_wr/mem_r/alu_ctrl/alu_src/reg_wr/use_rs1/use_rs2/imm_src
        // based on exp_op_code/exp_fn_3/exp_fn_7
        // -------------------------------------------------------

        // -------------------------------------------------------
        // TODO: mirror ExtendUnit immediate-generation logic based
        // on imm_src and raw instr_out bits -> exp_imm_ex_id
        // -------------------------------------------------------

        // -------------------------------------------------------
        // TODO: RegisterFile read-port model. rd1/rd2 depend on the
        // scoreboard's own shadow register file, updated whenever a
        // writeback actually commits on a previous cycle.
        //
        // IMPORTANT (post reg_wr_commit RTL change): DecodeStage.sv now
        // gates RegisterFile.reg_wr with reg_wr_commit, NOT reg_wr_ie.
        // reg_wr_ie is held high for every cycle of a multi-cycle
        // MUL/DIV/load-store stall; reg_wr_commit is the single-cycle
        // qualified pulse. The shadow model below MUST key off
        // tr.reg_wr_commit (now available on decode_stage_mon_item),
        // not tr.reg_wr_ie, or it will over-write the shadow regfile on
        // every stall cycle.
        //
        // Needs a local array[32] of bit[31:0] maintained across write()
        // calls, e.g.:
        //
        //   bit [31:0] shadow_rf[32];  // class member
        //   ...
        //   // read BEFORE applying this cycle's write, matching
        //   // RegisterFile.v's actual read/write ordering - confirm
        //   // against RegisterFile.v whether it has same-address
        //   // write-then-read bypass behavior before finalizing this.
        //   exp_rd_1_id = shadow_rf[exp_rs_1];
        //   exp_rd_2_id = shadow_rf[exp_rs_2];
        //
        //   if (tr.reg_wr_commit && tr.rd_ie != 5'd0)
        //       shadow_rf[tr.rd_ie] = tr.result_ex;
        // -------------------------------------------------------

        // op_code_id passthrough, except:
        //  - JALR must gate to 0 (illegal) when fn_3 != FUNCT3_0
        //  - SYSTEM must gate to 0 (illegal) when fn_3 == FUNCT3_4 (reserved,
        //    InstructionDecoder.v's SYSTEM branch has no case for this fn_3,
        //    so op_code stays at OPCODE_DEFAULT)
        exp_op_code_id = ((exp_op_code == 7'b1100111 && exp_fn_3 != 3'b000) ||           // JALR, bad fn_3
                   (exp_op_code == 7'b1110011) ||                                 // SYSTEM — op_code intentionally not propagated
                   !(exp_op_code inside {7'b0110011,   // R-type
                                          7'b0010011,   // I-type ALU
                                          7'b0000011,   // Load
                                          7'b1100111,   // JALR
                                          7'b0100011,   // Store
                                          7'b1100011,   // Branch
                                          7'b0110111,   // LUI
                                          7'b0010111,   // AUIPC
                                          7'b1101111,   // JAL
                                          7'b1110011})) // SYSTEM
                  ? '0 : exp_op_code;
        exp_fn_3_id    = exp_fn_3;
        exp_rd_id      = exp_rd;

        // -------------------------------------------------------
        // Compare - uncomment/extend once TODOs above are filled in
        // -------------------------------------------------------
        if (tr.op_code_id !== exp_op_code_id) begin
            num_errors++;
            `uvm_error("SB", $sformatf(
                "op_code_id mismatch: exp=%0h act=%0h", exp_op_code_id, tr.op_code_id))
        end

        if (tr.rd_id !== exp_rd_id) begin
            num_errors++;
            `uvm_error("SB", $sformatf(
                "rd_id mismatch: exp=%0h act=%0h", exp_rd_id, tr.rd_id))
        end

        if (tr.csr_addr !== exp_csr_addr) begin
            num_errors++;
            `uvm_error("SB", $sformatf(
                "csr_addr mismatch: exp=%0h act=%0h", exp_csr_addr, tr.csr_addr))
        end

        // TODO: add remaining field comparisons once reference model
        // TODOs above are completed (result_src_id, mem_wr_id, mem_r_id,
        // alu_ctrl_id, alu_src_id, reg_wr_id, imm_ex_id, rd_1_id, rd_2_id,
        // illegal_inst, ecall, ebreak, csr_enable, mret, use_rs1, use_rs2)
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("SB", $sformatf(
            "decode_stage_scoreboard: checked=%0d errors=%0d",
            num_checked, num_errors), UVM_LOW)
    endfunction

endclass : decode_stage_scoreboard
