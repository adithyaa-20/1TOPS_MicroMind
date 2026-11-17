`ifndef INSTRUCTIONDECODER_COVERAGE_SV
`define INSTRUCTIONDECODER_COVERAGE_SV

`include "header.vh"

class InstructionDecoder_coverage extends uvm_subscriber #(InstructionDecoder_seq_item);

    `uvm_component_utils(InstructionDecoder_coverage)

    InstructionDecoder_seq_item item;

    covergroup cg_decoder;

        cp_opcode: coverpoint item.op_code {
            bins rtype  = {`OPCODE_RTYPE};
            bins itype  = {`OPCODE_ITYPE};
            bins ltype  = {`OPCODE_LTYPE};
            bins jalr   = {`OPCODE_JALR};
            bins stype  = {`OPCODE_STYPE};
            bins btype  = {`OPCODE_BTYPE};
            bins lui    = {`OPCODE_LUI};
            bins auipc  = {`OPCODE_AUIPC};
            bins jal    = {`OPCODE_JAL};
            bins fence  = {`OPCODE_FENCE};
            ignore_bins system = {`OPCODE_SYSTEM};
            bins others = default;
        }

        cp_illegal: coverpoint item.illegal_inst {
            bins legal   = {1'b0};
            bins illegal = {1'b1};
        }

        cp_fn3_rtype: coverpoint item.fn_3 iff (item.op_code == `OPCODE_RTYPE) {
            bins fn3_vals[] = {[0:7]};
        }

        cp_fn7_rtype: coverpoint item.fn_7 iff (item.op_code == `OPCODE_RTYPE) {
            bins normal = {`FUNCT7_NORMAL};
            bins alt    = {`FUNCT7_ALT};
            bins others = default;
        }

        // NOTE: gated on the raw opcode field (inst_out[6:0]), not the
        // decoded op_code output. op_code only takes the SYSTEM value
        // on recognized fn3 encodings; on the illegal_fn3 path it stays
        // at OPCODE_DEFAULT, so gating on op_code would make the
        // illegal_fn3 bin permanently unreachable.
        cp_fn3_system: coverpoint item.fn_3 iff (item.inst_out[6:0] == `OPCODE_SYSTEM) {
            bins priv    = {`FUNCT3_0};
            bins csrrw   = {`FUNCT3_1};
            bins csrrs   = {`FUNCT3_2};
            bins csrrc   = {`FUNCT3_3};
            bins csrrwi  = {`FUNCT3_5};
            bins csrrsi  = {`FUNCT3_6};
            bins csrrci  = {`FUNCT3_7};
            bins illegal_fn3 = {3'd4};
        }

        // FENCE (fn3=000) vs FENCE.I (fn3=001) sub-encoding. Gated on
        // the decoded op_code (not the raw opcode field): unlike
        // JALR/SYSTEM, OPCODE_FENCE has no illegal sub-path in this
        // RTL, so op_code always takes the FENCE value whenever the
        // raw opcode is FENCE - gating on either is equivalent here,
        // but op_code is used for consistency with cp_fn3_rtype above.
        cp_fn3_fence: coverpoint item.fn_3 iff (item.op_code == `OPCODE_FENCE) {
            bins fence    = {3'b000};
            bins fence_i  = {3'b001};
            bins others   = default;
        }

        cp_privileged: coverpoint {item.ecall, item.ebreak, item.mret} {
            bins none    = {3'b000};
            bins ecall   = {3'b100};
            bins ebreak  = {3'b010};
            bins mret    = {3'b001};
        }

        cp_csr_enable: coverpoint item.csr_enable {
            bins off = {1'b0};
            bins on  = {1'b1};
        }

        cp_csr_imm_sel: coverpoint item.csr_imm_sel iff (item.csr_enable) {
            bins reg_src = {1'b0};
            bins imm_src = {1'b1};
        }

        // Gated on the raw opcode field, not op_code: op_code only
        // equals OPCODE_JALR on the legal (fn3==0) path, so the
        // illegal_f3 bins would be unreachable if gated post-decode.
        cp_jalr_fn3: coverpoint item.fn_3 iff (item.inst_out[6:0] == `OPCODE_JALR) {
            bins legal_f3   = {`FUNCT3_0};
            bins illegal_f3[] = {[1:7]};
        }

        cp_imm_sign: coverpoint item.imm[24] iff (item.op_code inside {
                        `OPCODE_ITYPE, `OPCODE_LTYPE, `OPCODE_JALR,
                        `OPCODE_STYPE, `OPCODE_BTYPE, `OPCODE_JAL}) {
            bins pos = {1'b0};
            bins neg = {1'b1};
        }

        cp_zimm: coverpoint item.zimm iff (item.csr_imm_sel) {
            bins zero    = {5'd0};
            bins nonzero = {[1:31]};
        }

        // JALR, SYSTEM, and the unrecognized-opcode ("others") bucket
        // are the only cases with legality branching in this decoder.
        // Every other opcode - including FENCE, which is unconditionally
        // legal in this RTL - is unconditionally legal, and "others" is
        // unconditionally illegal, so those cross cells can never be
        // hit - excluded rather than left as permanent coverage holes.
        cross cp_opcode, cp_illegal {
            ignore_bins unreachable =
                binsof(cp_opcode.rtype)  && binsof(cp_illegal.illegal) ||
                binsof(cp_opcode.itype)  && binsof(cp_illegal.illegal) ||
                binsof(cp_opcode.ltype)  && binsof(cp_illegal.illegal) ||
                binsof(cp_opcode.stype)  && binsof(cp_illegal.illegal) ||
                binsof(cp_opcode.btype)  && binsof(cp_illegal.illegal) ||
                binsof(cp_opcode.lui)    && binsof(cp_illegal.illegal) ||
                binsof(cp_opcode.auipc)  && binsof(cp_illegal.illegal) ||
                binsof(cp_opcode.jal)    && binsof(cp_illegal.illegal) ||
                binsof(cp_opcode.fence)  && binsof(cp_illegal.illegal) ||
                binsof(cp_opcode.jalr)   && binsof(cp_illegal.illegal) ||
                binsof(cp_opcode.system) && binsof(cp_illegal.illegal) ||
                binsof(cp_opcode.others) && binsof(cp_illegal.legal);
        }

    endgroup

    function new(string name = "InstructionDecoder_coverage", uvm_component parent = null);
        super.new(name, parent);
        cg_decoder = new();
    endfunction

    function void write(InstructionDecoder_seq_item t);
        item = t;
        cg_decoder.sample();
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("COV_REPORT", $sformatf("Functional coverage = %0.2f%%", cg_decoder.get_coverage()), UVM_LOW)
    endfunction

endclass

`endif
