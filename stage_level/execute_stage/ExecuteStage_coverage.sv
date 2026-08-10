//=====================================================================
// ex_coverage -- functional coverage collector (Test Plan Section 7.2)
//
// Subscribes to the same ex_out_txn analysis port as the scoreboard.
// Bin values for the *_ie select-signal covergroups mirror the exact
// wording of Section 1.4 (opcode classes, alu_ctrl_ie ops, result_src
// sources) using standard RV32I opcode encodings and the project's
// `ALU_*`/`RESULT_*`/`PC_*` header.vh macros -- see the header note in
// ExecuteStage_seq.sv for the same rationale.
//=====================================================================
class ex_coverage extends uvm_subscriber #(ex_out_txn);

    `uvm_component_utils(ex_coverage)

    ex_out_txn cur;
    bit md_special_divzero, md_special_intmin_neg1, md_special_op_zero, md_special_op_allones;

    // ---- CG_OPCODE ----
    covergroup cg_opcode;
        option.per_instance = 1;
        cp_opcode: coverpoint cur.op_code_ie {
            bins r_type  = {OPC_RTYPE};
            bins i_type  = {OPC_ITYPE};
            bins load    = {OPC_LOAD};
            bins store   = {OPC_STORE};
            bins branch  = {OPC_BRANCH};
            bins jal     = {OPC_JAL};
            bins jalr    = {OPC_JALR};
            bins lui     = {OPC_LUI};
            bins auipc   = {OPC_AUIPC};
            bins system  = {OPC_SYSTEM};
        }
        cp_fn3: coverpoint cur.fn_3_ie;
        cx_opcode_fn3: cross cp_opcode, cp_fn3;
    endgroup

    // ---- CG_ALUCTRL ----
    covergroup cg_aluctrl;
        option.per_instance = 1;
        cp_alu_ctrl: coverpoint cur.alu_ctrl_ie {
            bins add    = {`ALU_ADD};
            bins sub    = {`ALU_SUB};
            bins and_   = {`ALU_AND};
            bins or_    = {`ALU_OR};
            bins xor_   = {`ALU_XOR};
            bins slt    = {`ALU_SLT};
            bins sltu   = {`ALU_SLTU};
            bins sll    = {`ALU_SLL};
            bins srl    = {`ALU_SRL};
            bins sra    = {`ALU_SRA};
            bins mul    = {`ALU_MUL};
            bins mulh   = {`ALU_MULH};
            bins mulhu  = {`ALU_MULU};
            bins mulhsu = {`ALU_MULSU};
            bins div    = {`ALU_DIV};
            bins divu   = {`ALU_DIVU};
            bins rem    = {`ALU_REM};
            bins remu   = {`ALU_REMU};
            bins illegal_reserved[] = default;
        }
        cp_alu_src: coverpoint cur.alu_src_ie;
        cx_aluctrl_alusrc: cross cp_alu_ctrl, cp_alu_src;
    endgroup

    // ---- CG_RESULTSRC ----
    covergroup cg_resultsrc;
        option.per_instance = 1;
        cp_result_src: coverpoint cur.result_src_ie {
            bins alu      = {`RESULT_ALU};
            bins mem      = {`RESULT_MEM};
            bins pc4      = {`RESULT_NEXT_ADDR};
            bins pctarget = {`RESULT_TARGET};
            bins imm      = {`RESULT_IMM_EX};
            bins md       = {`RESULT_MD};
            bins csr      = {`RESULT_CSR};
            bins unused[] = default;
        }
        cp_md_busy: coverpoint cur.md_busy;
        cx_resultsrc_mdbusy: cross cp_result_src, cp_md_busy;
    endgroup

    // ---- CG_PCSRC ----
    covergroup cg_pcsrc;
        option.per_instance = 1;
        cp_pc_src: coverpoint cur.pc_src; // symbolic PC_* macro values, see header.vh
        cp_trap: coverpoint cur.trap_taken;
        cp_mret: coverpoint cur.inst_decoder_mret;
        cx_pcsrc_trap_mret: cross cp_pc_src, cp_trap, cp_mret;
    endgroup

    // ---- CG_FWD ----
    covergroup cg_fwd;
        option.per_instance = 1;
        cp_fw1: coverpoint cur.fw_1;
        cp_fw2: coverpoint cur.fw_2;
        cx_fw: cross cp_fw1, cp_fw2; // all 4 combinations
    endgroup

    // ---- CG_MEM ----
    covergroup cg_mem;
        option.per_instance = 1;
        cp_mem_r:  coverpoint cur.mem_r_ie;
        cp_mem_wr: coverpoint cur.mem_wr_ie;
        cp_fn3:    coverpoint cur.fn_3_ie {
            bins b  = {F3_B};
            bins bu = {F3_BU};
            bins h  = {F3_H};
            bins hu = {F3_HU};
            bins w  = {F3_W};
        }
        cp_rresp: coverpoint cur.load_fault { bins okay = {0}; bins fault = {1}; }
        cp_bresp: coverpoint cur.store_fault { bins okay = {0}; bins fault = {1}; }
        cx_mem: cross cp_mem_r, cp_mem_wr, cp_fn3, cp_rresp, cp_bresp;
    endgroup

    // ---- CG_MISALIGN ----
    covergroup cg_misalign;
        option.per_instance = 1;
        cp_misalign_load:  coverpoint cur.misalign_load;
        cp_misalign_store: coverpoint cur.misalign_store;
        cp_inst_misalign:  coverpoint cur.inst_addr_misaligned;
    endgroup

    // ---- CG_MULDIV_SPECIAL ----
    covergroup cg_muldiv_special;
        option.per_instance = 1;
        cp_alu_ctrl: coverpoint cur.alu_ctrl_ie {
            bins div  = {`ALU_DIV};
            bins divu = {`ALU_DIVU};
            bins rem  = {`ALU_REM};
            bins remu = {`ALU_REMU};
        }
        cp_divzero:    coverpoint md_special_divzero;
        cp_intmin_neg1: coverpoint md_special_intmin_neg1;
        cp_op_zero:    coverpoint md_special_op_zero;
        cp_op_allones: coverpoint md_special_op_allones;
        cx_special: cross cp_alu_ctrl, cp_divzero, cp_intmin_neg1;
    endgroup

    function new(string name, uvm_component parent);
        super.new(name, parent);
        cg_opcode         = new();
        cg_aluctrl        = new();
        cg_resultsrc      = new();
        cg_pcsrc          = new();
        cg_fwd            = new();
        cg_mem            = new();
        cg_misalign       = new();
        cg_muldiv_special = new();
    endfunction

    function void write(ex_out_txn t);
        cur = t;

        md_special_divzero     = (cur.alu_ctrl_ie inside {`ALU_DIV, `ALU_DIVU, `ALU_REM, `ALU_REMU})
                                   && (cur.rd_2_ie == 32'h0);
        md_special_intmin_neg1 = (cur.alu_ctrl_ie inside {`ALU_DIV, `ALU_REM})
                                   && (cur.rd_1_ie == 32'h8000_0000) && (cur.rd_2_ie == 32'hFFFF_FFFF);
        md_special_op_zero     = (cur.rd_1_ie == 32'h0) || (cur.rd_2_ie == 32'h0);
        md_special_op_allones  = (cur.rd_1_ie == 32'hFFFF_FFFF) || (cur.rd_2_ie == 32'hFFFF_FFFF);

        cg_opcode.sample();
        cg_aluctrl.sample();
        cg_resultsrc.sample();
        cg_pcsrc.sample();
        cg_fwd.sample();
        cg_mem.sample();
        cg_misalign.sample();
        cg_muldiv_special.sample();
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("EX_COV", $sformatf(
            "Coverage: opcode=%0.1f%% alu_ctrl=%0.1f%% result_src=%0.1f%% pc_src=%0.1f%% fwd=%0.1f%% mem=%0.1f%% misalign=%0.1f%% muldiv_special=%0.1f%%",
            cg_opcode.get_coverage(), cg_aluctrl.get_coverage(), cg_resultsrc.get_coverage(),
            cg_pcsrc.get_coverage(), cg_fwd.get_coverage(), cg_mem.get_coverage(),
            cg_misalign.get_coverage(), cg_muldiv_special.get_coverage()), UVM_LOW)
    endfunction

endclass : ex_coverage

