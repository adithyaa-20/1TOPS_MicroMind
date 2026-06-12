`ifndef RESULTMUX_SCOREBOARD_SV
`define RESULTMUX_SCOREBOARD_SV


class ResultMux_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(ResultMux_scoreboard)

    uvm_analysis_imp #(ResultMux_seq_item, ResultMux_scoreboard) analysis_export;

    int pass_count;
    int fail_count;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        analysis_export = new("analysis_export", this);
    endfunction

    function void write(ResultMux_seq_item item);
        logic [31:0] expected;

        case (item.result_src_ie)
            `RESULT_ALU      : expected = item.alu_result;
            `RESULT_MEM      : expected = item.rd_mem;
            `RESULT_NEXT_ADDR: expected = item.pc_next;
            `RESULT_TARGET   : expected = item.pc_target;
            `RESULT_IMM_EX   : expected = item.imm_ex;
            `RESULT_MD       : expected = item.md_result;
            `RESULT_CSR      : expected = item.csr_rdata;
            default          : expected = 32'h0;
        endcase

        if (item.result === expected) begin
            pass_count++;
            `uvm_info("SB_PASS", $sformatf("PASS: %s", item.convert2string()), UVM_HIGH)
        end else begin
            fail_count++;
            `uvm_error("SB_FAIL", $sformatf("FAIL: result_src=%0b expected=%0h got=%0h | %s",
                item.result_src_ie, expected, item.result, item.convert2string()))
        end
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("SB_SUMMARY", $sformatf(
            "Scoreboard: PASS=%0d  FAIL=%0d", pass_count, fail_count), UVM_NONE)
        if (fail_count > 0)
            `uvm_error("SB_SUMMARY", "*** TEST FAILED ***")
        else
            `uvm_info("SB_SUMMARY", "*** TEST PASSED ***", UVM_NONE)
    endfunction
endclass

`endif
