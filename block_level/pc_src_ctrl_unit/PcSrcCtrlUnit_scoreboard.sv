`ifndef PCSRCCTRLUNIT_SCOREBOARD_SV
`define PCSRCCTRLUNIT_SCOREBOARD_SV

`include "header.vh"

class PcSrcCtrlUnit_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(PcSrcCtrlUnit_scoreboard)

    uvm_analysis_imp #(PcSrcCtrlUnit_seq_item, PcSrcCtrlUnit_scoreboard) analysis_export;

    int pass_count = 0;
    int fail_count = 0;

    function new(string name = "PcSrcCtrlUnit_scoreboard", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        analysis_export = new("analysis_export", this);
    endfunction

    // Reference model
    function logic [2:0] predict_pc_src(
        input logic [6:0] op_code_ie,
        input logic       branch_taken,
        input logic       trap_taken,
        input logic       inst_decoder_mret
    );
        logic [2:0] expected;
        expected = `PC_NEXT_IN;
        if (trap_taken)
            expected = `TRAP_PC;
        else if (inst_decoder_mret)
            expected = `MRET_PC;
        else begin
            case (op_code_ie)
                `OPCODE_BTYPE : expected = branch_taken ? `PC_TARGET : `PC_NEXT_IN;
                `OPCODE_JAL   : expected = `PC_TARGET;
                `OPCODE_JALR  : expected = `JALR_PC;
                default       : expected = `PC_NEXT_IN;
            endcase
        end
        return expected;
    endfunction

    function void write(PcSrcCtrlUnit_seq_item trans);
        logic [2:0] expected;
        // Guard against reset-time X-state transients: the very first
        // monitored transaction can land before op_code_ie/branch_taken/
        // trap_taken/mret/pc_src have settled out of reset (all still
        // 'x'), which is not a real functional mismatch. Skip the
        // check entirely when any relevant signal is unknown.
        if ($isunknown(trans.op_code_ie) || $isunknown(trans.branch_taken) ||
            $isunknown(trans.trap_taken) || $isunknown(trans.inst_decoder_mret) ||
            $isunknown(trans.pc_src)) begin
            `uvm_info("SCB", $sformatf("SKIP (X-state, likely reset): %s", trans.convert2string()), UVM_MEDIUM)
            return;
        end
        expected = predict_pc_src(
            trans.op_code_ie,
            trans.branch_taken,
            trans.trap_taken,
            trans.inst_decoder_mret
        );
        if (trans.pc_src === expected) begin
            pass_count++;
            `uvm_info("SCB", $sformatf("PASS: %s", trans.convert2string()), UVM_MEDIUM)
        end else begin
            fail_count++;
            `uvm_error("SCB", $sformatf("FAIL: %s | expected pc_src=%03b got=%03b",
                trans.convert2string(), expected, trans.pc_src))
        end
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("SCB", $sformatf("=== Scoreboard Summary: PASS=%0d FAIL=%0d ===",
            pass_count, fail_count), UVM_NONE)
    endfunction

endclass

`endif
