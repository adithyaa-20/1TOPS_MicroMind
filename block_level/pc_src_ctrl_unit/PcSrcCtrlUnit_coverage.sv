`ifndef PCSRCCTRLUNIT_COVERAGE_SV
`define PCSRCCTRLUNIT_COVERAGE_SV

`include "header.vh"

class PcSrcCtrlUnit_coverage extends uvm_subscriber #(PcSrcCtrlUnit_seq_item);
    `uvm_component_utils(PcSrcCtrlUnit_coverage)

    PcSrcCtrlUnit_seq_item trans;

    covergroup cg_pc_src;
        cp_opcode: coverpoint trans.op_code_ie {
            bins btype = {`OPCODE_BTYPE};
            bins jal   = {`OPCODE_JAL};
            bins jalr  = {`OPCODE_JALR};
            bins other = default;
        }
        cp_branch_taken: coverpoint trans.branch_taken {
            bins not_taken = {0};
            bins taken     = {1};
        }
        cp_trap_taken: coverpoint trans.trap_taken {
            bins no_trap = {0};
            bins trap    = {1};
        }
        cp_mret: coverpoint trans.inst_decoder_mret {
            bins no_mret = {0};
            bins mret    = {1};
        }
        cp_pc_src: coverpoint trans.pc_src {
            bins pc_next_in = {`PC_NEXT_IN};
            bins pc_target  = {`PC_TARGET};
            bins pc_jalr    = {`JALR_PC};
            bins pc_trap    = {`TRAP_PC};
            bins pc_mret    = {`MRET_PC};
        }
        cx_btype_branch: cross cp_opcode, cp_branch_taken;
    endgroup

    function new(string name = "PcSrcCtrlUnit_coverage", uvm_component parent = null);
        super.new(name, parent);
        cg_pc_src = new();
    endfunction

    function void write(PcSrcCtrlUnit_seq_item t);
        trans = t;
        cg_pc_src.sample();
    endfunction

endclass

`endif
