`ifndef RESULTMUX_SEQ_ITEM_SV
`define RESULTMUX_SEQ_ITEM_SV

class ResultMux_seq_item extends uvm_sequence_item;
    `uvm_object_utils(ResultMux_seq_item)

    // Stimulus fields
    rand logic [31:0] alu_result;
    rand logic [31:0] rd_mem;
    rand logic [31:0] pc_next;
    rand logic [31:0] pc_target;
    rand logic [31:0] imm_ex;
    rand logic [31:0] md_result;
    rand logic [31:0] csr_rdata;
    rand logic [2:0]  result_src_ie;

    // Observed output
    logic [31:0] result;

    // Constraints: cover all 7 valid result_src values + default (3'b111)
    constraint c_result_src {
        result_src_ie inside {3'd0, 3'd1, 3'd2, 3'd3, 3'd4, 3'd5, 3'd6, 3'd7};
    }

    function new(string name = "ResultMux_seq_item");
        super.new(name);
    endfunction

    function string convert2string();
        return $sformatf(
            "result_src=%0b alu=%0h mem=%0h pc_next=%0h pc_tgt=%0h imm=%0h md=%0h csr=%0h => result=%0h",
            result_src_ie, alu_result, rd_mem, pc_next, pc_target, imm_ex, md_result, csr_rdata, result
        );
    endfunction
endclass

`endif
