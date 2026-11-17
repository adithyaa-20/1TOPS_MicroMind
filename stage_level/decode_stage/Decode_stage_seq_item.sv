//==========================================================================
// decode_stage_seq_item.sv
// Transaction driven onto the decode-stage boundary inputs.
// Bundles the "instruction being decoded now" fields (instr_out) together
// with the "in-flight writeback" fields (result_ex/reg_wr_ie/reg_wr_commit/
// rd_ie) since both arrive on the same clock edge, even though they
// represent two different points in the pipeline.
//==========================================================================
class decode_stage_seq_item extends uvm_sequence_item;

    rand bit [31:0] instr_out;
    rand bit [31:0] result_ex;
    rand bit        reg_wr_ie;
    rand bit        reg_wr_commit;
    rand bit [4:0]  rd_ie;

    `uvm_object_utils_begin(decode_stage_seq_item)
        `uvm_field_int(instr_out,     UVM_ALL_ON)
        `uvm_field_int(result_ex,     UVM_ALL_ON)
        `uvm_field_int(reg_wr_ie,     UVM_ALL_ON)
        `uvm_field_int(reg_wr_commit, UVM_ALL_ON)
        `uvm_field_int(rd_ie,         UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "decode_stage_seq_item");
        super.new(name);
    endfunction

    // basic sanity constraint - keep rd_ie in valid register range
    constraint c_rd_ie_range { rd_ie inside {[0:31]}; }

    // reg_wr_commit is a sub-cycle pulse that can only occur while
    // reg_wr_ie is held high (see RTL comment on DecodeStage's
    // reg_wr_commit port) - never independently.
    constraint c_commit_subset_of_ie { reg_wr_commit -> reg_wr_ie; }

    // constrain instr_out[6:0] (opcode field) to valid RV32I opcodes
    // so all immediate-encoding types (I/S/B/U/J) get exercised
    rand bit [6:0] c_opcode;
rand bit [6:0] c_fn7;

constraint c_opcode_dist {
    c_opcode dist {
        7'b0110011 := 20, // R-type - weighted up for M-ext exposure
        7'b0010011 := 10, 7'b0000011 := 10, 7'b1100111 := 10,
        7'b0100011 := 10, 7'b1100011 := 10, 7'b0110111 := 10,
        7'b0010111 := 10, 7'b1101111 := 10,
        7'b1110011 := 15  // OPCODE_SYSTEM - covers ECALL/EBREAK/MRET/CSR variants
    };
}

constraint c_fn7_dist {
    c_fn7 dist {
        7'b0000001 := 35, // FUNCT7_MEXT
        7'b0000000 := 25, // FUNCT7_NORMAL
        7'b0100000 := 25, // FUNCT7_ALT
        [7'b0000010:7'b0011111] :/ 1, // illegal fn_7 - other values
        [7'b0100001:7'b1111111] :/ 1
    };
}

rand bit [2:0] c_fn3;
constraint c_fn3_dist {
    c_fn3 dist {
        3'b000 := 30, // legal JALR
        [3'b001:3'b111] :/ 1 // illegal JALR fn_3 values
    };
}
constraint c_bind_fn3 {
    if (c_opcode == 7'b1100111) {
        instr_out[14:12] == c_fn3;
    }
    // SYSTEM: weight fn_3 so the reserved/illegal FUNCT3_4 encoding
    // (op_code_id falls to OPCODE_DEFAULT, see ControlUnit.v ~line 519)
    // gets exercised, alongside the legal ECALL/EBREAK/MRET/CSR variants.
    if (c_opcode == 7'b1110011) {
        instr_out[14:12] dist {
            3'b000 := 15, // ECALL/EBREAK/MRET
            3'b001 := 12, 3'b010 := 12, 3'b011 := 12, // CSR reg-source
            3'b100 := 15, // reserved/illegal - FUNCT3_4
            3'b101 := 12, 3'b110 := 12, 3'b111 := 12  // CSR imm-source
        };
    }
}
// opcode bind is unconditional and total
constraint c_bind_opcode {
    instr_out[6:0] == c_opcode;
}

// fn7 bind ONLY applies when opcode is R-type — leaves [31:25] free
// for S/B/U/J immediate coverage otherwise
constraint c_bind_fn7 {
    if (c_opcode == 7'b0110011 || c_opcode == 7'b0010011) {
        // R-type: fn_7 selects ALU/M-ext/ALT op. I-type shift (SLLI/SRLI/SRAI):
        // fn_7 selects normal vs arithmetic shift on FUNCT3_5.
        instr_out[31:25] == c_fn7;
    }
}

rand bit [11:0] c_sys_imm;
constraint c_sys_imm_dist {
    c_sys_imm dist {
        12'h000 := 30, // ECALL
        12'h001 := 30, // EBREAK
        12'h302 := 30, // MRET
        [12'h002:12'h301] :/ 1,
        [12'h303:12'hFFF] :/ 1
    };
}
constraint c_bind_sys_imm {
    if (c_opcode == 7'b1110011) {
        instr_out[31:20] == c_sys_imm;
    }
}
constraint c_solve_order {
    solve c_opcode before c_fn7;
    solve c_opcode before c_sys_imm;
    solve c_opcode before c_fn3;
}
endclass : decode_stage_seq_item
