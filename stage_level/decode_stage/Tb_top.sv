//==========================================================================
// tb_top.sv
// Instantiates the real DecodeStage RTL (which internally instantiates
// InstructionDecoder, ControlUnit, RegisterFile, ExtendUnit) and binds:
//   - decode_stage_if   -> DecodeStage's own top-level ports (new agent)
//   - 4 block interfaces -> internal signals inside DecodeStage
//     (reused passive agents observe these through hierarchical
//      continuous assigns, since those signals are NOT top-level
//      DecodeStage ports)
//
// IMPORTANT: the assign statements below reference each block's
// interface signal names as PLACEHOLDERS. Confirm the exact port/signal
// names inside InstructionDecoder_if.sv / ControlUnit_if.sv /
// RegisterFile_if.sv / extend_unit_if.sv and correct any mismatches
// before compiling.
//==========================================================================
`timescale 1ns/1ps

import uvm_pkg::*;
`include "uvm_macros.svh"
import decode_stage_pkg::*;

module tb_top;

    logic clk;
    logic rst_n;

    // ---------------------------------------------------------------
    // Clock / reset generation
    // ---------------------------------------------------------------
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        rst_n = 0;
        repeat (4) @(posedge clk);
        rst_n = 1;
    end

    // ---------------------------------------------------------------
    // Stage-boundary interface (new) - drives/observes DecodeStage's
    // own top-level ports directly
    // ---------------------------------------------------------------
    decode_stage_if ds_if (.clk(clk), .rst_n(rst_n));

    // ---------------------------------------------------------------
    // Reused block-level interfaces - instantiated here, bound to
    // internal DecodeStage signals below (passive observation only)
    // ---------------------------------------------------------------
    InstructionDecoder_if id_if (.clk(clk));
    cu_if                 cu_vif (.clk(clk));
    RegisterFile_if       rf_if (.clk(clk), .rst_n(rst_n));
    extend_unit_if        eu_if (.clk(clk));

    // ---------------------------------------------------------------
    // DUT - real DecodeStage RTL
    // ---------------------------------------------------------------
    DecodeStage dut (
        .instr_out     (ds_if.instr_out),
        .result_ex     (ds_if.result_ex),
        .clk           (clk),
        .rst_n         (rst_n),
        .reg_wr_ie     (ds_if.reg_wr_ie),
        .reg_wr_commit (ds_if.reg_wr_commit),
        .rd_ie         (ds_if.rd_ie),

        .illegal_inst  (ds_if.illegal_inst),
        .ecall         (ds_if.ecall),
        .ebreak        (ds_if.ebreak),

        .csr_addr      (ds_if.csr_addr),
        .funct3        (ds_if.funct3),
        .zimm          (ds_if.zimm),
        .csr_imm_sel   (ds_if.csr_imm_sel),
        .csr_enable    (ds_if.csr_enable),
        .mret          (ds_if.mret),

        .use_rs1       (ds_if.use_rs1),
        .use_rs2       (ds_if.use_rs2),

        .rd_id         (ds_if.rd_id),
        .op_code_id    (ds_if.op_code_id),
        .fn_3_id       (ds_if.fn_3_id),
        .result_src_id (ds_if.result_src_id),
        .mem_wr_id     (ds_if.mem_wr_id),
        .mem_r_id      (ds_if.mem_r_id),
        .alu_ctrl_id   (ds_if.alu_ctrl_id),
        .alu_src_id    (ds_if.alu_src_id),
        .reg_wr_id     (ds_if.reg_wr_id),
        .rd_1_id       (ds_if.rd_1_id),
        .rd_2_id       (ds_if.rd_2_id),
        .imm_ex_id     (ds_if.imm_ex_id)
    );

    // ---------------------------------------------------------------
    // Bind block-level interface signals to internal DecodeStage nets
    // via hierarchical continuous assigns. PLACEHOLDER field names on
    // the *_if side - correct to match each block's real interface.
    // ---------------------------------------------------------------

    // InstructionDecoder internals - all fields per real InstructionDecoder_if.sv
    assign id_if.inst_out     = dut.instr_out;
    assign id_if.op_code      = dut.op_code;
    assign id_if.fn_3         = dut.fn_3;
    assign id_if.fn_7         = dut.fn_7;
    assign id_if.rs_1         = dut.rs_1;
    assign id_if.rs_2         = dut.rs_2;
    assign id_if.rd           = dut.rd;
    assign id_if.imm          = dut.imm;
    assign id_if.zimm         = dut.zimm;
    assign id_if.csr_imm_sel  = dut.csr_imm_sel;
    assign id_if.illegal_inst = dut.illegal_inst;
    assign id_if.ecall        = dut.ecall;
    assign id_if.ebreak       = dut.ebreak;
    assign id_if.csr_enable   = dut.csr_enable;
    assign id_if.mret         = dut.mret;

    // ControlUnit internals
    // NOTE: cu_vif.alu_ctrl is [5:0] but DecodeStage.s alu_ctrl_id is [3:0].
    assign cu_vif.op_code    = dut.op_code;
    assign cu_vif.fn_3       = dut.fn_3;
    assign cu_vif.fn_7       = dut.fn_7;
    assign cu_vif.op_code_id = dut.op_code_id;
    assign cu_vif.fn_3_id    = dut.fn_3_id;
    assign cu_vif.result_src = dut.result_src;
    assign cu_vif.mem_wr     = dut.mem_wr;
    assign cu_vif.mem_r      = dut.mem_r;
    assign cu_vif.alu_ctrl   = dut.alu_ctrl;
    assign cu_vif.alu_src    = dut.alu_src;
    assign cu_vif.reg_wr     = dut.reg_wr;
    assign cu_vif.use_rs1    = dut.use_rs1;
    assign cu_vif.use_rs2    = dut.use_rs2;
    assign cu_vif.imm_src    = dut.imm_src;

    // RegisterFile internals (write port is the true stage input;
    // read ports/data are internal to u_RegisterFile)
    // NOTE: reg_wr is now gated by reg_wr_commit, NOT reg_wr_ie -
    // reg_wr_ie is held across multi-cycle MUL/DIV/load-store stalls,
    // reg_wr_commit is the single-cycle qualified write pulse that
    // actually drives RegisterFile.reg_wr inside DecodeStage.sv.
    assign rf_if.rs1          = dut.rs_1;
    assign rf_if.rs2          = dut.rs_2;
    assign rf_if.rd           = dut.rd_ie;
    assign rf_if.reg_wr       = dut.reg_wr_commit;
    assign rf_if.wd           = dut.result_ex;
    assign rf_if.rd1          = dut.rd_1_id;
    assign rf_if.rd2          = dut.rd_2_id;

    // ExtendUnit internals
    // NOTE: eu_if.imm is declared [31:7] (25 bits) in extend_unit_if.sv.
    // DecodeStage's internal "imm" net is what's already wired directly
    // into the real ExtendUnit instance (.imm(imm) in DecodeStage.sv) -
    // connecting to that same net here, rather than re-deriving a slice
    // from instr_out, to guarantee this matches what the DUT itself sees.
    // If dut.imm is declared wider than 25 bits, this assign will
    // truncate to eu_if.imm's width automatically.
    assign eu_if.imm          = dut.imm;
    assign eu_if.imm_src      = dut.imm_src;
    assign eu_if.imm_ex       = dut.imm_ex_id;

    // ---------------------------------------------------------------
    // uvm_config_db virtual interface registration
    // ---------------------------------------------------------------
    // VCS coverage off
    initial begin
        uvm_config_db#(virtual decode_stage_if.DRIVER)::set(null, "*ds_agent*", "vif", ds_if);
        uvm_config_db#(virtual decode_stage_if.MONITOR)::set(null, "*ds_agent*", "vif", ds_if);

        uvm_config_db#(virtual InstructionDecoder_if)::set(null, "*id_agent*", "vif", id_if);
        uvm_config_db#(virtual cu_if)::set(null, "*cu_agt*", "cu_vif", cu_vif);
        uvm_config_db#(virtual RegisterFile_if)::set(null, "*rf_agent*", "vif", rf_if);
        uvm_config_db#(virtual extend_unit_if)::set(null, "*eu_agent*", "vif", eu_if);

        run_test();
    end

    // VCS coverage on
    // waveform dump
    initial begin
        $dumpfile("decode_stage_tb_top.vcd");
        $dumpvars(0, tb_top);
    end

endmodule : tb_top
