`ifndef IDIEREGSITER_SEQ_ITEM_SV
`define IDIEREGSITER_SEQ_ITEM_SV

// ============================================================
// FILE    : IdIeRegister_seq_item.sv
// DUT     : IdIeRegister
// PURPOSE : Transaction item — mirrors every DUT port exactly.
//           Input fields are rand; output fields are set by
//           the monitor after sampling; expected fields are
//           computed by the scoreboard golden model.
//
// Port widths match the RTL parameters:
//   OP_CODE_W=7  FN_3_W=3  RESULT_SRC_W=3  ALU_CTRL_W=6
//i  DATA_W=32    RD_W=5
// ============================================================

// Operation mode — decoded from rst_n_val / id_ie_flush
typedef enum logic [1:0] {
    MODE_RESET  = 2'b00,   // rst_n asserted (async clear)
    MODE_FLUSH  = 2'b01,   // id_ie_flush=1 and rst_n=1
    MODE_NORMAL = 2'b10    // normal register capture
} idiereq_mode_e;

class IdIeRegister_seq_item extends uvm_sequence_item;

   

    // ── Randomisable INPUT fields ─────────────────────────────
    rand logic [6:0]  op_code_id;
    rand logic [2:0]  fn_3_id;
    rand logic [2:0]  result_src_id;
    rand logic        mem_wr_id;
    rand logic        mem_r_id;
    rand logic [5:0]  alu_ctrl_id;
    rand logic        alu_src_id;
    rand logic        reg_wr_id;
    rand logic [31:0] rd_1_id;
    rand logic [31:0] rd_2_id;
    rand logic [4:0]  rd_id;
    rand logic [31:0] pc_out_id;
    rand logic [31:0] imm_ex_id;
    rand logic [31:0] pc_next_id;

    // Control lines (also rand so sequences can constrain them)
    rand logic        id_ie_flush;
    rand logic        rst_n_val;   // name avoids clash with interface signal

    // ── DUT OUTPUT fields (populated by monitor) ─────────────
    logic [6:0]  op_code_ie;
    logic [2:0]  fn_3_ie;
    logic [2:0]  result_src_ie;
    logic        mem_wr_ie;
    logic        mem_r_ie;
    logic [5:0]  alu_ctrl_ie;
    logic        alu_src_ie;
    logic        reg_wr_ie;
    logic [31:0] rd_1_ie;
    logic [31:0] rd_2_ie;
    logic [4:0]  rd_ie;
    logic [31:0] pc_out_ie;
    logic [31:0] imm_ex_ie;
    logic [31:0] pc_next_ie;

    // ── EXPECTED output fields (set by scoreboard) ───────────
    logic [6:0]  exp_op_code_ie;
    logic [2:0]  exp_fn_3_ie;
    logic [2:0]  exp_result_src_ie;
    logic        exp_mem_wr_ie;
    logic        exp_mem_r_ie;
    logic [5:0]  exp_alu_ctrl_ie;
    logic        exp_alu_src_ie;
    logic        exp_reg_wr_ie;
    logic [31:0] exp_rd_1_ie;
    logic [31:0] exp_rd_2_ie;
    logic [4:0]  exp_rd_ie;
    logic [31:0] exp_pc_out_ie;
    logic [31:0] exp_imm_ex_ie;
    logic [31:0] exp_pc_next_ie;

    // ── Decoded mode tag ─────────────────────────────────────
    idiereq_mode_e op_mode;

    // ── Transaction metadata ─────────────────────────────────
    int unsigned   trans_id;
    time           timestamp;

    // ─────────────────────────────────────────────────────────
    // UVM FIELD AUTOMATION
    // ─────────────────────────────────────────────────────────
    `uvm_object_utils_begin(IdIeRegister_seq_item)
        // inputs
        `uvm_field_int(op_code_id,    UVM_ALL_ON)
        `uvm_field_int(fn_3_id,       UVM_ALL_ON)
        `uvm_field_int(result_src_id, UVM_ALL_ON)
        `uvm_field_int(mem_wr_id,     UVM_ALL_ON)
        `uvm_field_int(mem_r_id,      UVM_ALL_ON)
        `uvm_field_int(alu_ctrl_id,   UVM_ALL_ON)
        `uvm_field_int(alu_src_id,    UVM_ALL_ON)
        `uvm_field_int(reg_wr_id,     UVM_ALL_ON)
        `uvm_field_int(rd_1_id,       UVM_ALL_ON)
        `uvm_field_int(rd_2_id,       UVM_ALL_ON)
        `uvm_field_int(rd_id,         UVM_ALL_ON)
        `uvm_field_int(pc_out_id,     UVM_ALL_ON)
        `uvm_field_int(imm_ex_id,     UVM_ALL_ON)
        `uvm_field_int(pc_next_id,    UVM_ALL_ON)
        `uvm_field_int(id_ie_flush,   UVM_ALL_ON)
        `uvm_field_int(rst_n_val,     UVM_ALL_ON)
        // outputs
        `uvm_field_int(op_code_ie,    UVM_ALL_ON)
        `uvm_field_int(fn_3_ie,       UVM_ALL_ON)
        `uvm_field_int(result_src_ie, UVM_ALL_ON)
        `uvm_field_int(mem_wr_ie,     UVM_ALL_ON)
        `uvm_field_int(mem_r_ie,      UVM_ALL_ON)
        `uvm_field_int(alu_ctrl_ie,   UVM_ALL_ON)
        `uvm_field_int(alu_src_ie,    UVM_ALL_ON)
        `uvm_field_int(reg_wr_ie,     UVM_ALL_ON)
        `uvm_field_int(rd_1_ie,       UVM_ALL_ON)
        `uvm_field_int(rd_2_ie,       UVM_ALL_ON)
        `uvm_field_int(rd_ie,         UVM_ALL_ON)
        `uvm_field_int(pc_out_ie,     UVM_ALL_ON)
        `uvm_field_int(imm_ex_ie,     UVM_ALL_ON)
        `uvm_field_int(pc_next_ie,    UVM_ALL_ON)
        `uvm_field_enum(idiereq_mode_e, op_mode, UVM_ALL_ON)
        `uvm_field_int(trans_id,      UVM_ALL_ON)
    `uvm_object_utils_end

    // ─────────────────────────────────────────────────────────
    // DEFAULT CONSTRAINTS
    // ─────────────────────────────────────────────────────────

    // rst_n high by default — sequences disable this for reset
    constraint rst_n_default_c {
        rst_n_val == 1'b1;
    }

    // flush off by default
    constraint flush_off_c {
        id_ie_flush == 1'b0;
    }

    // op_code must be a valid RV32IM encoding
    constraint valid_opcode_c {
        op_code_id inside {
            7'b011_0011,   // R-type / M-ext
            7'b001_0011,   // I-arith
            7'b000_0011,   // LOAD
            7'b010_0011,   // STORE
            7'b110_0011,   // BRANCH
            7'b110_1111,   // JAL
            7'b110_0111,   // JALR
            7'b011_0111,   // LUI
            7'b001_0111,   // AUIPC
            7'b111_0011    // SYSTEM
        };
    }

    // result_src within defined 3-bit encoding
    constraint valid_result_src_c {
        result_src_id inside {3'b000, 3'b001, 3'b010,
                              3'b011, 3'b100, 3'b110};
    }

    // PC must be 4-byte aligned
    constraint pc_align_c {
        pc_out_id[1:0]  == 2'b00;
        pc_next_id[1:0] == 2'b00;
    }

    // ─────────────────────────────────────────────────────────
    // CONSTRUCTOR
    // ─────────────────────────────────────────────────────────
    function new(string name = "IdIeRegister_seq_item");
        super.new(name);
        rst_n_val   = 1'b1;
        id_ie_flush = 1'b0;
        op_mode     = MODE_NORMAL;
        trans_id    = 0;
    endfunction

    // ─────────────────────────────────────────────────────────
    // HELPER : decode op_mode from current field values
    // ─────────────────────────────────────────────────────────
    function idiereq_mode_e get_mode();
        if (!rst_n_val)  return MODE_RESET;
        if (id_ie_flush) return MODE_FLUSH;
        return MODE_NORMAL;
    endfunction

    // ─────────────────────────────────────────────────────────
    // HELPER : true when all 14 outputs are zero
    // ─────────────────────────────────────────────────────────
    function bit outputs_are_zero();
        return ( op_code_ie    == 7'h0   &&
                 fn_3_ie       == 3'h0   &&
                 result_src_ie == 3'h0   &&
                 mem_wr_ie     == 1'b0   &&
                 mem_r_ie      == 1'b0   &&
                 alu_ctrl_ie   == 6'h0   &&
                 alu_src_ie    == 1'b0   &&
                 reg_wr_ie     == 1'b0   &&
                 rd_1_ie       == 32'h0  &&
                 rd_2_ie       == 32'h0  &&
                 rd_ie         == 5'h0   &&
                 pc_out_ie     == 32'h0  &&
                 imm_ex_ie     == 32'h0  &&
                 pc_next_ie    == 32'h0 );
    endfunction

    // ─────────────────────────────────────────────────────────
    // DISPLAY
    // ─────────────────────────────────────────────────────────
    virtual function string convert2string();
        return $sformatf(
            "\n[IdIeReg tx#%0d  @%0t  mode=%s]\
             \n  rst_n=%0b flush=%0b\
             \n  op_code_id=0x%02h  fn_3_id=0x%01h  result_src_id=0x%01h\
             \n  alu_ctrl_id=0x%02h  alu_src_id=%0b  reg_wr_id=%0b\
             \n  mem_wr_id=%0b  mem_r_id=%0b\
             \n  rd_1_id=0x%08h  rd_2_id=0x%08h  rd_id=x%0d\
             \n  pc_out_id=0x%08h  imm_ex_id=0x%08h  pc_next_id=0x%08h\
             \n  --- outputs ---\
             \n  op_code_ie=0x%02h  fn_3_ie=0x%01h  alu_ctrl_ie=0x%02h\
             \n  rd_1_ie=0x%08h  rd_2_ie=0x%08h  rd_ie=x%0d\
             \n  pc_out_ie=0x%08h  imm_ex_ie=0x%08h  pc_next_ie=0x%08h",
            trans_id, timestamp, op_mode.name(),
            rst_n_val, id_ie_flush,
            op_code_id,  fn_3_id,  result_src_id,
            alu_ctrl_id, alu_src_id, reg_wr_id,
            mem_wr_id,   mem_r_id,
            rd_1_id, rd_2_id, rd_id,
            pc_out_id, imm_ex_id, pc_next_id,
            op_code_ie,  fn_3_ie,  alu_ctrl_ie,
            rd_1_ie, rd_2_ie, rd_ie,
            pc_out_ie, imm_ex_ie, pc_next_ie
        );
    endfunction

endclass : IdIeRegister_seq_item

`endif // IDIEREGSITER_SEQ_ITEM_SV
