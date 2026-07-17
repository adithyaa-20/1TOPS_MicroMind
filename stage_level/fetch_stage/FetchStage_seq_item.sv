//=============================================================
// FetchStage_seq_item.sv
//
// Single stage-level transaction. The PC-agent is the sole
// UVM_ACTIVE stimulus source (per test plan Section 3), so this
// item carries both:
//   (a) PC mux control for one cycle, and
//   (b) instruction-memory responder behavior for that cycle
//       (latency / fault injection), since the driver also plays
//       the AXI4-Lite slave role for the passive IFU agent.
//
// PC_SRC ENCODING NOT YET CONFIRMED: values below (SEQ/TARGET/
// MRET/TRAP/JALR) are placeholders mirroring the block-level
// PcSrcCtrlUnit encoding used earlier in this project. Update
// PC_SRC_* localparams to match header.vh / riscv_pkg before
// running -- everything downstream (driver, sequences, scoreboard)
// keys off these symbolic names, not raw values, so a single edit
// here should be enough to correct it project-wide.
//=============================================================
`ifndef FETCHSTAGE_SEQ_ITEM_SV
`define FETCHSTAGE_SEQ_ITEM_SV

class FetchStage_seq_item extends uvm_sequence_item;

  // -------- PC_SRC encoding (CONFIRM against header.vh) --------
  localparam bit [1:0] PC_SRC_SEQ    = 2'b00; // PC+4 sequential
  localparam bit [1:0] PC_SRC_TARGET = 2'b01; // branch/jump target
  localparam bit [1:0] PC_SRC_MRET   = 2'b10;
  localparam bit [1:0] PC_SRC_TRAP   = 2'b11;
  // JALR is modeled as PC_SRC_TARGET sourced from jalr_pc in the
  // driver -- confirm whether the real mux has a distinct JALR
  // select value instead.

  //-----------------------------------------------------------
  // PC control fields
  //-----------------------------------------------------------
  rand bit [1:0]  pc_src;
  rand bit        pc_freeze;
  rand bit [31:0] pc_target;
  rand bit [31:0] jalr_pc;
  rand bit [31:0] mret_pc;
  rand bit [31:0] trap_pc;

  //-----------------------------------------------------------
  // Pipeline control
  //-----------------------------------------------------------
  rand bit        if_id_stall;   // = test plan "STALL_I"
  rand bit        flush_i;

  //-----------------------------------------------------------
  // Instruction memory responder behavior (env plays AXI slave)
  //-----------------------------------------------------------
  rand bit [31:0] rdata;
  rand int        resp_latency;   // extra cycles before RVALID
  rand bit        inject_fault;   // forces RRESP = SLVERR
  rand bit        force_buffer_full; // future hook: currently
                                      // Buffer_full is DUT-internal
                                      // and cannot be forced from
                                      // outside; kept for scoreboard
                                      // bookkeeping / TC-IF-020 intent

  constraint c_latency { resp_latency inside {[0:8]}; }

  constraint c_default_pc_src {
    pc_src dist {
      PC_SRC_SEQ    := 60,
      PC_SRC_TARGET := 20,
      PC_SRC_MRET   := 10,
      PC_SRC_TRAP   := 10
    };
  }

  constraint c_light_flush_stall {
    if_id_stall dist {0 := 85, 1 := 15};
    flush_i     dist {0 := 90, 1 := 10};
  }

  constraint c_rare_fault { inject_fault dist {0 := 95, 1 := 5}; }

  `uvm_object_utils_begin(FetchStage_seq_item)
    `uvm_field_int(pc_src,            UVM_ALL_ON)
    `uvm_field_int(pc_freeze,         UVM_ALL_ON)
    `uvm_field_int(pc_target,         UVM_ALL_ON)
    `uvm_field_int(jalr_pc,           UVM_ALL_ON)
    `uvm_field_int(mret_pc,           UVM_ALL_ON)
    `uvm_field_int(trap_pc,           UVM_ALL_ON)
    `uvm_field_int(if_id_stall,       UVM_ALL_ON)
    `uvm_field_int(flush_i,           UVM_ALL_ON)
    `uvm_field_int(rdata,             UVM_ALL_ON)
    `uvm_field_int(resp_latency,      UVM_ALL_ON)
    `uvm_field_int(inject_fault,      UVM_ALL_ON)
    `uvm_field_int(force_buffer_full, UVM_ALL_ON)
  `uvm_object_utils_end

  function new(string name = "FetchStage_seq_item");
    super.new(name);
  endfunction

endclass : FetchStage_seq_item

`endif
