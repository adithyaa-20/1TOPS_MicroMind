`ifndef INSTRUCTIONDECODER_COVERAGE_SV
`define INSTRUCTIONDECODER_COVERAGE_SV

`include "header.vh"

class InstructionDecoder_coverage extends uvm_subscriber #(InstructionDecoder_seq_item);
    `uvm_component_utils(InstructionDecoder_coverage)

    InstructionDecoder_seq_item txn;

    //-------------------------------------------------------------------------
    // Covergroup: all instruction types / outputs
    //-------------------------------------------------------------------------
    covergroup cg_instr_decode;

        //-- Opcode (all 10 legal + illegal) ----------------------------------
        cp_opcode: coverpoint txn.op_code {
            bins rtype   = {`OPCODE_RTYPE};
            bins itype   = {`OPCODE_ITYPE};
            bins ltype   = {`OPCODE_LTYPE};
            bins stype   = {`OPCODE_STYPE};
            bins btype   = {`OPCODE_BTYPE};
            bins lui     = {`OPCODE_LUI};
            bins auipc   = {`OPCODE_AUIPC};
            bins jal     = {`OPCODE_JAL};
            bins jalr    = {`OPCODE_JALR};
            bins system  = {`OPCODE_SYSTEM};
            bins def_op  = {`OPCODE_DEFAULT};
        }

        //-- fn3 all values ---------------------------------------------------
        cp_fn3: coverpoint txn.fn_3 {
            bins fn3_000 = {3'b000};
            bins fn3_001 = {3'b001};
            bins fn3_010 = {3'b010};
            bins fn3_011 = {3'b011};
            bins fn3_100 = {3'b100};
            bins fn3_101 = {3'b101};
            bins fn3_110 = {3'b110};
            bins fn3_111 = {3'b111};
        }

        //-- fn7 normal vs mul/div -------------------------------------------
        cp_fn7: coverpoint txn.fn_7 {
            bins normal  = {`FUNCT7_NORMAL};
            bins muldiv  = {7'b0000001};
            bins sra_sub = {7'b0100000};
        }

        //-- Register fields all-zeros vs non-zero ----------------------------
        cp_rs1_zero: coverpoint txn.rs_1 {
            bins zero    = {5'b00000};
            bins nonzero = {[5'b00001 : 5'b11111]};
        }
        cp_rs2_zero: coverpoint txn.rs_2 {
            bins zero    = {5'b00000};
            bins nonzero = {[5'b00001 : 5'b11111]};
        }
        cp_rd_zero: coverpoint txn.rd {
            bins zero    = {5'b00000};
            bins nonzero = {[5'b00001 : 5'b11111]};
        }

        //-- IMM sign: positive / negative ------------------------------------
        cp_imm_sign: coverpoint txn.imm[31] {
            bins pos = {1'b0};
            bins neg = {1'b1};
        }

        //-- Boolean outputs --------------------------------------------------
        cp_csr_imm_sel:  coverpoint txn.csr_imm_sel  { bins lo={1'b0}; bins hi={1'b1}; }
        cp_illegal_inst: coverpoint txn.illegal_inst  { bins lo={1'b0}; bins hi={1'b1}; }
        cp_ecall:        coverpoint txn.ecall         { bins lo={1'b0}; bins hi={1'b1}; }
        cp_ebreak:       coverpoint txn.ebreak        { bins lo={1'b0}; bins hi={1'b1}; }
        cp_csr_enable:   coverpoint txn.csr_enable    { bins lo={1'b0}; bins hi={1'b1}; }
        cp_mret:         coverpoint txn.mret          { bins lo={1'b0}; bins hi={1'b1}; }

        //-- SYSTEM sub-type cross -------------------------------------------
        cp_sys_fn3: coverpoint txn.fn_3 iff (txn.op_code == `OPCODE_SYSTEM) {
            bins priv = {3'b000};           // ECALL/EBREAK/MRET
            bins csr  = {[3'b001:3'b111]};  // CSR variants
        }

        //-- CSR imm vs reg cross ---------------------------------------------
        cp_csr_type: coverpoint txn.csr_imm_sel iff (txn.csr_enable) {
            bins csr_reg = {1'b0};
            bins csr_imm = {1'b1};
        }

        //-- Opcode x imm sign cross ------------------------------------------
        cx_opcode_imm: cross cp_opcode, cp_imm_sign {
            // Exclude combinations where imm is always 0 (R-type: no imm field)
            ignore_bins rtype_imm = binsof(cp_opcode.rtype);
            // SYSTEM: imm is zero-extended CSR address, imm[31] structurally 0
            ignore_bins system_imm_neg = binsof(cp_opcode.system) && binsof(cp_imm_sign.neg);
            // default/unknown opcode: imm forced to 32'b0, imm[31] structurally 0
            ignore_bins def_op_imm_neg = binsof(cp_opcode.def_op) && binsof(cp_imm_sign.neg);
        }

    endgroup : cg_instr_decode

    //-------------------------------------------------------------------------
    // Covergroup: illegal instruction sources
    //-------------------------------------------------------------------------
    covergroup cg_illegal;

        cp_illegal_jalr_fn3: coverpoint txn.inst_out[14:12]
            iff (txn.inst_out[6:0] == `OPCODE_JALR && txn.inst_out[14:12] != `FUNCT3_0) {
            bins fn3_001 = {3'b001};
            bins fn3_010 = {3'b010};
            bins fn3_011 = {3'b011};
            bins fn3_100 = {3'b100};
            bins fn3_101 = {3'b101};
            bins fn3_110 = {3'b110};
            bins fn3_111 = {3'b111};
        }

        cp_illegal_sys_enc: coverpoint txn.inst_out[31:20]
            iff (txn.inst_out[6:0] == `OPCODE_SYSTEM &&
                 txn.inst_out[14:12] == `FUNCT3_0    &&
                 txn.illegal_inst) {
            bins unknown_priv = default;
        }

        cp_illegal_unknown_opcode: coverpoint txn.inst_out[6:0]
            iff (txn.illegal_inst && txn.inst_out[6:0] != `OPCODE_JALR &&
                 txn.inst_out[6:0] != `OPCODE_SYSTEM) {
            bins unknown_op = default;
        }

    endgroup : cg_illegal

    //-------------------------------------------------------------------------
    // Constructor
    //-------------------------------------------------------------------------
    function new(string name = "InstructionDecoder_coverage",
                 uvm_component parent = null);
        super.new(name, parent);
        cg_instr_decode = new();
        cg_illegal      = new();
    endfunction

    function void write(InstructionDecoder_seq_item t);
        txn = t;
        cg_instr_decode.sample();
        cg_illegal.sample();
    endfunction

endclass : InstructionDecoder_coverage

`endif // INSTRUCTIONDECODER_COVERAGE_SV
