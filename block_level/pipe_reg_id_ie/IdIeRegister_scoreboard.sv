`ifndef IDIEREGISTER_SCOREBOARD_SV
`define IDIEREGISTER_SCOREBOARD_SV

`define CHECK_FIELD(FLD) \
    if (item.FLD !== shadow_out.FLD) begin \
        mismatch = 1; \
        msg = {msg, $sformatf(" %s: exp=0x%0h act=0x%0h |", `"FLD`", shadow_out.FLD, item.FLD)}; \
    end

class IdIeRegister_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(IdIeRegister_scoreboard)

    uvm_analysis_imp #(IdIeRegister_seq_item, IdIeRegister_scoreboard) ap_imp;

    // Shadow model of the pipeline register outputs. Mirrors the DUT's
    // sequential logic exactly (reset > flush > stall > pass-through) rather
    // than being derived from the previous DUT output sample, to avoid the
    // shadow-desync class of bug seen on other blocks in this project.
    bit shadow_valid;
    IdIeRegister_seq_item shadow_out;

    int unsigned num_checked;
    int unsigned num_mismatches;

    function new(string name = "IdIeRegister_scoreboard", uvm_component parent = null);
        super.new(name, parent);
        ap_imp = new("ap_imp", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        shadow_out = IdIeRegister_seq_item::type_id::create("shadow_out");
        shadow_valid = 0;
    endfunction

    // Called once per clock by the monitor with the full sampled snapshot
    // (ID-side inputs/controls + EX-side outputs as they exist THIS cycle).
    function void write(IdIeRegister_seq_item item);

        if (!item.rst_n_sampled) begin
            // Under reset, expect the shadow (and DUT) to be all zero on the
            // NEXT sample; re-arm the shadow rather than checking this cycle.
            clear_shadow();
            shadow_valid = 1;
            return;
        end

        if (shadow_valid) begin
            sb_check(item);
        end

        // Advance the shadow model using THIS cycle's sampled inputs/controls,
        // predicting what the DUT should present on the NEXT sampled cycle.
        advance_shadow(item);
        shadow_valid = 1;
    endfunction

    function void clear_shadow();
        shadow_out.op_code_ie    = '0;
        shadow_out.fn_3_ie       = '0;
        shadow_out.result_src_ie = '0;
        shadow_out.mem_wr_ie     = 1'b0;
        shadow_out.mem_r_ie      = 1'b0;
        shadow_out.alu_ctrl_ie   = '0;
        shadow_out.alu_src_ie    = 1'b0;
        shadow_out.reg_wr_ie     = 1'b0;
        shadow_out.rd_1_ie       = '0;
        shadow_out.rd_2_ie       = '0;
        shadow_out.rd_ie         = '0;
        shadow_out.pc_out_ie     = '0;
        shadow_out.imm_ex_ie     = '0;
        shadow_out.pc_next_ie    = '0;
    endfunction

    function void advance_shadow(IdIeRegister_seq_item item);
        if (item.id_ie_flush) begin
            clear_shadow();
        end
        else if (!item.id_ie_stall) begin
            shadow_out.op_code_ie    = item.op_code_id;
            shadow_out.fn_3_ie       = item.fn_3_id;
            shadow_out.result_src_ie = item.result_src_id;
            shadow_out.mem_wr_ie     = item.mem_wr_id;
            shadow_out.mem_r_ie      = item.mem_r_id;
            shadow_out.alu_ctrl_ie   = item.alu_ctrl_id;
            shadow_out.alu_src_ie    = item.alu_src_id;
            shadow_out.reg_wr_ie     = item.reg_wr_id;
            shadow_out.rd_1_ie       = item.rd_1_id;
            shadow_out.rd_2_ie       = item.rd_2_id;
            shadow_out.rd_ie         = item.rd_id;
            shadow_out.pc_out_ie     = item.pc_out_id;
            shadow_out.imm_ex_ie     = item.imm_ex_id;
            shadow_out.pc_next_ie    = item.pc_next_id;
        end
        // else: stall -> hold, shadow_out left unchanged
    endfunction

    function void sb_check(IdIeRegister_seq_item item);
        bit mismatch = 0;
        string msg = "";

        num_checked++;

        `CHECK_FIELD(op_code_ie)
        `CHECK_FIELD(fn_3_ie)
        `CHECK_FIELD(result_src_ie)
        `CHECK_FIELD(mem_wr_ie)
        `CHECK_FIELD(mem_r_ie)
        `CHECK_FIELD(alu_ctrl_ie)
        `CHECK_FIELD(alu_src_ie)
        `CHECK_FIELD(reg_wr_ie)
        `CHECK_FIELD(rd_1_ie)
        `CHECK_FIELD(rd_2_ie)
        `CHECK_FIELD(rd_ie)
        `CHECK_FIELD(pc_out_ie)
        `CHECK_FIELD(imm_ex_ie)
        `CHECK_FIELD(pc_next_ie)

        if (mismatch) begin
            num_mismatches++;
            `uvm_error("SB_MISMATCH", msg)
        end
        else begin
            `uvm_info("SB_MATCH", $sformatf("Match on cycle %0t: op_code_ie=0x%0h rd_ie=%0d",
                      $time, item.op_code_ie, item.rd_ie), UVM_HIGH)
        end
    endfunction

    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("SB_SUMMARY", $sformatf("Checked=%0d  Mismatches=%0d",
                  num_checked, num_mismatches), UVM_LOW)
        if (num_mismatches != 0)
            `uvm_error("SB_SUMMARY", $sformatf("%0d scoreboard mismatch(es) detected", num_mismatches))
    endfunction

endclass

`endif
