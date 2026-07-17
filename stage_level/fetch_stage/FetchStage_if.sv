//=============================================================
// FetchStage_if.sv
//
// Stage-level virtual interface for the composed IF stage
// (PC Mux/Register -> PC+4 Adder -> Instruction Fetch ->
//  Prefetch Buffer -> IF/ID boundary).
//
// NOTE: no separate IF/ID register module is instantiated inside
// FetchStage.sv as provided -- instr_out/pc_out ARE the IF/ID
// boundary outputs for this environment. If a discrete
// IfIdRegister.v gets folded into FetchStage later, this
// interface and the scoreboard's "IF/ID" checks will need an
// extra pipe stage.
//
// NOTE (flagged, not yet confirmed): STALL_I in the test plan is
// treated here as `if_id_stall` (an actual FetchStage INPUT).
// `stall_i` is a FetchStage OUTPUT (IFU-generated backpressure)
// and is monitored only, never driven.
// INSTRUCTION_ACCESS_FAULT is likewise a FetchStage OUTPUT here;
// stage-level fault stimulus is produced indirectly by driving
// AXI RRESP = SLVERR/DECERR from the memory responder side of
// this same interface.
//=============================================================
`ifndef FETCHSTAGE_IF_SV
`define FETCHSTAGE_IF_SV

interface FetchStage_if #(
    parameter int ADDR_WIDTH = `PC_WIDTH,
    parameter int DATA_WIDTH = `PC_WIDTH,
    parameter int PC_SRC_W   = `PC_SRC_WIDTH
)(
    input logic clk,
    input logic rst_n
);

  //-----------------------------------------------------------
  // PC Control (driven by PC-agent / active side)
  //-----------------------------------------------------------
  logic [PC_SRC_W-1:0]   pc_src;
  logic                  pc_freeze;
  logic [ADDR_WIDTH-1:0] pc_target;
  logic [ADDR_WIDTH-1:0] jalr_pc;
  logic [ADDR_WIDTH-1:0] mret_pc;
  logic [ADDR_WIDTH-1:0] trap_pc;

  //-----------------------------------------------------------
  // Decode / IF-ID interface
  //-----------------------------------------------------------
  logic                  if_id_stall;     // driven (this is "STALL_I" stimulus)
  logic [DATA_WIDTH-1:0] instr_out;       // monitored - IF/ID boundary
  logic [ADDR_WIDTH-1:0] pc_out;          // monitored - IF/ID boundary
  logic                  buffer_empty;    // monitored
  logic                  buffer_full;     // monitored

  //-----------------------------------------------------------
  // Flush
  //-----------------------------------------------------------
  logic                  flush_i;         // driven

  //-----------------------------------------------------------
  // AXI4-Lite instruction memory (env acts as the memory/slave)
  //-----------------------------------------------------------
  logic [ADDR_WIDTH-1:0] i_axi_araddr;    // monitored (DUT->mem)
  logic                  i_axi_arvalid;   // monitored (DUT->mem)
  logic                  i_axi_arready;   // driven     (mem->DUT)

  logic [DATA_WIDTH-1:0] i_axi_rdata;     // driven     (mem->DUT)
  logic [1:0]            i_axi_rresp;     // driven     (mem->DUT)
  logic                  i_axi_rvalid;    // driven     (mem->DUT)
  logic                  i_axi_rready;    // monitored  (DUT->mem)

  //-----------------------------------------------------------
  // Status (monitored only)
  //-----------------------------------------------------------
  logic                  stall_i;
  logic                  instruction_access_fault;
  logic [ADDR_WIDTH-1:0] pc_next_in;
  logic [ADDR_WIDTH-1:0] pc_current;

  //-----------------------------------------------------------
  // Driver clocking block (PC side + memory responder side)
  //-----------------------------------------------------------
  clocking drv_cb @(posedge clk);
    output pc_src, pc_freeze, pc_target, jalr_pc, mret_pc, trap_pc;
    output if_id_stall, flush_i;
    output i_axi_arready, i_axi_rdata, i_axi_rresp, i_axi_rvalid;
    input  i_axi_araddr, i_axi_arvalid, i_axi_rready;
    input  pc_current, pc_next_in, stall_i, instruction_access_fault;
  endclocking

  //-----------------------------------------------------------
  // Monitor clocking block (samples everything, drives nothing)
  //-----------------------------------------------------------
  clocking mon_cb @(posedge clk);
    input pc_src, pc_freeze, pc_target, jalr_pc, mret_pc, trap_pc;
    input if_id_stall, flush_i;
    input instr_out, pc_out, buffer_empty, buffer_full;
    input i_axi_araddr, i_axi_arvalid, i_axi_arready;
    input i_axi_rdata, i_axi_rresp, i_axi_rvalid, i_axi_rready;
    input stall_i, instruction_access_fault, pc_next_in, pc_current;
  endclocking

  modport DRIVER  (clocking drv_cb, input clk, input rst_n);
  modport MONITOR (clocking mon_cb, input clk, input rst_n);

endinterface : FetchStage_if

`endif
