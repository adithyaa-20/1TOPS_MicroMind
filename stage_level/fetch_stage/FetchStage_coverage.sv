//=============================================================
// FetchStage_coverage.sv
//
// Implements the stage-level cross coverage listed in test plan
// Section 5. Per Section 3 ("Coverage collector / covergroup: Yes
// -- Extended with stage-level cross bins"), block-level
// covergroups are assumed reused inside the (now-passive)
// PC+4/IFU/PrefetchBuffer agents' own packages; this class adds
// only the NEW cross bins that only exist once blocks are
// composed.
//=============================================================
`ifndef FETCHSTAGE_COVERAGE_SV
`define FETCHSTAGE_COVERAGE_SV

class FetchStage_coverage extends uvm_subscriber #(FetchStage_txn);

  `uvm_component_utils(FetchStage_coverage)

  FetchStage_txn txn;

  typedef enum bit [1:0] {BUF_EMPTY, BUF_PARTIAL, BUF_FULL} buf_occ_e;
  buf_occ_e buf_occ;

  typedef enum bit [1:0] {RDR_NONE, RDR_TARGET, RDR_MRET, RDR_TRAP} redirect_e;
  redirect_e redirect_kind;

  covergroup cg_pc_src_x_control;
    option.per_instance = 1;
    cp_pc_src: coverpoint txn.pc_src {
      bins seq_    = {2'b00};
      bins target  = {2'b01};
      bins mret    = {2'b10};
      bins trap    = {2'b11};
    }
    cp_flush: coverpoint txn.flush_i;
    cp_stall: coverpoint txn.if_id_stall;

    cx_src_flush: cross cp_pc_src, cp_flush;
    cx_src_stall: cross cp_pc_src, cp_stall;
  endgroup

  covergroup cg_buffer_x_control;
    option.per_instance = 1;
    cp_buf_occ: coverpoint buf_occ;
    cp_flush:   coverpoint txn.flush_i;
    cp_stall:   coverpoint txn.if_id_stall;

    cx_occ_flush: cross cp_buf_occ, cp_flush;
    cx_occ_stall: cross cp_buf_occ, cp_stall;
  endgroup

  covergroup cg_fault_x_timing;
    option.per_instance = 1;
    cp_fault: coverpoint txn.instruction_access_fault;
    cp_flush: coverpoint txn.flush_i;
    cp_stall: coverpoint txn.if_id_stall;

    cx_fault_flush: cross cp_fault, cp_flush;
    cx_fault_stall: cross cp_fault, cp_stall;
  endgroup

  covergroup cg_redirect_x_occ;
    option.per_instance = 1;
    cp_redirect: coverpoint redirect_kind;
    cp_buf_occ:  coverpoint buf_occ;

    cx_redirect_occ: cross cp_redirect, cp_buf_occ;
  endgroup

  function new(string name, uvm_component parent);
    super.new(name, parent);
    cg_pc_src_x_control = new();
    cg_buffer_x_control = new();
    cg_fault_x_timing   = new();
    cg_redirect_x_occ   = new();
  endfunction

  function void write(FetchStage_txn t);
    txn = t;

    // Buffer_full is now routed out to the FetchStage boundary
    // (see FetchStage.sv output port + FetchStage_if.sv monitor
    // clocking block, added 2026-07-15), so real 3-state occupancy
    // can be derived directly instead of collapsing to a 2-state
    // empty/not-empty inference.
    if (t.buffer_empty)
      buf_occ = BUF_EMPTY;
    else if (t.buffer_full)
      buf_occ = BUF_FULL;
    else
      buf_occ = BUF_PARTIAL;

    if (t.flush_i)
      redirect_kind = RDR_NONE;
    else begin
      case (t.pc_src)
        2'b01:   redirect_kind = RDR_TARGET;
        2'b10:   redirect_kind = RDR_MRET;
        2'b11:   redirect_kind = RDR_TRAP;
        default: redirect_kind = RDR_NONE;
      endcase
    end

    cg_pc_src_x_control.sample();
    cg_buffer_x_control.sample();
    cg_fault_x_timing.sample();
    cg_redirect_x_occ.sample();
  endfunction

endclass : FetchStage_coverage

`endif
