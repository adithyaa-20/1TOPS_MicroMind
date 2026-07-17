//==========================================================================
// decode_stage_coverage.sv
// Cross-coverage spanning multiple blocks - cannot exist at block level.
// Block-level covergroups (InstructionDecoder_coverage, ControlUnit_
// coverage, RegisterFile_coverage, extend_unit_coverage) remain reused
// as-is inside their own agents; this file adds only the NEW crosses.
//==========================================================================
class decode_stage_coverage extends uvm_subscriber #(decode_stage_mon_item);
    `uvm_component_utils(decode_stage_coverage)

    decode_stage_mon_item tr;

    covergroup cg_decode_stage;
        option.per_instance = 1;

        cp_op_code_id: coverpoint tr.op_code_id {
            bins b_rtype   = {7'b0110011}; // OPCODE_RTYPE
            bins b_itype   = {7'b0010011}; // OPCODE_ITYPE
            bins b_ltype   = {7'b0000011}; // OPCODE_LTYPE
            bins b_stype   = {7'b0100011}; // OPCODE_STYPE
            bins b_btype   = {7'b1100011}; // OPCODE_BTYPE
            bins b_lui     = {7'b0110111}; // OPCODE_LUI
            bins b_auipc   = {7'b0010111}; // OPCODE_AUIPC
            bins b_jal     = {7'b1101111}; // OPCODE_JAL
            bins b_jalr    = {7'b1100111}; // OPCODE_JALR
            bins b_system  = {7'b1110011}; // OPCODE_SYSTEM
            bins b_default = {7'b0000000}; // OPCODE_DEFAULT / illegal
            // op_code_id is only ever assigned one of the above 11
            // values by ControlUnit.v (see OPCODE_* defines in
            // header.vh); all other 7-bit encodings are structurally
            // unreachable, so no illegal_bins / default catch-all
            // is needed here - anything else would indicate a real bug.
        }

        cp_reg_wr_id: coverpoint tr.reg_wr_id {
            bins wr_active   = {1};
            bins wr_inactive = {0};
        }

        cp_mem_wr_id: coverpoint tr.mem_wr_id {
            bins mem_write = {1};
            bins mem_none  = {0};
        }

        cp_illegal_inst: coverpoint tr.illegal_inst {
            bins legal   = {0};
            bins illegal = {1};
        }

        cp_writeback_bypass: coverpoint tr.reg_wr_ie {
            bins bypass_active   = {1};
            bins bypass_inactive = {0};
        }

        // cross: does a decode-time read collide with a same-cycle
        // writeback to the same register (rd_ie)? - stage-level only,
        // impossible to observe from any single block in isolation
        cx_decode_writeback_hazard: cross cp_reg_wr_id, cp_writeback_bypass;

        // cx_mem_op_illegal: [mem_write] x [illegal] is structurally
        // unreachable. mem_wr is only asserted in control_unit.v's STORE
        // branch, gated on op_code == 7'b0100011. illegal_inst is only
        // asserted in inst_decoder.v's else-catchall, which fires when
        // op_code matches none of the 7 recognized opcodes - and
        // 7'b0100011 (STORE) IS one of those recognized opcodes. A store
        // can therefore never be flagged illegal; this bin can never be
        // hit by any stimulus. Verified against RTL 2026-07-14.
        cx_mem_op_illegal: cross cp_mem_wr_id, cp_illegal_inst {
            ignore_bins unreachable_store_illegal =
                binsof(cp_mem_wr_id) intersect {1} &&
                binsof(cp_illegal_inst) intersect {1};
        }
    endgroup

    function new(string name, uvm_component parent);
        super.new(name, parent);
        cg_decode_stage = new();
    endfunction

    function void write(decode_stage_mon_item t);
        tr = t;
        cg_decode_stage.sample();
    endfunction

endclass : decode_stage_coverage
