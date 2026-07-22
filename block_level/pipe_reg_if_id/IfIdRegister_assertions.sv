`ifndef IFIDREGISTER_ASSERTIONS_SV
`define IFIDREGISTER_ASSERTIONS_SV

module IfIdRegister_assertions (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        if_id_flush_mux,
    input  logic        if_id_stall,
    input  logic [31:0] instr_out_in,
    input  logic [31:0] pc_out_in,
    input  logic [31:0] pc_next_in,
    input  logic        buffer_empty_in,
    input  logic [31:0] instr_out,
    input  logic [31:0] pc_out,
    input  logic [31:0] pc_next,
    input  logic        buffer_empty,
    input  logic [4:0]  instr_19_15,
    input  logic [4:0]  instr_24_20
);


    `define IFID_CLEARED_STATE \
        (instr_out == 32'h0 && pc_out == 32'h0 && \
         pc_next   == 32'h0 && buffer_empty == 1'b1)

    // ─── A-01 : Async reset clears all outputs ─────────────────
    property p_a01_async_reset;
        @(posedge clk) $fell(rst_n) |-> ##[0:1] `IFID_CLEARED_STATE;
    endproperty
    A_01: assert property (p_a01_async_reset)
        else `uvm_error("ASSERT","A-01: Async reset did not clear outputs")
    COV_A01: cover property (p_a01_async_reset);

    // ─── A-02 : Sync flush clears all outputs next cycle ───────
    property p_a02_sync_flush;
        @(posedge clk) disable iff (!rst_n)
        if_id_flush_mux |=> `IFID_CLEARED_STATE;
    endproperty
    A_02: assert property (p_a02_sync_flush)
        else `uvm_error("ASSERT","A-02: Sync flush did not clear outputs")
    COV_A02: cover property (p_a02_sync_flush);

    // ─── A-03 : Normal capture — instr_out latency ─────────────
    property p_a03_instr_normal;
        @(posedge clk) disable iff (!rst_n)
        (!if_id_flush_mux && !if_id_stall)
        |=> (instr_out == $past(instr_out_in));
    endproperty
    A_03: assert property (p_a03_instr_normal)
        else `uvm_error("ASSERT","A-03: instr_out mismatch (normal capture)")
    COV_A03: cover property (p_a03_instr_normal);

    // ─── A-04 : Normal capture — pc_out latency ────────────────
    property p_a04_pcout_normal;
        @(posedge clk) disable iff (!rst_n)
        (!if_id_flush_mux && !if_id_stall)
        |=> (pc_out == $past(pc_out_in));
    endproperty
    A_04: assert property (p_a04_pcout_normal)
        else `uvm_error("ASSERT","A-04: pc_out mismatch (normal capture)")
    COV_A04: cover property (p_a04_pcout_normal);

    // ─── A-05 : Normal capture — pc_next latency ───────────────
    property p_a05_pcnext_normal;
        @(posedge clk) disable iff (!rst_n)
        (!if_id_flush_mux && !if_id_stall)
        |=> (pc_next == $past(pc_next_in));
    endproperty
    A_05: assert property (p_a05_pcnext_normal)
        else `uvm_error("ASSERT","A-05: pc_next mismatch (normal capture)")
    COV_A05: cover property (p_a05_pcnext_normal);

    // ─── A-06 : Normal capture — buffer_empty latency ──────────
    property p_a06_bufempty_normal;
        @(posedge clk) disable iff (!rst_n)
        (!if_id_flush_mux && !if_id_stall)
        |=> (buffer_empty == $past(buffer_empty_in));
    endproperty
    A_06: assert property (p_a06_bufempty_normal)
        else `uvm_error("ASSERT","A-06: buffer_empty mismatch (normal capture)")
    COV_A06: cover property (p_a06_bufempty_normal);

    // ─── A-07 : Stall — instr_out unchanged ────────────────────
    property p_a07_instr_stall;
        @(posedge clk) disable iff (!rst_n)
        (!if_id_flush_mux && if_id_stall)
        |=> (instr_out == $past(instr_out));
    endproperty
    A_07: assert property (p_a07_instr_stall)
        else `uvm_error("ASSERT","A-07: instr_out changed during stall!")
    COV_A07: cover property (p_a07_instr_stall);

    // ─── A-08 : Stall — pc_out unchanged ───────────────────────
    property p_a08_pcout_stall;
        @(posedge clk) disable iff (!rst_n)
        (!if_id_flush_mux && if_id_stall)
        |=> (pc_out == $past(pc_out));
    endproperty
    A_08: assert property (p_a08_pcout_stall)
        else `uvm_error("ASSERT","A-08: pc_out changed during stall!")
    COV_A08: cover property (p_a08_pcout_stall);

    // ─── A-09 : Stall — pc_next unchanged ──────────────────────
    property p_a09_pcnext_stall;
        @(posedge clk) disable iff (!rst_n)
        (!if_id_flush_mux && if_id_stall)
        |=> (pc_next == $past(pc_next));
    endproperty
    A_09: assert property (p_a09_pcnext_stall)
        else `uvm_error("ASSERT","A-09: pc_next changed during stall!")
    COV_A09: cover property (p_a09_pcnext_stall);

    // ─── A-10 : Stall — buffer_empty unchanged ─────────────────
    property p_a10_bufempty_stall;
        @(posedge clk) disable iff (!rst_n)
        (!if_id_flush_mux && if_id_stall)
        |=> (buffer_empty == $past(buffer_empty));
    endproperty
    A_10: assert property (p_a10_bufempty_stall)
        else `uvm_error("ASSERT","A-10: buffer_empty changed during stall!")
    COV_A10: cover property (p_a10_bufempty_stall);

    // ─── A-11 : Flush clears instr_out ─────────────────────────
    property p_a11_flush_no_instr;
        @(posedge clk) disable iff (!rst_n)
        if_id_flush_mux |=> (instr_out == 32'h0);
    endproperty
    A_11: assert property (p_a11_flush_no_instr)
        else `uvm_error("ASSERT","A-11: instr_out non-zero after flush!")
    COV_A11: cover property (p_a11_flush_no_instr);

    // ─── A-12 : Flush sets buffer_empty = 1 ────────────────────
    property p_a12_flush_buf_empty;
        @(posedge clk) disable iff (!rst_n)
        if_id_flush_mux |=> (buffer_empty == 1'b1);
    endproperty
    A_12: assert property (p_a12_flush_buf_empty)
        else `uvm_error("ASSERT","A-12: buffer_empty not set after flush!")
    COV_A12: cover property (p_a12_flush_buf_empty);

    // ─── A-13 : Flush clears pc_out ────────────────────────────
    property p_a13_flush_no_pc_out;
        @(posedge clk) disable iff (!rst_n)
        if_id_flush_mux |=> (pc_out == 32'h0);
    endproperty
    A_13: assert property (p_a13_flush_no_pc_out)
        else `uvm_error("ASSERT","A-13: pc_out non-zero after flush!")
    COV_A13: cover property (p_a13_flush_no_pc_out);

    // ─── A-14 : Flush clears pc_next ───────────────────────────
    property p_a14_flush_no_pc_next;
        @(posedge clk) disable iff (!rst_n)
        if_id_flush_mux |=> (pc_next == 32'h0);
    endproperty
    A_14: assert property (p_a14_flush_no_pc_next)
        else `uvm_error("ASSERT","A-14: pc_next non-zero after flush!")
    COV_A14: cover property (p_a14_flush_no_pc_next);

    // ─── A-15 : Reset priority over flush ──────────────────────
    property p_a15_rst_over_flush;
        @(posedge clk)
        (!rst_n && if_id_flush_mux)
        |-> ##[0:1] `IFID_CLEARED_STATE;
    endproperty
    A_15: assert property (p_a15_rst_over_flush)
        else `uvm_error("ASSERT","A-15: Reset did not dominate flush!")
    COV_A15: cover property (p_a15_rst_over_flush);

    // ─── A-16 : instr_19_15 combinational correctness ──────────
    property p_a16_comb_rs1;
        @(posedge clk) disable iff (!rst_n)
        instr_19_15 == instr_out[19:15];
    endproperty
    A_16: assert property (p_a16_comb_rs1)
        else `uvm_error("ASSERT","A-16: instr_19_15 != instr_out[19:15]")
    COV_A16: cover property (p_a16_comb_rs1);

    // ─── A-17 : instr_24_20 combinational correctness ──────────
    property p_a17_comb_rs2;
        @(posedge clk) disable iff (!rst_n)
        instr_24_20 == instr_out[24:20];
    endproperty
    A_17: assert property (p_a17_comb_rs2)
        else `uvm_error("ASSERT","A-17: instr_24_20 != instr_out[24:20]")
    COV_A17: cover property (p_a17_comb_rs2);

    // ─── A-18 : No X/Z on registered outputs ───────────────────
    // Rewritten as properties to avoid uncoverable always-block branches
    property p_a18_no_xz_instr_out;
        @(posedge clk) disable iff (!rst_n)
        (^instr_out !== 1'bx);
    endproperty
    A_18a: assert property (p_a18_no_xz_instr_out)
        else `uvm_error("ASSERT","A-18: X/Z on instr_out")
    COV_A18a: cover property (p_a18_no_xz_instr_out);

    property p_a18_no_xz_pc_out;
        @(posedge clk) disable iff (!rst_n)
        (^pc_out !== 1'bx);
    endproperty
    A_18b: assert property (p_a18_no_xz_pc_out)
        else `uvm_error("ASSERT","A-18: X/Z on pc_out")
    COV_A18b: cover property (p_a18_no_xz_pc_out);

    property p_a18_no_xz_pc_next;
        @(posedge clk) disable iff (!rst_n)
        (^pc_next !== 1'bx);
    endproperty
    A_18c: assert property (p_a18_no_xz_pc_next)
        else `uvm_error("ASSERT","A-18: X/Z on pc_next")
    COV_A18c: cover property (p_a18_no_xz_pc_next);

    property p_a18_no_xz_buf_empty;
        @(posedge clk) disable iff (!rst_n)
        (^buffer_empty !== 1'bx);
    endproperty
    A_18d: assert property (p_a18_no_xz_buf_empty)
        else `uvm_error("ASSERT","A-18: X/Z on buffer_empty")
    COV_A18d: cover property (p_a18_no_xz_buf_empty);

    // ─── A-19 : No X/Z on combinational outputs ─────────────────
    property p_a19_no_xz_instr_19_15;
        @(posedge clk) disable iff (!rst_n)
        (^instr_19_15 !== 1'bx);
    endproperty
    A_19a: assert property (p_a19_no_xz_instr_19_15)
        else `uvm_error("ASSERT","A-19: X/Z on instr_19_15")
    COV_A19a: cover property (p_a19_no_xz_instr_19_15);

    property p_a19_no_xz_instr_24_20;
        @(posedge clk) disable iff (!rst_n)
        (^instr_24_20 !== 1'bx);
    endproperty
    A_19b: assert property (p_a19_no_xz_instr_24_20)
        else `uvm_error("ASSERT","A-19: X/Z on instr_24_20")
    COV_A19b: cover property (p_a19_no_xz_instr_24_20);

    // ─── A-20 : Reset and flush produce identical cleared state ─
    property p_a20_same_clear;
        @(posedge clk)
        (if_id_flush_mux || !rst_n)
        |=> `IFID_CLEARED_STATE;
    endproperty
    A_20: assert property (p_a20_same_clear)
        else `uvm_error("ASSERT","A-20: Reset/flush cleared state mismatch")
    COV_A20: cover property (p_a20_same_clear);

    `undef IFID_CLEARED_STATE

endmodule : IfIdRegister_assertions
`endif // IFIDREGISTER_ASSERTIONS_SV
