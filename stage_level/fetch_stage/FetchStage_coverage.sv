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
//
// UPDATE 2026-08-18: RTL change wires pc_freeze directly into
// InstructionFetchUnit (previously it only reached Pc.v). Added
// cp_freeze plus two new crosses (cx_src_freeze, cx_occ_freeze) so
// "freeze asserted while X" is now a first-class stage-level
// interaction, not just an implicit PC-holding side effect.
//=============================================================
`ifndef FETCHSTAGE_COVERAGE_SV
`define FETCHSTAGE_COVERAGE_SV

class FetchStage_coverage extends uvm_subscriber #(FetchStage_txn);

  `uvm_component_utils(FetchStage_coverage)

  FetchStage_txn txn;

  typedef enum bit [1:0] {BUF_EMPTY, BUF_PARTIAL, BUF_FULL} buf_occ_e;
  buf_occ_e buf_occ;

  typedef enum bit [2:0] {RDR_NONE, RDR_TARGET, RDR_JALR, RDR_MRET, RDR_TRAP} redirect_e;
  redirect_e redirect_kind;

  covergroup cg_pc_src_x_control;
    option.per_instance = 1;
    cp_pc_src: coverpoint txn.pc_src {
      bins seq_    = {3'd0};
      bins target  = {3'd1};
      bins jalr    = {3'd2};
      bins mret    = {3'd3};
      bins trap    = {3'd4};
    }
    cp_flush:  coverpoint txn.flush_i;
    cp_stall:  coverpoint txn.if_id_stall;
    cp_freeze: coverpoint txn.pc_freeze;

    cx_src_flush:  cross cp_pc_src, cp_flush;
    cx_src_stall:  cross cp_pc_src, cp_stall;
    // New 2026-08-18: pc_freeze now reaches the IFU itself (not just
    // Pc.v), so a redirect arriving while frozen is a distinct
    // stage-level interaction worth its own bins.
    cx_src_freeze: cross cp_pc_src, cp_freeze;
  endgroup

  covergroup cg_buffer_x_control;
    option.per_instance = 1;
    cp_buf_occ: coverpoint buf_occ;
    cp_flush:   coverpoint txn.flush_i;
    cp_stall:   coverpoint txn.if_id_stall;
    cp_freeze:  coverpoint txn.pc_freeze;

    cx_occ_flush:  cross cp_buf_occ, cp_flush;
    cx_occ_stall:  cross cp_buf_occ, cp_stall;
    // New 2026-08-18: closes "frozen while buffer at each occupancy
    // level" now that freeze can also suppress new IFU fetches
    // (previously buffer occupancy could only change due to
    // if_id_stall/flush while frozen, since pc_freeze didn't touch
    // the IFU's own fetch cadence).
    cx_occ_freeze: cross cp_buf_occ, cp_freeze;
  endgroup

  covergroup cg_fault_x_timing;
    option.per_instance = 1;
    cp_fault: coverpoint txn.instruction_access_fault;
    cp_flush: coverpoint txn.flush_i;
    cp_stall: coverpoint txn.if_id_stall;

    // (fault=1,flush=1) is architecturally unreachable: RTL priority
    // in InstructionFetchUnit.v line 154-159 always resolves flush
    // before checking axi_rresp -- a flush_i/flush_pending zeroes the
    // output and skips the fault branch entirely, so the two can
    // never be observed true together on the same monitored txn.
    // Verified empirically 2026-07-19.
    cx_fault_flush: cross cp_fault, cp_flush {
      ignore_bins impossible = binsof(cp_fault) intersect {1} && binsof(cp_flush) intersect {1};
    }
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
        3'd1:    redirect_kind = RDR_TARGET;
        3'd2:    redirect_kind = RDR_JALR;
        3'd3:    redirect_kind = RDR_MRET;
        3'd4:    redirect_kind = RDR_TRAP;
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
