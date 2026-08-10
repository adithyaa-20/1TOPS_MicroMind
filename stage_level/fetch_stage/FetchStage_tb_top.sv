//=============================================================
// FetchStage_tb_top.sv
//=============================================================
`timescale 1ns/1ps

`include "header.vh"
`include "FetchStage.sv"

module FetchStage_tb_top;

  logic clk;
  logic rst_n;

  //-----------------------------------------------------------
  // Clock: 10ns period, matches project-wide convention
  //-----------------------------------------------------------
  initial clk = 0;
  always #5 clk = ~clk;

  //-----------------------------------------------------------
  // Reset
  //   - normal power-on reset for every test
  //   - optional mid-run reset pulse for TC-IF-046, gated by
  //     +RESET_MID_TEST so it doesn't fire during unrelated tests
  //-----------------------------------------------------------
  initial begin
    rst_n = 0;
    repeat (5) @(posedge clk);
    rst_n = 1;
  end

  initial begin
    string testname;
    void'($value$plusargs("UVM_TESTNAME=%s", testname));
    if ($test$plusargs("RESET_MID_TEST") || testname == "FetchStage_reset_test") begin
      int unsigned reset_at_cycle;
      if (!$value$plusargs("RESET_MID_TEST=%d", reset_at_cycle))
        reset_at_cycle = 7; // lands mid-ADDR by default (TC-IF-046/047
                             // + FSM ADDR->IDLE transition coverage);
                             // override with +RESET_MID_TEST=<n> for a
                             // later/different-state reset point.
      repeat (reset_at_cycle) @(posedge clk);
      rst_n = 0;
      repeat (3) @(posedge clk);
      rst_n = 1;
    end
  end

  //-----------------------------------------------------------
  // Interface
  //-----------------------------------------------------------
  FetchStage_if #(
    .ADDR_WIDTH(`PC_WIDTH),
    .DATA_WIDTH(`PC_WIDTH),
    .PC_SRC_W(`PC_SRC_WIDTH)
  ) fs_if (.clk(clk), .rst_n(rst_n));

  //-----------------------------------------------------------
  // DUT
  //-----------------------------------------------------------
  FetchStage #(
    .ADDR_WIDTH(`PC_WIDTH),
    .DATA_WIDTH(`PC_WIDTH),
    .PC_SRC_W(`PC_SRC_WIDTH)
  ) dut (
    .clk         (clk),
    .rst_n       (rst_n),

    .pc_src      (fs_if.pc_src),
    .pc_freeze   (fs_if.pc_freeze),
    .pc_target   (fs_if.pc_target),
    .jalr_pc     (fs_if.jalr_pc),
    .mret_pc     (fs_if.mret_pc),
    .trap_pc     (fs_if.trap_pc),

    .if_id_stall (fs_if.if_id_stall),
    .instr_out   (fs_if.instr_out),
    .pc_out      (fs_if.pc_out),
    .buffer_empty(fs_if.buffer_empty),
    .buffer_full (fs_if.buffer_full),

    .flush_i     (fs_if.flush_i),
    .flush_buffer(fs_if.flush_i),
    .i_axi_araddr (fs_if.i_axi_araddr),
    .i_axi_arvalid(fs_if.i_axi_arvalid),
    .i_axi_arready(fs_if.i_axi_arready),
    .i_axi_rdata  (fs_if.i_axi_rdata),
    .i_axi_rresp  (fs_if.i_axi_rresp),
    .i_axi_rvalid (fs_if.i_axi_rvalid),
    .i_axi_rready (fs_if.i_axi_rready),

    .stall_i     (fs_if.stall_i),
    .instruction_access_fault (fs_if.instruction_access_fault),

    .pc_next_in  (fs_if.pc_next_in),
    .pc_current  (fs_if.pc_current)
  );


  //-----------------------------------------------------------
  // UVM startup
  //-----------------------------------------------------------
  initial begin
    uvm_config_db#(virtual FetchStage_if.DRIVER)::set(null, "*", "vif", fs_if);
    uvm_config_db#(virtual FetchStage_if.MONITOR)::set(null, "*", "vif", fs_if);
    run_test();
  end

  //-----------------------------------------------------------
  // Waveform dump
  //-----------------------------------------------------------
  initial begin
    $dumpfile("fetch_stage_tb_top.vcd");
    $dumpvars(0, FetchStage_tb_top);
  end

  initial begin
  $fsdbDumpfile("wave.fsdb");
  $fsdbDumpvars(0, FetchStage_tb_top);
end
endmodule : FetchStage_tb_top
