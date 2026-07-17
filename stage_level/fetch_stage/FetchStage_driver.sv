//=============================================================
// FetchStage_driver.sv
//
// Sole active driver for the stage (per test plan Section 3: PC
// Mux/Register agent is the only UVM_ACTIVE agent). Each cycle it:
//   1. Drives PC mux control + flush_i + if_id_stall from the item.
//   2. Runs the AXI4-Lite instruction-memory responder so the
//      (passive) InstructionFetchUnit sees a live slave.
//
// Uses clock-synchronized do-while polling on the clocking block
// (not level-sensitive wait()) per this project's established
// driver pattern to avoid race conditions.
//=============================================================
`ifndef FETCHSTAGE_DRIVER_SV
`define FETCHSTAGE_DRIVER_SV

class FetchStage_driver extends uvm_driver #(FetchStage_seq_item);

  `uvm_component_utils(FetchStage_driver)

  virtual FetchStage_if.DRIVER vif;
  semaphore axi_lock;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual FetchStage_if.DRIVER)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "FetchStage_driver: virtual interface not set in config db")
    axi_lock = new(1);
  endfunction

  task run_phase(uvm_phase phase);
    reset_signals();
    wait (vif.rst_n === 1'b1);

    fork
      drive_pc_stream();
      axi_memory_responder();
    join
  endtask

  //-----------------------------------------------------------
  // Idle/reset drive values
  //-----------------------------------------------------------
  task reset_signals();
    vif.drv_cb.pc_src        <= '0;
    vif.drv_cb.pc_freeze     <= '0;
    vif.drv_cb.pc_target     <= '0;
    vif.drv_cb.jalr_pc       <= '0;
    vif.drv_cb.mret_pc       <= '0;
    vif.drv_cb.trap_pc       <= '0;
    vif.drv_cb.if_id_stall   <= '0;
    vif.drv_cb.flush_i       <= '0;
    vif.drv_cb.i_axi_arready <= '0;
    vif.drv_cb.i_axi_rdata   <= '0;
    vif.drv_cb.i_axi_rresp   <= 2'b00;
    vif.drv_cb.i_axi_rvalid  <= '0;
  endtask

  //-----------------------------------------------------------
  // PC / flush / stall stream -- one item per cycle
  //-----------------------------------------------------------
  task drive_pc_stream();
    FetchStage_seq_item item;
    forever begin
      seq_item_port.get_next_item(item);

      vif.drv_cb.pc_src      <= item.pc_src;
      vif.drv_cb.pc_freeze   <= item.pc_freeze;
      vif.drv_cb.pc_target   <= item.pc_target;
      vif.drv_cb.jalr_pc     <= item.jalr_pc;
      vif.drv_cb.mret_pc     <= item.mret_pc;
      vif.drv_cb.trap_pc     <= item.trap_pc;
      vif.drv_cb.if_id_stall <= item.if_id_stall;
      vif.drv_cb.flush_i     <= item.flush_i;

      // stash pending memory-response behavior for the responder
      // task via a mailbox-free handoff: simplest safe approach is
      // a shared item queue, guarded by axi_lock's presence check.
      pending_resp_q.push_back(item);

      @(vif.drv_cb);
      seq_item_port.item_done();
    end
  endtask

  FetchStage_seq_item pending_resp_q[$];

  //-----------------------------------------------------------
  // AXI4-Lite instruction-memory responder (slave side)
  // Mirrors the AR/R handshake pattern used across this project's
  // AXI-facing drivers: clock-synced do-while, no level wait().
  //-----------------------------------------------------------
  task axi_memory_responder();
    FetchStage_seq_item resp_item;
    forever begin
      // default: not ready until AR is seen
      vif.drv_cb.i_axi_arready <= 1'b0;

      // wait for AR handshake
      do
        @(vif.drv_cb);
      while (!(vif.drv_cb.i_axi_arvalid));

      vif.drv_cb.i_axi_arready <= 1'b1;
      @(vif.drv_cb);
      vif.drv_cb.i_axi_arready <= 1'b0;

      // pull the latency/fault behavior queued by drive_pc_stream;
      // default to zero-latency, non-faulting response if none queued
      if (pending_resp_q.size() > 0)
        resp_item = pending_resp_q.pop_front();
      else
        resp_item = null;

      if (resp_item != null) begin
        repeat (resp_item.resp_latency) @(vif.drv_cb);

        vif.drv_cb.i_axi_rdata  <= resp_item.rdata;
        vif.drv_cb.i_axi_rresp  <= resp_item.inject_fault ? 2'b10 : 2'b00; // SLVERR : OKAY
        vif.drv_cb.i_axi_rvalid <= 1'b1;
      end else begin
        vif.drv_cb.i_axi_rdata  <= '0;
        vif.drv_cb.i_axi_rresp  <= 2'b00;
        vif.drv_cb.i_axi_rvalid <= 1'b1;
      end

      // hold RVALID until RREADY sampled high
      do
        @(vif.drv_cb);
      while (!(vif.drv_cb.i_axi_rready));

      vif.drv_cb.i_axi_rvalid <= 1'b0;
    end
  endtask

endclass : FetchStage_driver

`endif
