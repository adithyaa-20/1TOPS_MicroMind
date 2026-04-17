`ifndef INST_DECODER_SEQ_ITEM_SV
`define INST_DECODER_SEQ_ITEM_SV
 
// ============================================================
// FILE    : inst_decoder_seq_item.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// PURPOSE : Transaction for inst_decoder block
//           Extends riscv_base_seq_item.
//           Inherits: instr (32-bit instruction = inst_out)
//                     opcode, funct3, funct7, rs1, rs2, rd
//           Adds:     stall_id stimulus
//                     dec_* fields — DUT outputs (monitor fills)
//                     exp_* fields — golden model (scoreboard fills)
// ============================================================
 
class inst_decoder_seq_item extends riscv_base_seq_item;
 
    // ── Extra stimulus ────────────────────────────────────────
    rand bit stall_id;   // pipeline stall control
 
    // ── DUT output fields — captured by monitor ───────────────
    bit [6:0]  dec_op_code;
    bit [2:0]  dec_fn_3;
    bit [6:0]  dec_fn_7;
    bit [4:0]  dec_rs_1;
    bit [4:0]  dec_rs_2;
    bit [4:0]  dec_rd;
    bit [31:0] dec_imm;
    bit        dec_illegal_inst;
    bit        dec_ecall;
    bit        dec_ebreak;
    bit        dec_csr_enable;
    bit        dec_mret;
 
    // ── Expected output fields — filled by scoreboard ─────────
    bit [6:0]  exp_op_code;
    bit [2:0]  exp_fn_3;
    bit [6:0]  exp_fn_7;
    bit [4:0]  exp_rs_1;
    bit [4:0]  exp_rs_2;
    bit [4:0]  exp_rd;
    bit [31:0] exp_imm;
    bit        exp_illegal_inst;
    bit        exp_ecall;
    bit        exp_ebreak;
    bit        exp_csr_enable;
    bit        exp_mret;
 
    `uvm_object_utils_begin(inst_decoder_seq_item)
        `uvm_field_int(stall_id,          UVM_ALL_ON)
        `uvm_field_int(dec_op_code,        UVM_ALL_ON)
        `uvm_field_int(dec_fn_3,           UVM_ALL_ON)
        `uvm_field_int(dec_fn_7,           UVM_ALL_ON)
        `uvm_field_int(dec_rs_1,           UVM_ALL_ON)
        `uvm_field_int(dec_rs_2,           UVM_ALL_ON)
        `uvm_field_int(dec_rd,             UVM_ALL_ON)
        `uvm_field_int(dec_imm,            UVM_ALL_ON)
        `uvm_field_int(dec_illegal_inst,   UVM_ALL_ON)
        `uvm_field_int(dec_ecall,          UVM_ALL_ON)
        `uvm_field_int(dec_ebreak,         UVM_ALL_ON)
        `uvm_field_int(dec_csr_enable,     UVM_ALL_ON)
        `uvm_field_int(dec_mret,           UVM_ALL_ON)
    `uvm_object_utils_end
 
    // ── Constraints ───────────────────────────────────────────
 
    // Stall probability: 20% stall, 80% active — realistic pipeline
    constraint c_stall_dist {
        stall_id dist { 1'b1 := 20, 1'b0 := 80 };
    }
 
    // Valid opcodes weighted heavier than illegal
    constraint c_opcode_dist {
        instr[6:0] dist {
            `OPC_R_TYPE   := 10,
            `OPC_I_ARITH  := 10,
            `OPC_LOAD     := 10,
            `OPC_STORE    := 10,
            `OPC_BRANCH   := 10,
            `OPC_LUI      := 8,
            `OPC_JAL      := 8,
            `OPC_SYSTEM   := 8,
            7'b0001111    := 3,    // FENCE — illegal in this decoder
            [7'b0000000:7'b1111111] := 3   // other random opcodes
        };
    }
 
    // ── Constructor ───────────────────────────────────────────
    function new(string name = "inst_decoder_seq_item");
        super.new(name);
        trans_type = "DECODE";
    endfunction
 
    // ── Display override ──────────────────────────────────────
    virtual function void display(string tag = "DEC_ITEM");
        `uvm_info(tag, $sformatf(
            "\n  inst=0x%08h stall=%0b | op=0x%02h fn3=%0h fn7=0x%02h \
             rs1=x%0d rs2=x%0d rd=x%0d imm=0x%08h \
             | ecall=%0b ebreak=%0b mret=%0b csr=%0b illegal=%0b | %s",
            instr, stall_id,
            dec_op_code, dec_fn_3, dec_fn_7,
            dec_rs_1, dec_rs_2, dec_rd, dec_imm,
            dec_ecall, dec_ebreak, dec_mret, dec_csr_enable, dec_illegal_inst,
            pass ? "PASS" : "FAIL"
        ), UVM_LOW)
    endfunction
 
endclass : inst_decoder_seq_item
 
`endif // INST_DECODER_SEQ_ITEM_SV

