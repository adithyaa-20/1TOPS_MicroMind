`ifndef INSTRUCTIONDECODER_SEQ_ITEM_SV
`define INSTRUCTIONDECODER_SEQ_ITEM_SV

`include "header.vh"

class InstructionDecoder_seq_item extends uvm_sequence_item;

    // Stimulus
    rand bit [31:0] inst_out;

    // Captured DUT outputs (filled by monitor, used by scoreboard/coverage)
    bit [6:0]  op_code;
    bit [2:0]  fn_3;
    bit [6:0]  fn_7;
    bit [4:0]  rs_1;
    bit [4:0]  rs_2;
    bit [4:0]  rd;
    bit [24:0] imm;
    bit [4:0]  zimm;
    bit        csr_imm_sel;
    bit        illegal_inst;
    bit        ecall;
    bit        ebreak;
    bit        csr_enable;
    bit        mret;

    `uvm_object_utils_begin(InstructionDecoder_seq_item)
        `uvm_field_int(inst_out,      UVM_ALL_ON)
        `uvm_field_int(op_code,       UVM_ALL_ON)
        `uvm_field_int(fn_3,          UVM_ALL_ON)
        `uvm_field_int(fn_7,          UVM_ALL_ON)
        `uvm_field_int(rs_1,          UVM_ALL_ON)
        `uvm_field_int(rs_2,          UVM_ALL_ON)
        `uvm_field_int(rd,            UVM_ALL_ON)
        `uvm_field_int(imm,           UVM_ALL_ON)
        `uvm_field_int(zimm,          UVM_ALL_ON)
        `uvm_field_int(csr_imm_sel,   UVM_ALL_ON)
        `uvm_field_int(illegal_inst,  UVM_ALL_ON)
        `uvm_field_int(ecall,         UVM_ALL_ON)
        `uvm_field_int(ebreak,        UVM_ALL_ON)
        `uvm_field_int(csr_enable,    UVM_ALL_ON)
        `uvm_field_int(mret,          UVM_ALL_ON)
    `uvm_object_utils_end

    // Bias random generation toward legal opcodes (with a couple of
    // illegal ones mixed in) so pure-random sequences still land on
    // meaningful bins; directed sequences hit the exact corner cases.
    //
    // OPCODE_FENCE (MISC-MEM) is a recognized, LEGAL opcode in this
    // RTL: it decodes as an architectural NOP (op_code/fn_3 populated,
    // illegal_inst stays 0). It belongs in the legal group here, not
    // alongside the illegal-opcode literals below.
    constraint c_opcode_dist {
        inst_out[6:0] inside {
            `OPCODE_RTYPE, `OPCODE_ITYPE, `OPCODE_LTYPE, `OPCODE_JALR,
            `OPCODE_STYPE, `OPCODE_BTYPE, `OPCODE_LUI,   `OPCODE_AUIPC,
            `OPCODE_JAL,   `OPCODE_SYSTEM, `OPCODE_FENCE,
            7'h7F, 7'h55, 7'h00
        };
    }

    function new(string name = "InstructionDecoder_seq_item");
        super.new(name);
    endfunction

    //--------------------------------------------------------------
    // Directed instruction builders (used by directed sequences)
    //--------------------------------------------------------------
    function void build_rtype(bit [4:0] rs1, rs2, rd_f, bit [2:0] f3, bit [6:0] f7);
        inst_out = {f7, rs2, rs1, f3, rd_f, `OPCODE_RTYPE};
    endfunction

    function void build_itype_alu(bit [4:0] rs1, rd_f, bit [2:0] f3, bit [11:0] imm12, bit [6:0] f7 = `FUNCT7_NORMAL);
        // SRLI/SRAI use fn_7-style top bits inside the immediate field;
        // callers pass the full 12-bit immediate (including shamt/f7 bits).
        inst_out = {imm12, rs1, f3, rd_f, `OPCODE_ITYPE};
    endfunction

    function void build_load(bit [4:0] rs1, rd_f, bit [2:0] f3, bit [11:0] imm12);
        inst_out = {imm12, rs1, f3, rd_f, `OPCODE_LTYPE};
    endfunction

    function void build_jalr(bit [4:0] rs1, rd_f, bit [2:0] f3, bit [11:0] imm12);
        inst_out = {imm12, rs1, f3, rd_f, `OPCODE_JALR};
    endfunction

    function void build_store(bit [4:0] rs1, rs2, bit [2:0] f3, bit [11:0] imm12);
        inst_out = {imm12[11:5], rs2, rs1, f3, imm12[4:0], `OPCODE_STYPE};
    endfunction

    function void build_branch(bit [4:0] rs1, rs2, bit [2:0] f3, bit [12:0] imm13);
        // imm13 = {imm[12],imm[11],imm[10:5],imm[4:1],1'b0} pre-shifted layout
        inst_out = {imm13[12], imm13[10:5], rs2, rs1, f3, imm13[4:1], imm13[11], `OPCODE_BTYPE};
    endfunction

    function void build_lui(bit [4:0] rd_f, bit [19:0] imm20);
        inst_out = {imm20, rd_f, `OPCODE_LUI};
    endfunction

    function void build_auipc(bit [4:0] rd_f, bit [19:0] imm20);
        inst_out = {imm20, rd_f, `OPCODE_AUIPC};
    endfunction

    function void build_jal(bit [4:0] rd_f, bit [20:0] imm21);
        inst_out = {imm21[20], imm21[10:1], imm21[11], imm21[19:12], rd_f, `OPCODE_JAL};
    endfunction

    function void build_system_privileged(bit [11:0] csr12);
        // ECALL=000000000000, EBREAK=000000000001, MRET=001100000010
        inst_out = {csr12, 5'b0, `FUNCT3_0, 5'b0, `OPCODE_SYSTEM};
    endfunction

    function void build_csrr(bit [4:0] rs1, rd_f, bit [2:0] f3, bit [11:0] csr12);
        inst_out = {csr12, rs1, f3, rd_f, `OPCODE_SYSTEM};
    endfunction

    function void build_csrri(bit [4:0] zimm_f, rd_f, bit [2:0] f3, bit [11:0] csr12);
        inst_out = {csr12, zimm_f, f3, rd_f, `OPCODE_SYSTEM};
    endfunction

    function void build_illegal_opcode(bit [6:0] bad_opcode);
        inst_out = {25'(uinst_rand()), bad_opcode};
    endfunction

    // FENCE / FENCE.I encoding (opcode `OPCODE_FENCE`, MISC-MEM).
    // This RTL decodes FENCE as a legal architectural NOP: op_code and
    // fn_3 are populated from the instruction, illegal_inst stays 0,
    // and rs_1/rs_2/rd/imm are left at their zero defaults (the
    // decoder never reassigns them for this opcode). f3=000 selects
    // FENCE, f3=001 selects FENCE.I; rs1/rd/imm12 are accepted here
    // purely so callers can construct varied raw encodings, but they
    // have no effect on the DUT's outputs.
    function void build_fence(bit [2:0] f3 = 3'b000, bit [4:0] rs1 = 5'd0, rd_f = 5'd0, bit [11:0] imm12 = 12'h000);
        inst_out = {imm12, rs1, f3, rd_f, `OPCODE_FENCE};
    endfunction

    local function int uinst_rand();
        return $urandom();
    endfunction

endclass

`endif
