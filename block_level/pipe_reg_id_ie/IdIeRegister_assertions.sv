`ifndef IDIEREGISTER_ASSERTIONS_SV
`define IDIEREGISTER_ASSERTIONS_SV
// ============================================================
// FILE    : IdIeRegister_assertions.sv
// DUT     : IdIeRegister
// PURPOSE : Concurrent SVA assertions for IdIeRegister.
//           Bound to DUT with 'bind' in tb_top.
//           Must be compiled OUTSIDE any package.
//
// Assertions cover:
//   A-01 : Async reset clears all 14 outputs immediately
//   A-02 : Sync flush clears all 14 outputs on next posedge
//   A-03 : Normal capture — op_code_ie  = prev op_code_id
//   A-04 : Normal capture — fn_3_ie     = prev fn_3_id
//   A-05 : Normal capture — alu_ctrl_ie = prev alu_ctrl_id
//   A-06 : Normal capture — result_src_ie = prev result_src_id
//   A-07 : Normal capture — mem_wr_ie   = prev mem_wr_id
//   A-08 : Normal capture — mem_r_ie    = prev mem_r_id
//   A-09 : Normal capture — reg_wr_ie   = prev reg_wr_id
//   A-10 : Normal capture — rd_1_ie     = prev rd_1_id
//   A-11 : Normal capture — rd_2_ie     = prev rd_2_id
//   A-12 : Normal capture — rd_ie       = prev rd_id
//   A-13 : Normal capture — pc_out_ie   = prev pc_out_id
//   A-14 : Normal capture — imm_ex_ie   = prev imm_ex_id
//   A-15 : Normal capture — pc_next_ie  = prev pc_next_id
//   A-16 : Flush — rd_1_ie and rd_2_ie must be 0
//   A-17 : Flush — reg_wr_ie must be 0
//   A-18 : Flush — mem_wr_ie must be 0
//   A-19 : No X/Z on any output (clocked check)
//   A-20 : Reset and flush produce identical cleared state
// ============================================================

module IdIeRegister_assertions (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        id_ie_flush,
    // Inputs
    input  logic [6:0]  op_code_id,
    input  logic [2:0]  fn_3_id,
    input  logic [2:0]  result_src_id,
    input  logic        mem_wr_id,
    input  logic        mem_r_id,
    input  logic [5:0]  alu_ctrl_id,
    input  logic        alu_src_id,
    input  logic        reg_wr_id,
    input  logic [31:0] rd_1_id,
    input  logic [31:0] rd_2_id,
    input  logic [4:0]  rd_id,
    input  logic [31:0] pc_out_id,
    input  logic [31:0] imm_ex_id,
    input  logic [31:0] pc_next_id,
    // Outputs
    input  logic [6:0]  op_code_ie,
    input  logic [2:0]  fn_3_ie,
    input  logic [2:0]  result_src_ie,
    input  logic        mem_wr_ie,
    input  logic        mem_r_ie,
    input  logic [5:0]  alu_ctrl_ie,
    input  logic        alu_src_ie,
    input  logic        reg_wr_ie,
    input  logic [31:0] rd_1_ie,
    input  logic [31:0] rd_2_ie,
    input  logic [4:0]  rd_ie,
    input  logic [31:0] pc_out_ie,
    input  logic [31:0] imm_ex_ie,
    input  logic [31:0] pc_next_ie
);

    
    `include "uvm_macros.svh"
    import uvm_pkg::*;        
    

    // ── Helper: cleared state ──────────────────────────────────
    // RTL clears all 14 outputs to 0 on reset or flush
    `define IDIE_CLEARED_STATE \
        (op_code_ie    == 7'h0  && \
         fn_3_ie       == 3'h0  && \
         result_src_ie == 3'h0  && \
         mem_wr_ie     == 1'b0  && \
         mem_r_ie      == 1'b0  && \
         alu_ctrl_ie   == 6'h0  && \
         alu_src_ie    == 1'b0  && \
         reg_wr_ie     == 1'b0  && \
         rd_1_ie       == 32'h0 && \
         rd_2_ie       == 32'h0 && \
         rd_ie         == 5'h0  && \
         pc_out_ie     == 32'h0 && \
         imm_ex_ie     == 32'h0 && \
         pc_next_ie    == 32'h0)

    // ─── A-01 : Async reset clears all 14 outputs ──────────────
    property p_a01_async_reset;
        @(negedge rst_n)
        ##[0:1] `IDIE_CLEARED_STATE;
    endproperty
    A_01: assert property (p_a01_async_reset)
        else `uvm_error("ASSERT","A-01: Async reset did not clear all outputs")
    COV_A01: cover property (p_a01_async_reset);

    // ─── A-02 : Sync flush clears all 14 outputs next cycle ────
    property p_a02_sync_flush;
        @(posedge clk) disable iff (!rst_n)
        id_ie_flush |=> `IDIE_CLEARED_STATE;
    endproperty
    A_02: assert property (p_a02_sync_flush)
        else `uvm_error("ASSERT","A-02: Sync flush did not clear all outputs")
    COV_A02: cover property (p_a02_sync_flush);

    // ─── A-03 : op_code captured with 1-cycle latency ──────────
    property p_a03_op_code;
        @(posedge clk) disable iff (!rst_n)
        !id_ie_flush |=> (op_code_ie == $past(op_code_id));
    endproperty
    A_03: assert property (p_a03_op_code)
        else `uvm_error("ASSERT","A-03: op_code_ie mismatch")
    COV_A03: cover property (p_a03_op_code);

    // ─── A-04 : fn_3 captured with 1-cycle latency ─────────────
    property p_a04_fn3;
        @(posedge clk) disable iff (!rst_n)
        !id_ie_flush |=> (fn_3_ie == $past(fn_3_id));
    endproperty
    A_04: assert property (p_a04_fn3)
        else `uvm_error("ASSERT","A-04: fn_3_ie mismatch")
    COV_A04: cover property (p_a04_fn3);

    // ─── A-05 : alu_ctrl captured with 1-cycle latency ─────────
    property p_a05_alu_ctrl;
        @(posedge clk) disable iff (!rst_n)
        !id_ie_flush |=> (alu_ctrl_ie == $past(alu_ctrl_id));
    endproperty
    A_05: assert property (p_a05_alu_ctrl)
        else `uvm_error("ASSERT","A-05: alu_ctrl_ie mismatch")
    COV_A05: cover property (p_a05_alu_ctrl);

    // ─── A-06 : result_src captured with 1-cycle latency ───────
    property p_a06_result_src;
        @(posedge clk) disable iff (!rst_n)
        !id_ie_flush |=> (result_src_ie == $past(result_src_id));
    endproperty
    A_06: assert property (p_a06_result_src)
        else `uvm_error("ASSERT","A-06: result_src_ie mismatch")
    COV_A06: cover property (p_a06_result_src);

    // ─── A-07 : mem_wr captured with 1-cycle latency ───────────
    property p_a07_mem_wr;
        @(posedge clk) disable iff (!rst_n)
        !id_ie_flush |=> (mem_wr_ie == $past(mem_wr_id));
    endproperty
    A_07: assert property (p_a07_mem_wr)
        else `uvm_error("ASSERT","A-07: mem_wr_ie mismatch")
    COV_A07: cover property (p_a07_mem_wr);

    // ─── A-08 : mem_r captured with 1-cycle latency ────────────
    property p_a08_mem_r;
        @(posedge clk) disable iff (!rst_n)
        !id_ie_flush |=> (mem_r_ie == $past(mem_r_id));
    endproperty
    A_08: assert property (p_a08_mem_r)
        else `uvm_error("ASSERT","A-08: mem_r_ie mismatch")
    COV_A08: cover property (p_a08_mem_r);

    // ─── A-09 : reg_wr captured with 1-cycle latency ───────────
    property p_a09_reg_wr;
        @(posedge clk) disable iff (!rst_n)
        !id_ie_flush |=> (reg_wr_ie == $past(reg_wr_id));
    endproperty
    A_09: assert property (p_a09_reg_wr)
        else `uvm_error("ASSERT","A-09: reg_wr_ie mismatch")
    COV_A09: cover property (p_a09_reg_wr);

    // ─── A-10 : rd_1 (32 bits) captured with 1-cycle latency ───
    property p_a10_rd1;
        @(posedge clk) disable iff (!rst_n)
        !id_ie_flush |=> (rd_1_ie == $past(rd_1_id));
    endproperty
    A_10: assert property (p_a10_rd1)
        else `uvm_error("ASSERT","A-10: rd_1_ie mismatch")
    COV_A10: cover property (p_a10_rd1);

    // ─── A-11 : rd_2 (32 bits) captured with 1-cycle latency ───
    property p_a11_rd2;
        @(posedge clk) disable iff (!rst_n)
        !id_ie_flush |=> (rd_2_ie == $past(rd_2_id));
    endproperty
    A_11: assert property (p_a11_rd2)
        else `uvm_error("ASSERT","A-11: rd_2_ie mismatch")
    COV_A11: cover property (p_a11_rd2);

    // ─── A-12 : rd_id (5 bits) captured with 1-cycle latency ───
    property p_a12_rd;
        @(posedge clk) disable iff (!rst_n)
        !id_ie_flush |=> (rd_ie == $past(rd_id));
    endproperty
    A_12: assert property (p_a12_rd)
        else `uvm_error("ASSERT","A-12: rd_ie mismatch")
    COV_A12: cover property (p_a12_rd);

    // ─── A-13 : pc_out (32 bits) captured with 1-cycle latency ─
    property p_a13_pc_out;
        @(posedge clk) disable iff (!rst_n)
        !id_ie_flush |=> (pc_out_ie == $past(pc_out_id));
    endproperty
    A_13: assert property (p_a13_pc_out)
        else `uvm_error("ASSERT","A-13: pc_out_ie mismatch")
    COV_A13: cover property (p_a13_pc_out);

    // ─── A-14 : imm_ex (32 bits) captured with 1-cycle latency ─
    property p_a14_imm_ex;
        @(posedge clk) disable iff (!rst_n)
        !id_ie_flush |=> (imm_ex_ie == $past(imm_ex_id));
    endproperty
    A_14: assert property (p_a14_imm_ex)
        else `uvm_error("ASSERT","A-14: imm_ex_ie mismatch")
    COV_A14: cover property (p_a14_imm_ex);

    // ─── A-15 : pc_next (32 bits) captured with 1-cycle latency
    property p_a15_pc_next;
        @(posedge clk) disable iff (!rst_n)
        !id_ie_flush |=> (pc_next_ie == $past(pc_next_id));
    endproperty
    A_15: assert property (p_a15_pc_next)
        else `uvm_error("ASSERT","A-15: pc_next_ie mismatch")
    COV_A15: cover property (p_a15_pc_next);

    // ─── A-16 : Flush — rd_1_ie and rd_2_ie must be 0 ──────────
    property p_a16_flush_no_rd;
        @(posedge clk) disable iff (!rst_n)
        id_ie_flush |=> (rd_1_ie == 32'h0 && rd_2_ie == 32'h0);
    endproperty
    A_16: assert property (p_a16_flush_no_rd)
        else `uvm_error("ASSERT",
            "A-16: rd_1_ie or rd_2_ie non-zero after flush")
    COV_A16: cover property (p_a16_flush_no_rd);

    // ─── A-17 : Flush — reg_wr_ie must be 0 ────────────────────
    property p_a17_flush_no_reg_wr;
        @(posedge clk) disable iff (!rst_n)
        id_ie_flush |=> (reg_wr_ie == 1'b0);
    endproperty
    A_17: assert property (p_a17_flush_no_reg_wr)
        else `uvm_error("ASSERT",
            "A-17: reg_wr_ie=1 after flush — writeback hazard!")
    COV_A17: cover property (p_a17_flush_no_reg_wr);

    // ─── A-18 : Flush — mem_wr_ie must be 0 ────────────────────
    property p_a18_flush_no_mem_wr;
        @(posedge clk) disable iff (!rst_n)
        id_ie_flush |=> (mem_wr_ie == 1'b0);
    endproperty
    A_18: assert property (p_a18_flush_no_mem_wr)
        else `uvm_error("ASSERT",
            "A-18: mem_wr_ie=1 after flush — memory write hazard!")
    COV_A18: cover property (p_a18_flush_no_mem_wr);

    // ─── A-19 : No X/Z on any output (clocked check) ───────────
    always @(posedge clk) begin : A_19_NO_XZ
        if (rst_n) begin
            if (^op_code_ie    === 1'bx)
                `uvm_error("ASSERT","A-19: X/Z on op_code_ie")
            if (^fn_3_ie       === 1'bx)
                `uvm_error("ASSERT","A-19: X/Z on fn_3_ie")
            if (^result_src_ie === 1'bx)
                `uvm_error("ASSERT","A-19: X/Z on result_src_ie")
            if (^alu_ctrl_ie   === 1'bx)
                `uvm_error("ASSERT","A-19: X/Z on alu_ctrl_ie")
            if (^rd_1_ie       === 1'bx)
                `uvm_error("ASSERT","A-19: X/Z on rd_1_ie")
            if (^rd_2_ie       === 1'bx)
                `uvm_error("ASSERT","A-19: X/Z on rd_2_ie")
            if (^rd_ie         === 1'bx)
                `uvm_error("ASSERT","A-19: X/Z on rd_ie")
            if (^pc_out_ie     === 1'bx)
                `uvm_error("ASSERT","A-19: X/Z on pc_out_ie")
            if (^imm_ex_ie     === 1'bx)
                `uvm_error("ASSERT","A-19: X/Z on imm_ex_ie")
            if (^pc_next_ie    === 1'bx)
                `uvm_error("ASSERT","A-19: X/Z on pc_next_ie")
        end
    end

    // ─── A-20 : Reset and flush produce identical cleared state ─
    property p_a20_same_clear;
        @(posedge clk)
        (id_ie_flush || !rst_n) |=> `IDIE_CLEARED_STATE;
    endproperty
    A_20: assert property (p_a20_same_clear)
        else `uvm_error("ASSERT",
            "A-20: Reset/flush cleared state mismatch")
    COV_A20: cover property (p_a20_same_clear);

    `undef IDIE_CLEARED_STATE

endmodule : IdIeRegister_assertions
`endif // IDIEREGISTER_ASSERTIONS_SV
