`ifndef IDIEREGISTER_SEQ_ITEM_SV
`define IDIEREGISTER_SEQ_ITEM_SV

class IdIeRegister_seq_item extends uvm_sequence_item;

    parameter OP_CODE_W    = 7;
    parameter FN_3_W       = 3;
    parameter RESULT_SRC_W = 3;
    parameter ALU_CTRL_W   = 6;
    parameter DATA_W       = 32;
    parameter RD_W         = 5;

    //==========================
    // ID stage inputs
    //==========================
    rand bit [OP_CODE_W-1:0]    op_code_id;
    rand bit [FN_3_W-1:0]       fn_3_id;
    rand bit [RESULT_SRC_W-1:0] result_src_id;
    rand bit                    mem_wr_id;
    rand bit                    mem_r_id;
    rand bit [ALU_CTRL_W-1:0]   alu_ctrl_id;
    rand bit                    alu_src_id;
    rand bit                    reg_wr_id;
    rand bit [DATA_W-1:0]       rd_1_id;
    rand bit [DATA_W-1:0]       rd_2_id;
    rand bit [RD_W-1:0]         rd_id;
    rand bit [DATA_W-1:0]       pc_out_id;
    rand bit [DATA_W-1:0]       imm_ex_id;
    rand bit [DATA_W-1:0]       pc_next_id;
    rand bit                    fw_1_id;   // <-- new
    rand bit                    fw_2_id;   // <-- new

    //==========================
    // Control knobs
    //==========================
    rand bit                    id_ie_flush;
    rand bit                    id_ie_stall;

    //==========================
    // EX stage outputs (filled in by monitor only; never randomized)
    //==========================
    bit [OP_CODE_W-1:0]    op_code_ie;
    bit [FN_3_W-1:0]       fn_3_ie;
    bit [RESULT_SRC_W-1:0] result_src_ie;
    bit                    mem_wr_ie;
    bit                    mem_r_ie;
    bit [ALU_CTRL_W-1:0]   alu_ctrl_ie;
    bit                    alu_src_ie;
    bit                    reg_wr_ie;
    bit [DATA_W-1:0]       rd_1_ie;
    bit [DATA_W-1:0]       rd_2_ie;
    bit [RD_W-1:0]         rd_ie;
    bit [DATA_W-1:0]       pc_out_ie;
    bit [DATA_W-1:0]       imm_ex_ie;
    bit [DATA_W-1:0]       pc_next_ie;
    bit                    fw_1_ie;   // <-- new
    bit                    fw_2_ie;   // <-- new
    bit                    reg_wr_commit;
    bit                    rst_n_sampled;

    //==========================
    // Weighting knobs (sequence-level directed control)
    //==========================
    int unsigned flush_weight = 1;
    int unsigned stall_weight = 1;
    int unsigned normal_weight = 8;

    `uvm_object_utils_begin(IdIeRegister_seq_item)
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
        `uvm_field_int(fw_1_id,       UVM_ALL_ON)
        `uvm_field_int(fw_2_id,       UVM_ALL_ON)
        `uvm_field_int(id_ie_flush,   UVM_ALL_ON)
        `uvm_field_int(id_ie_stall,   UVM_ALL_ON)
    `uvm_object_utils_end

    // flush/stall are mutually favored to be exclusive most of the time so
    // that directed crosses (flush, stall, flush+stall, neither) all appear
    // under the base distribution without needing a dedicated sequence.
    constraint c_flush_stall_dist {
        {id_ie_flush, id_ie_stall} dist {
            2'b00 :/ normal_weight,
            2'b01 :/ stall_weight,
            2'b10 :/ flush_weight,
            2'b11 :/ 1
        };
    }

    constraint c_rd_valid { rd_id inside {[0:31]}; }

    function new(string name = "IdIeRegister_seq_item");
        super.new(name);
    endfunction

    function string convert2str();
        return $sformatf("op_code_id=0x%0h fn_3_id=0x%0h result_src_id=0x%0h mem_wr_id=%0b mem_r_id=%0b alu_ctrl_id=0x%0h alu_src_id=%0b reg_wr_id=%0b rd_1_id=0x%0h rd_2_id=0x%0h rd_id=%0d pc_out_id=0x%0h imm_ex_id=0x%0h pc_next_id=0x%0h fw_1_id=%0b fw_2_id=%0b flush=%0b stall=%0b",
            op_code_id, fn_3_id, result_src_id, mem_wr_id, mem_r_id, alu_ctrl_id,
            alu_src_id, reg_wr_id, rd_1_id, rd_2_id, rd_id, pc_out_id, imm_ex_id,
            pc_next_id, fw_1_id, fw_2_id, id_ie_flush, id_ie_stall);
    endfunction

endclass

`endif
