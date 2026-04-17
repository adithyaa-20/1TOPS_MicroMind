`ifndef EXTEND_UNIT_SEQ_ITEM_SV
`define EXTEND_UNIT_SEQ_ITEM_SV
 
// ============================================================
// FILE    : extend_unit_seq_item.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// PURPOSE : Transaction for the extend_unit block
//           Extends riscv_base_seq_item — inherits all common
//           fields (actual, expected, pass, instr, opcode …)
//           Adds 3 extend-unit-specific fields:
//             imm[31:7]    — immediate bits from instruction
//             imm_src[2:0] — type selector
//             imm_ex[31:0] — DUT output (captured by monitor)
// ============================================================
 
 
class extend_unit_seq_item extends riscv_base_seq_item;
 
    // ── Extend-unit specific fields ───────────────────────────
    // imm uses [31:7] indices to match DUT port directly.
    // This avoids any index-translation in the golden model.
    rand bit [31:7] imm;        // instr[31:7] — 25 stimulus bits
    rand bit [2:0]  imm_src;    // immediate type selector
    bit      [31:0] imm_ex;     // DUT output — filled by monitor
 
    `uvm_object_utils_begin(extend_unit_seq_item)
        `uvm_field_int(imm,     UVM_ALL_ON)
        `uvm_field_int(imm_src, UVM_ALL_ON)
        `uvm_field_int(imm_ex,  UVM_ALL_ON)
    `uvm_object_utils_end
 
    // ── Constraints ───────────────────────────────────────────
 
    // Only the 7 valid encodings defined in riscv_defines.sv
    constraint c_valid_imm_src {
        imm_src inside {
            `I_TYPE, `S_TYPE, `B_TYPE,
            `U_LUI,  `U_AUIPC, `J_TYPE, `I_JALR
        };
    }
 
    // Exercise both polarities of sign bit equally
    constraint c_sign_dist {
        imm[31] dist { 1'b0 := 50, 1'b1 := 50 };
    }
 
    // ── Constructor ───────────────────────────────────────────
    function new(string name = "extend_unit_seq_item");
        super.new(name);
        trans_type = "EXTEND";   // used by scoreboard skip logic
    endfunction
 
    // ── Display override ──────────────────────────────────────
    virtual function void display(string tag = "EXT_ITEM");
        `uvm_info(tag, $sformatf(
            "\n  %-10s | imm_src=%3b | imm[31:7]=0x%06h | imm_ex=0x%08h | %s",
            trans_type, imm_src, imm, imm_ex,
            pass ? "PASS" : "FAIL"
        ), UVM_LOW)
    endfunction
 
endclass : extend_unit_seq_item
 
`endif // EXTEND_UNIT_SEQ_ITEM_SV
