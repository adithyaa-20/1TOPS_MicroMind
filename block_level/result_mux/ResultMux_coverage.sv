`ifndef RESULTMUX_COVERAGE_SV
`define RESULTMUX_COVERAGE_SV

class ResultMux_coverage extends uvm_subscriber #(ResultMux_seq_item);
    `uvm_component_utils(ResultMux_coverage)

    ResultMux_seq_item item;

    covergroup ResultMux_cg;

        // All 8 result_src encodings (7 valid + default 3'b111)
        cp_result_src: coverpoint item.result_src_ie {
            bins ALU       = {`RESULT_ALU};
            bins MEM       = {`RESULT_MEM};
            bins NEXT_ADDR = {`RESULT_NEXT_ADDR};
            bins TARGET    = {`RESULT_TARGET};
            bins IMM_EX    = {`RESULT_IMM_EX};
            bins MD        = {`RESULT_MD};
            bins CSR       = {`RESULT_CSR};
            bins DEFAULT   = {3'b111};
        }

        // Output result corner values
        cp_result_out: coverpoint item.result {
            bins zero     = {32'h0};
            bins all_ones = {32'hFFFF_FFFF};
            bins others   = default;
        }

        // Each input corner values
        cp_alu_result: coverpoint item.alu_result {
            bins zero     = {32'h0};
            bins all_ones = {32'hFFFF_FFFF};
            bins others   = default;
        }

        cp_rd_mem: coverpoint item.rd_mem {
            bins zero     = {32'h0};
            bins all_ones = {32'hFFFF_FFFF};
            bins others   = default;
        }

        cp_pc_next: coverpoint item.pc_next {
            bins zero     = {32'h0};
            bins all_ones = {32'hFFFF_FFFF};
            bins others   = default;
        }

        cp_pc_target: coverpoint item.pc_target {
            bins zero     = {32'h0};
            bins all_ones = {32'hFFFF_FFFF};
            bins others   = default;
        }

        cp_imm_ex: coverpoint item.imm_ex {
            bins zero     = {32'h0};
            bins all_ones = {32'hFFFF_FFFF};
            bins others   = default;
        }

        cp_md_result: coverpoint item.md_result {
            bins zero     = {32'h0};
            bins all_ones = {32'hFFFF_FFFF};
            bins others   = default;
        }

        cp_csr_rdata: coverpoint item.csr_rdata {
            bins zero     = {32'h0};
            bins all_ones = {32'hFFFF_FFFF};
            bins others   = default;
        }

    endgroup

    function new(string name, uvm_component parent);
        super.new(name, parent);
        ResultMux_cg = new();
    endfunction

    function void write(ResultMux_seq_item t);
        item = t;
        ResultMux_cg.sample();
    endfunction
endclass

`endif
